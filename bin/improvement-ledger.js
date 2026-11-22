#!/usr/bin/env node
'use strict';

const fs = require('fs');
const path = require('path');
const os = require('os');
const crypto = require('crypto');
const { execFileSync } = require('child_process');
const { CLASSES, readMarkers, failClasses } = require('./outcome-classes');

const LEDGER = path.join('.claude', 'improvement-ledger', 'ledger.json');
const MAX_BYTES = 200;
const ADVISORY = path.join('.claude', 'improvement-ledger', 'advisory-outcomes.jsonl');

function fail(msg) { process.stderr.write(`improvement-ledger.js: ${msg}\n`); process.exit(1); }

function violations(ledger) {
  const v = [];
  const long = (where, val) => {
    if (typeof val === 'string' && Buffer.byteLength(val) > MAX_BYTES) v.push(`${where}: string over ${MAX_BYTES} bytes`);
    else if (val && typeof val === 'object') Object.entries(val).forEach(([k, x]) => long(`${where}.${k}`, x));
  };
  if (!ledger || !Number.isInteger(ledger.next_id)) v.push('next_id must be an integer');
  if (!ledger || typeof ledger.aliases !== 'object' || ledger.aliases === null) v.push('aliases must be an object');
  if (!ledger || !Array.isArray(ledger.problems)) { v.push('problems must be an array'); return v; }
  ledger.problems.forEach((p, i) => {
    if (!p || typeof p !== 'object') { v.push(`problems[${i}]: must be an object`); return; }
    if (typeof p.name !== 'string' || !p.name) v.push(`problems[${i}]: name required`);
    if (p.attempts === undefined) return;
    if (!Array.isArray(p.attempts)) { v.push(`problems[${i}].attempts: must be an array`); return; }
    p.attempts.forEach((a, j) => {
      if (!a || typeof a !== 'object') v.push(`problems[${i}].attempts[${j}]: must be an object`);
      else if (typeof a.predicted !== 'string' || !a.predicted) v.push(`problems[${i}].attempts[${j}]: predicted required`);
    });
  });
  long('ledger', ledger);
  return v;
}

function load(file) {
  try { return JSON.parse(fs.readFileSync(file, 'utf8')); } catch (e) { return fail(`cannot read ${file}: ${e.message}`); }
}

function gitToplevel() {
  try { return execFileSync('git', ['rev-parse', '--show-toplevel'], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).trim(); } catch (e) { return null; }
}

// Splits `--project <dir>` out of args; root is that dir, else the git toplevel, else the cwd.
function parseArgs(args) {
  const i = args.indexOf('--project');
  if (i < 0) return { root: gitToplevel() || process.cwd(), rest: args };
  if (!args[i + 1]) fail('--project needs a directory');
  return { root: args[i + 1], rest: args.filter((_, k) => k !== i && k !== i + 1) };
}

const ledgerFile = (root) => path.join(root, LEDGER);

function loadLedger(root) {
  const ledger = load(ledgerFile(root));
  const v = violations(ledger);
  if (v.length) fail(v.join('; '));
  return ledger;
}

function save(root, ledger) {
  fs.mkdirSync(path.dirname(ledgerFile(root)), { recursive: true });
  fs.writeFileSync(ledgerFile(root), `${JSON.stringify(ledger)}\n`);
}

function init(...args) {
  const { root } = parseArgs(args);
  if (fs.existsSync(ledgerFile(root))) fail(`${ledgerFile(root)} already exists`);
  save(root, { next_id: 1, aliases: {}, problems: [] });
}

function validate(file) {
  if (!file) fail('usage: validate <file>');
  const v = violations(load(file));
  if (v.length) fail(v.join('; '));
}

