'use strict';

const fs = require('fs');
const path = require('path');

const CLASSES = [
  ['mirror', ['mirror', '--force-render', 'regenerate', 'filehashes']],
  ['version', ['changelog', 'version bump', 'version-stamp', 'plugin.json']],
  ['vacuous', ['vacuous']],
  ['spec-gap', ['spec gap', 'ambiguous', 'underspecified', 'contradict']],
  ['scope', ['out of scope', 'do not touch', 'unrelated']],
  ['host', ['host-dependent', 'precondition', 'not on path']],
  ['unverified', ['did not run', 'unverified', 'no evidence']],
];

function readMarkers(dir) {
  const units = {};
  const get = (id) => (units[id] = units[id] || { passTs: null, commit: null, blocks: [] });
  fs.readdirSync(dir).forEach((name) => {
    const m = /^(.+)\.(pass|fail)$/.exec(name);
    if (!m) return;
    const text = fs.readFileSync(path.join(dir, name), 'utf8');
    if (m[2] === 'pass') {
      const p = /^PASS (\S+) (\S+) commit: (\S+)/.exec(text);
      if (p && p[1] === m[1]) Object.assign(get(m[1]), { passTs: p[2], commit: p[3] });
      return;
    }
    text.split(/^(?=FAIL )/m).forEach((b) => {
      const h = /^FAIL (\S+) (\S+)/.exec(b);
      if (h && h[1] === m[1]) get(m[1]).blocks.push({ ts: h[2], text: b });
    });
  });
  Object.values(units).forEach((u) => u.blocks.sort((a, b) => Date.parse(a.ts) - Date.parse(b.ts)));
  return units;
}

function failClasses(blocks) {
  const text = blocks.map((b) => b.text).join('\n').toLowerCase();
  return CLASSES.filter(([, subs]) => subs.some((s) => text.includes(s))).map(([c]) => c);
}

module.exports = { CLASSES, readMarkers, failClasses };
