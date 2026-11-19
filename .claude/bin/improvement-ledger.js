#!/usr/bin/env node
'use strict';

const fs = require('fs');
const path = require('path');

const LEDGER = path.join('.claude', 'improvement-ledger', 'ledger.json');
const MAX_BYTES = 200;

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
    if (typeof p.name !== 'string' || !p.name) v.push(`problems[${i}]: name required`);
    (p.attempts || []).forEach((a, j) => {
      if (typeof a.predicted !== 'string' || !a.predicted) v.push(`problems[${i}].attempts[${j}]: predicted required`);
    });
  });
  long('ledger', ledger);
  return v;
}

function load(file) {
  try { return JSON.parse(fs.readFileSync(file, 'utf8')); } catch (e) { return fail(`cannot read ${file}: ${e.message}`); }
}

function save(ledger) {
  fs.mkdirSync(path.dirname(LEDGER), { recursive: true });
  fs.writeFileSync(LEDGER, `${JSON.stringify(ledger)}\n`);
}

function init() {
  if (fs.existsSync(LEDGER)) fail(`${LEDGER} already exists`);
  save({ next_id: 1, aliases: {}, problems: [] });
}

function validate(file) {
  if (!file) fail('usage: validate <file>');
  const v = violations(load(file));
  if (v.length) fail(v.join('; '));
}

function openProblem(name) {
  if (!name) fail('usage: open-problem "<root cause>"');
  const ledger = load(LEDGER);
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
  save(ledger);
  process.stdout.write(`${id}\n`);
}

const COMMANDS = { init, validate, 'open-problem': openProblem };
const [cmd, arg] = process.argv.slice(2);
if (!COMMANDS[cmd]) fail('usage: improvement-ledger.js init | validate <file> | open-problem "<root cause>"');
COMMANDS[cmd](arg);