function openProblem(...args) {
  const { root, rest: [name] } = parseArgs(args);
  if (!name) fail('usage: open-problem "<root cause>"');
  const ledger = loadLedger(root);
  ledger.aliases = Object.assign(Object.create(null), ledger.aliases);
  if (Object.prototype.hasOwnProperty.call(ledger.aliases, name)) {
    process.stdout.write(`${ledger.aliases[name]}\n`);
    return;
  }
  const id = ledger.next_id;
  ledger.next_id += 1;
  ledger.problems.push({ id, name, attempts: [] });
  ledger.aliases[name] = id;
  const v = violations(ledger);
  if (v.length) fail(v.join('; '));
  save(root, ledger);
  process.stdout.write(`${id}\n`);
}

function readConfig(project) {
  try {
    const c = JSON.parse(fs.readFileSync(path.join(project, '.claude', 'persona-config.json'), 'utf8'));
    return { version: c.pluginVersion || null, mode: c.reviewGating && c.reviewGating.mode === 'off' ? 'off' : 'enforce' };
  } catch (e) { return { version: null, mode: 'enforce' }; }
}

function fixCommits(project) {
  let out;
  try { out = execFileSync('git', ['log', '--format=%ct%x09%s'], { cwd: project, encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }); } catch (e) { return null; }
  return out.split('\n').filter(Boolean).map((l) => { const i = l.indexOf('\t'); return { ms: Number(l.slice(0, i)) * 1000, subject: l.slice(i + 1) }; });
}

function refutation(blocks) {
  const r = { confirmed: 0, refuted: 0, uncertain: 0 };
  blocks.forEach((b) => {
    const m = /^refutation: confirmed=(\d+) refuted=(\d+) uncertain=(\d+)/m.exec(b.text);
    if (m) { r.confirmed += +m[1]; r.refuted += +m[2]; r.uncertain += +m[3]; }
  });
  return r;
}

function escapedCount(id, passTs, commits) {
  const passMs = Date.parse(passTs);
  if (!commits) return null;
  return passTs ? commits.filter((c) => c.subject.startsWith(`fix(${id})`) && c.ms > passMs).length : 0;
}

function unitRow(id, u, commits) {
  const last = u.blocks[u.blocks.length - 1];
  const tier = last && /^tier: (\S+)/m.exec(last.text);
  const stamps = u.blocks.map((b) => b.ts).concat(u.passTs || []).sort((a, b) => Date.parse(a) - Date.parse(b));
  const escaped = escapedCount(id, u.passTs, commits);
  return {
    row: { id, first_ts: stamps[0] || null, pass_ts: u.passTs, fail_blocks: u.blocks.length, fail_classes: failClasses(u.blocks), tier: tier ? tier[1] : null, refutation: refutation(u.blocks), escaped },
  };
}

function readAdvisory(project) {
  const byUnit = new Map();
  let text;
  try { text = fs.readFileSync(path.join(project, ADVISORY), 'utf8'); } catch (e) { return byUnit; }
  text.split('\n').forEach((l) => {
    let r;
    try { r = JSON.parse(l); } catch (e) { return; }
    if (!r || typeof r.unit !== 'string' || !['PASS', 'FAIL'].includes(r.verdict) || typeof r.ts !== 'string' || Number.isNaN(Date.parse(r.ts))) return;
    const line = { ts: r.ts, verdict: r.verdict, classes: Array.isArray(r.classes) ? r.classes : [], tier: typeof r.tier === 'string' ? r.tier : null };
    byUnit.set(r.unit, (byUnit.get(r.unit) || []).concat(line));
  });
  return byUnit;
}

function advisoryRow(id, lines, commits) {
  const earliest = (ls) => ls.map((l) => l.ts).sort((a, b) => Date.parse(a) - Date.parse(b))[0] || null;
  const fails = lines.filter((l) => l.verdict === 'FAIL');
  const passTs = earliest(lines.filter((l) => l.verdict === 'PASS'));
  const lastFail = fails[fails.length - 1];
  return {
    id, first_ts: earliest(lines), pass_ts: passTs, fail_blocks: fails.length,
    fail_classes: CLASSES.map(([name]) => name).filter((name) => fails.some((f) => f.classes.includes(name))),
    tier: lastFail ? lastFail.tier : null,
    refutation: { confirmed: 0, refuted: 0, uncertain: 0 },
    escaped: escapedCount(id, passTs, commits),
    source: 'advisory',
  };
}

function collect(...args) {
  const { root: project } = parseArgs(args);
  const reviewed = path.join(project, '.claude', 'reviewed');
  const markers = fs.existsSync(reviewed) ? readMarkers(reviewed) : {};
  const commits = fixCommits(project);
  const units = Object.entries(markers).map(([id, u]) => unitRow(id, u, commits).row);
  readAdvisory(project).forEach((lines, id) => { if (!Object.prototype.hasOwnProperty.call(markers, id)) units.push(advisoryRow(id, lines, commits)); });
  const cfg = readConfig(project);
  const totals = {
    units: units.length,
    pass: units.filter((u) => u.pass_ts).length,
    fail_blocks: units.reduce((n, u) => n + u.fail_blocks, 0),
    cap_hit: units.filter((u) => u.fail_blocks >= 2).length,
    overturned: fs.existsSync(reviewed) ? fs.readdirSync(reviewed).filter((n) => n.endsWith('.fail.overturned')).length : 0,
    escaped_defects: commits === null ? null : units.reduce((n, u) => n + u.escaped, 0),
  };
  const dir = path.join(project, '.claude', 'improvement-ledger');
  fs.mkdirSync(dir, { recursive: true });
  const line = { ts: new Date().toISOString(), plugin_version: cfg.version, gating_mode: cfg.mode, totals, units };
  fs.appendFileSync(path.join(dir, 'signals.jsonl'), `${JSON.stringify(line)}\n`);
}

const RA = 'review-audit.log';
const GATES = [
  { gate: 'active-spec.sh', rationale: 'Advisory recorder, not a gate: the status-line spec bar needs the plan this session is dispatching.', should_catch: 'Nothing: it never blocks; it only writes .claude/active-spec for an Agent dispatch whose first line is Unit: <id>.', log_source: null },
  { gate: 'dispatch-hygiene.sh', rationale: 'Dispatch prompts must not inline on-disk artifacts, re-dispatch PASSed units or skip the baseline.', should_catch: 'An Agent spawn whose prompt inlines a file, repeats a PASSed unit or omits the baseline.', log_source: null },
  { gate: 'graph-update.sh', rationale: 'Keep the code graph current after edits.', should_catch: 'An Edit or Write that leaves the graph stale.', log_source: null },
  { gate: 'harness-integrity-gate.sh', rationale: 'The harness control surface must not be edited by a gated persona.', should_catch: 'A Write or Edit into the harness control surface.', log_source: RA },
  { gate: 'human-decision-gate.sh', rationale: 'Retired stub kept for A/B parity; allows every call.', should_catch: 'Nothing: the gate is retired.', log_source: null },
  { gate: 'lint-on-edit.sh', rationale: 'Lint problems should surface at edit time, not at review.', should_catch: 'An edit that introduces a lint failure.', log_source: null },
  { gate: 'microworld-rerun.sh', rationale: 'Edits under a microworld bundle must re-run its checks.', should_catch: 'A microworld edit with no re-run.', log_source: null },
  { gate: 'protected-paths.sh', rationale: 'Configured protected paths must not be written.', should_catch: 'A Write or Edit to a protected path.', log_source: null },
  { gate: 'reviewed-path-gate.sh', rationale: 'Only the reviewer may write review markers under .claude/reviewed.', should_catch: 'A non-reviewer Write or Edit into .claude/reviewed.', log_source: RA },
  { gate: 'reviewer-route-gate.sh', rationale: 'Only the orchestrator routes to the reviewer, one unit at a time.', should_catch: 'A writer messaging the reviewer, or a second unit dispatched mid-review.', log_source: null },
  { gate: 'session-start.sh', rationale: 'Record the session start HEAD and project state for later gates.', should_catch: 'A session that starts without its baseline recorded.', log_source: null },
  { gate: 'stop-gate.sh', rationale: 'A turn must not end with a red suite, no status, or an unreviewed unit.', should_catch: 'A stop with failing tests or a completed unit awaiting review.', log_source: null },
  { gate: 'task-gate.sh', rationale: 'An impl task may complete only with a reviewer PASS marker.', should_catch: 'A task completion with no PASS marker.', log_source: null },
  { gate: 'writer-scope-gate.sh', rationale: 'A writer must edit only the files its contract lists.', should_catch: 'A commit touching a path outside the unit scope.', log_source: null },
];
const GATE_FP = path.join('.claude', 'improvement-ledger', 'gate-fp.jsonl');

function countLines(file, keep) {
  try { return fs.readFileSync(file, 'utf8').split('\n').filter(keep).length; } catch (e) { return 0; }
}

const deniedBy = (gate) => (l) => { const f = l.split(' '); return (f[1] === 'denied' || f[1] === 'grant-denied') && f[2] === `hook=${gate}`; };

function gates(...args) {
  const { root: project } = parseArgs(args);
  const rows = GATES.map((g) => ({
    ...g,
    caught: g.log_source ? countLines(path.join(project, '.claude', g.log_source), deniedBy(g.gate.replace(/\.sh$/, ''))) : null,
    false_positives: countLines(path.join(project, GATE_FP), (l) => l.includes(`"gate":"${g.gate}"`)),
  }));
  if (args.includes('--json')) { process.stdout.write(`${JSON.stringify(rows)}\n`); return; }
  rows.forEach((r) => process.stdout.write(`${r.gate}\tcaught=${r.caught === null ? 'null' : r.caught}\tfalse_positives=${r.false_positives}\t${r.rationale}\n`));
}

function gateFp(...args) {
  const { root, rest: [gate, ref, ...rest] } = parseArgs(args);
  const usage = (m) => { process.stderr.write(`improvement-ledger.js: ${m}\n`); process.exit(2); };
  const i = rest.indexOf('--reason');
  const reason = i >= 0 ? rest[i + 1] : undefined;
  if (!gate || !ref || !reason) usage('usage: gate-fp <gate> <ref> --reason "<text>"');
  if (!GATES.some((g) => g.gate === gate)) usage(`unknown gate ${gate}`);
  if (Buffer.byteLength(reason) > MAX_BYTES) usage(`reason over ${MAX_BYTES} bytes`);
  fs.mkdirSync(path.dirname(path.join(root, GATE_FP)), { recursive: true });
  fs.appendFileSync(path.join(root, GATE_FP), `${JSON.stringify({ ts: new Date().toISOString(), gate, ref, reason })}\n`);
}

function advisory(...args) {
  const { root, rest: [unit, verdict, ...rest] } = parseArgs(args);
  const usage = (m) => { process.stderr.write(`improvement-ledger.js: ${m}\n`); process.exit(2); };
  const opt = (name) => {
    const i = rest.indexOf(name);
    if (i >= 0 && rest[i + 1] !== undefined && rest[i + 1].startsWith('--')) usage(`${name} needs a value`);
    return i >= 0 ? rest[i + 1] : undefined;
  };
  const classes = opt('--classes');
  const tier = opt('--tier');
  if (!unit || !['PASS', 'FAIL'].includes(verdict) || !tier) usage('usage: advisory <task-id> PASS|FAIL [--classes <csv>] --tier <haiku|sonnet|opus|unknown>');
  const none = classes === undefined || classes === '' || classes === 'none';
  if (verdict === 'PASS' && !none) usage('a PASS has no failure classes');
  if (verdict === 'FAIL' && none) usage('a FAIL needs --classes <csv>');
  const labels = none ? [] : classes.split(',');
  const bad = labels.find((c) => !CLASSES.some(([name]) => name === c));
  if (bad) usage(`unknown class ${bad}`);
  if (!['haiku', 'sonnet', 'opus', 'unknown'].includes(tier)) usage(`bad tier ${tier}`);
  if (readConfig(root).mode !== 'off') return;
  const file = path.join(root, ADVISORY);
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.appendFileSync(file, `${JSON.stringify({ ts: new Date().toISOString(), unit, verdict, classes: labels, tier })}\n`);
}

const EXPORT_TOP = ['ts', 'plugin_version', 'gating_mode', 'totals', 'units'];
const EXPORT_UNIT = ['id', 'first_ts', 'pass_ts', 'fail_blocks', 'fail_classes', 'tier', 'refutation', 'escaped', 'source'];
const pick = (o, keys) => Object.fromEntries(keys.filter((k) => Object.prototype.hasOwnProperty.call(o, k)).map((k) => [k, o[k]]));

function exportEnabled(project) {
  try { return JSON.parse(fs.readFileSync(path.join(project, '.claude', 'persona-config.json'), 'utf8')).improvementLedger.export === true; } catch (e) { return false; }
}

function exportSignals(...args) {
  const { root: project } = parseArgs(args);
  if (!exportEnabled(project)) { process.stdout.write('export: off\n'); return; }
  const src = path.join(project, '.claude', 'improvement-ledger', 'signals.jsonl');
  if (!fs.existsSync(src)) { process.stdout.write('export: no signals\n'); return; }
  const lines = fs.readFileSync(src, 'utf8').split('\n').filter((l) => l.trim()).map((l) => {
    const o = JSON.parse(l);
    const p = pick(o, EXPORT_TOP);
    if (Array.isArray(o.units)) p.units = o.units.map((u) => pick(u, EXPORT_UNIT));
    return JSON.stringify(p);
  });
  const id = crypto.createHash('sha256').update(fs.realpathSync(project)).digest('hex').slice(0, 12);
  const dir = path.join(os.homedir(), '.claude', 'antislop-improvement-ledger');
  fs.mkdirSync(dir, { recursive: true });
  fs.writeFileSync(path.join(dir, `${id}.jsonl`), lines.map((l) => `${l}\n`).join(''));
}

const PROPOSALS = path.join('.claude', 'improvement-ledger', 'proposals');
const TIGHTEN_ONLY = ['bin/review-precheck.sh', 'hooks/scripts/reviewer-tier.sh', 'bin/unit-size.sh', 'bin/ladder-tier.sh', 'bin/contract-guard.js', 'templates/persona-config.schema.json'];
const OPEN = [/^agents\/[^/]+\.md$/, /^templates\/persona-protocol[^/]*\.md$/, /^templates\/protocol-digest\.md$/, /^skills\//, /^commands\/[^/]+\.md$/];
const HELDOUT = ['agents/reviewer.md', 'bin/review-precheck.sh', 'hooks/scripts/reviewer-tier.sh', 'bin/unit-size.sh'];
const METRICS = ['fail_rate', 'cap_hit_rate', 'refuted_rate', 'escaped_rate'];
const usage = (m) => { process.stderr.write(`improvement-ledger.js: ${m}\n`); process.exit(2); };

// Splits flags out of args: valued flags take the next arg, bool flags stand alone.
function flags(rest, valued, bools) {
  const opt = {}; const pos = [];
  for (let i = 0; i < rest.length; i += 1) {
    if (valued.includes(rest[i])) { if (rest[i + 1] === undefined) usage(`${rest[i]} needs a value`); opt[rest[i]] = rest[i + 1]; i += 1; }
    else if (bools.includes(rest[i])) opt[rest[i]] = true;
    else if (rest[i].startsWith('--')) usage(`unknown flag ${rest[i]}`);
    else pos.push(rest[i]);
  }
  return { opt, pos };
}

function parsePredict(s) {
  const [metric, dir, win, ...extra] = (s || '').split(':');
  const named = metric === 'class' ? `class:${dir}` : metric;
  const validMetric = METRICS.includes(metric) || (metric === 'class' && CLASSES.some(([n]) => n === dir));
  const [d, w] = metric === 'class' ? [win, extra[0]] : [dir, win];
  const window = w === undefined ? 10 : Number(w);
  const tooLong = metric === 'class' ? extra.length > 1 : extra.length > 0;
  if (!validMetric || !['up', 'down'].includes(d) || !Number.isInteger(window) || window < 1 || tooLong) usage('--predict needs <metric>:<up|down>[:<window>]');
  return `${named}:${d}:${window}`;
}

function patchTargets(patch) {
  const out = new Set();
  const add = (p) => { if (p && p !== '/dev/null') out.add(path.posix.normalize(p.replace(/\t.*$/, ''))); };
  fs.readFileSync(patch, 'utf8').split('\n').forEach((l) => {
    let m = /^(?:---|\+\+\+) (?:a|b)\/(.+)$/.exec(l) || /^(?:rename|copy) (?:from|to) (.+)$/.exec(l);
    if (m) add(m[1]);
    m = /^diff --git a\/(.+) b\/(.+)$/.exec(l);
    if (m) { add(m[1]); add(m[2]); }
  });
  return [...out];
}

function classOf(p) {
  if (TIGHTEN_ONLY.includes(p)) return 'tighten-only';
  return OPEN.some((re) => re.test(p)) ? 'open' : 'closed';
}

function openSurfaces(root) {
  try { const s = JSON.parse(fs.readFileSync(path.join(root, '.claude', 'persona-config.json'), 'utf8')).improvementLedger.openSurfaces; return Array.isArray(s) ? s : []; } catch (e) { return []; }
}

// Checks the patch applies (never applies it) and classifies every target; exits 2 on any refusal.
function classifyPatch(root, patch, direction, projectSpecific) {
  if (!patch || !fs.existsSync(patch)) usage('--patch needs an existing file');
  if (direction !== undefined && !['tighten', 'loosen'].includes(direction)) usage('--direction must be tighten or loosen');
  const targets = patchTargets(patch);
  if (!targets.length) usage('patch names no target');
  try { execFileSync('git', ['apply', '--check', path.resolve(patch)], { cwd: root, stdio: 'ignore' }); } catch (e) { usage('patch does not pass git apply --check'); }
  const open = openSurfaces(root);
  const canon = targets.map((t) => {
    if (!t.startsWith('.claude/')) return t;
    if (!projectSpecific) usage(`${t} is a project copy: needs --project-specific`);
    return t.slice('.claude/'.length);
  });
  const classes = canon.map((p) => {
    const c = classOf(p);
    if (c === 'closed') usage(`${p} is a closed surface`);
    if (c === 'tighten-only' && !direction) usage(`${p} is tighten-only: needs --direction`);
    if (c === 'tighten-only' && direction === 'loosen' && !open.includes(p)) usage(`${p} is not in improvementLedger.openSurfaces`);
    return c;
  });
  const divergent = targets.filter((t) => t.startsWith('.claude/'));
  return {
    targets, surface: classes.includes('tighten-only') ? 'tighten-only' : 'open', direction: direction || null,
    heldout_required: canon.some((p) => HELDOUT.includes(p) || p.startsWith('hooks/') || /^templates\/persona-protocol[^/]*\.md$/.test(p)),
    intended_divergence: divergent.length ? divergent.join(',') : null,
  };
}

const savePatch = (root, id, patch) => {
  fs.mkdirSync(path.join(root, PROPOSALS), { recursive: true });
  fs.copyFileSync(patch, path.join(root, PROPOSALS, `${id}.patch`));
};

function propose(...args) {
  const { root, rest } = parseArgs(args);
  const { opt, pos: [problemId, ...extra] } = flags(rest, ['--patch', '--predict', '--direction'], ['--project-specific']);
  if (!problemId || extra.length) usage('usage: propose <problem-id> --patch <f> --predict <metric>:<up|down>[:<window>] [--direction tighten|loosen] [--project-specific]');
  const predicted = parsePredict(opt['--predict']);
  const ledger = loadLedger(root);
  const problem = ledger.problems.find((p) => String(p.id) === problemId);
  if (!problem) usage(`unknown problem ${problemId}`);
  const cls = classifyPatch(root, opt['--patch'], opt['--direction'], opt['--project-specific'] === true);
  const id = `${problem.id}-${(problem.attempts || []).length + 1}`;
  problem.attempts = (problem.attempts || []).concat({ id, ts: new Date().toISOString(), ...cls, predicted, status: 'proposed' });
  savePatch(root, id, opt['--patch']);
  save(root, ledger);
  process.stdout.write(`${id}\n`);
}

function findAttempt(ledger, id) {
  for (const p of ledger.problems) { const a = (p.attempts || []).find((x) => x && x.id === id); if (a) return a; }
  return usage(`unknown attempt ${id}`);
}

function decide(...args) {
  const { root, rest } = parseArgs(args);
  const { opt, pos: [id, verdict, ...extra] } = flags(rest, ['--reason', '--patch'], []);
  const status = { approve: 'approved', reject: 'rejected', amend: 'amended' }[verdict];
  if (!id || !status || extra.length) usage('usage: decide <attempt-id> approve|reject|amend [--reason "<text>"] [--patch <f>]');
  const reason = opt['--reason'];
  if (verdict !== 'approve' && !reason) usage(`${verdict} needs --reason`);
  if (reason !== undefined && Buffer.byteLength(reason) > MAX_BYTES) usage(`reason over ${MAX_BYTES} bytes`);
  if (reason !== undefined && /[\r\n]/.test(reason)) usage('reason must be one line');
  if (verdict === 'amend' && !opt['--patch']) usage('amend needs --patch');
  const ledger = loadLedger(root);
  const attempt = findAttempt(ledger, id);
  if (verdict === 'amend') {
    Object.assign(attempt, classifyPatch(root, opt['--patch'], attempt.direction || undefined, attempt.intended_divergence !== null && attempt.intended_divergence !== undefined));
    savePatch(root, id, opt['--patch']);
  }
  attempt.status = status;
  if (reason !== undefined) attempt.reason = reason;
  save(root, ledger);
}

function heldout(...args) {
  const { root, rest } = parseArgs(args);
  const { opt, pos: [id, ...extra] } = flags(rest, ['--replay'], []);
  if (!id || extra.length || !['pass', 'fail'].includes(opt['--replay'])) usage('usage: heldout <attempt-id> --replay pass|fail');
  const ledger = loadLedger(root);
  findAttempt(ledger, id).heldout_replay = opt['--replay'];
  save(root, ledger);
}

const share = (units, keep) => (units.length ? units.filter(keep).length / units.length : 0);

function metricValue(metric, units) {
  if (metric === 'fail_rate') return share(units, (u) => u.fail_blocks > 0);
  if (metric === 'cap_hit_rate') return share(units, (u) => u.fail_blocks >= 2);
  if (metric === 'escaped_rate') return share(units, (u) => u.escaped > 0);
  if (metric === 'refuted_rate') {
    const sum = (k) => units.reduce((n, u) => n + ((u.refutation && u.refutation[k]) || 0), 0);
    const all = sum('confirmed') + sum('refuted') + sum('uncertain');
    return all ? sum('refuted') / all : 0;
  }
  return share(units, (u) => (u.fail_classes || []).includes(metric.slice('class:'.length)));
}

// Reverse-applies the saved patch as a check only; true means the change is already in the tree.
function patchApplied(root, id) {
  try { execFileSync('git', ['apply', '--check', '-R', path.join(root, PROPOSALS, `${id}.patch`)], { cwd: root, stdio: 'ignore' }); return true; } catch (e) { return false; }
}

function scoreAttempt(a, units) {
  const parts = parsePredict(a.predicted).split(':');
  const window = Number(parts.pop());
  const dir = parts.pop();
  const metric = parts.join(':');
  const at = Date.parse(a.applied_ts);
  const before = units.filter((u) => Date.parse(u.first_ts) < at).slice(-window);
  const after = units.filter((u) => Date.parse(u.first_ts) >= at).slice(0, window);
  const base = metricValue(metric, before);
  const now = metricValue(metric, after);
  let verdict = 'inconclusive';
  if (after.length >= window) {
    if (now === base || Math.abs(now - base) < 0.10 * base) verdict = 'no_change';
    else verdict = (now < base) === (dir === 'down') ? 'worked' : 'worse';
    const escapedUp = metricValue('escaped_rate', after) > metricValue('escaped_rate', before);
    if (a.heldout_required && (escapedUp || a.heldout_replay === 'fail')) verdict = 'worse';
  }
  return { baseline: base, after: now, n_after: after.length, verdict, ts: new Date().toISOString() };
}

function rescore(...args) {
  const { root } = parseArgs(args);
  const src = path.join(root, '.claude', 'improvement-ledger', 'signals.jsonl');
  let last;
  try { last = fs.readFileSync(src, 'utf8').split('\n').filter((l) => l.trim()).pop(); } catch (e) { last = undefined; }
  if (!last) { process.stdout.write('rescore: no signals\n'); return; }
  const units = (JSON.parse(last).units || []).filter((u) => !Number.isNaN(Date.parse(u.first_ts)))
    .sort((a, b) => Date.parse(a.first_ts) - Date.parse(b.first_ts));
  const ledger = loadLedger(root);
  ledger.problems.forEach((p) => (p.attempts || []).forEach((a) => {
    if (a.status === 'approved' && patchApplied(root, a.id)) { a.status = 'applied'; a.applied_ts = new Date().toISOString(); }
    if (a.status !== 'applied') return;
    a.observed = scoreAttempt(a, units);
    process.stdout.write(`${a.id} ${a.observed.verdict}\n`);
  }));
  save(root, ledger);
}

function digest(...args) {
  const { root, rest } = parseArgs(args);
  const { opt } = flags(rest, ['--max-bytes'], []);
  const cap = opt['--max-bytes'] === undefined ? 8000 : Number(opt['--max-bytes']);
  if (!Number.isInteger(cap) || cap < 1) usage('--max-bytes needs a positive integer');
  const all = loadLedger(root).problems.flatMap((p) => (p.attempts || []).map((a) => ({ ...a, problem: p.id })));
  all.sort((a, b) => Date.parse(b.ts || 0) - Date.parse(a.ts || 0));
  const counts = {};
  all.forEach((a) => { counts[a.status] = (counts[a.status] || 0) + 1; });
  const totals = `totals: attempts=${all.length} ${Object.entries(counts).map(([k, v]) => `${k}=${v}`).join(' ')}`.trim();
  const line = (a) => `${a.id} ${a.status} predicted=${a.predicted} verdict=${(a.observed && a.observed.verdict) || '-'} reason=${a.reason || '-'}`;
  const out = [totals];
  let used = Buffer.byteLength(totals) + 1;
  let shown = 0;
  for (const a of all) {
    const row = line(a);
    const room = Buffer.byteLength(`truncated: ${all.length - shown} attempts`) + 1;
    if (used + Buffer.byteLength(row) + 1 + (shown + 1 < all.length ? room : 0) > cap) break;
    out.push(row); used += Buffer.byteLength(row) + 1; shown += 1;
  }
  if (shown < all.length) out.push(`truncated: ${all.length - shown} attempts`);
  const text = `${out.join('\n')}\n`;
  if (Buffer.byteLength(text) > cap) usage(`--max-bytes ${cap} is below the ${Buffer.byteLength(text)}-byte header`);
  process.stdout.write(text);
}

const COMMANDS = { init, validate, 'open-problem': openProblem, collect, gates, 'gate-fp': gateFp, advisory, export: exportSignals, propose, decide, heldout, rescore, digest };
const [cmd, ...rest] = process.argv.slice(2);
if (cmd === '--help') { process.stdout.write(`subcommands: ${Object.keys(COMMANDS).join(' ')}\n`); process.exit(0); }
if (!COMMANDS[cmd]) fail('usage: improvement-ledger.js init | validate <file> | open-problem "<root cause>" | collect [--project <dir>] | gates [--json] [--project <dir>] | gate-fp <gate> <ref> --reason "<text>" | advisory <task-id> PASS|FAIL [--classes <csv>] --tier <t> | export [--project <dir>] | propose <problem-id> --patch <f> --predict <metric>:<up|down>[:<window>] | decide <attempt-id> approve|reject|amend | heldout <attempt-id> --replay pass|fail | rescore [--project <dir>] | digest [--max-bytes <n>] [--project <dir>]');
COMMANDS[cmd](...rest);
