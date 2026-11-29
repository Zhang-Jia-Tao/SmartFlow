// SmartFlow — require() resolution smoke test
'use strict';
const fs = require('fs');
const path = require('path');

function collectRequires(dir, results) {
  results = results || [];
  const entries = fs.readdirSync(dir, { withFileTypes: true });
  for (const e of entries) {
    const full = path.join(dir, e.name);
    if (e.isDirectory()) {
      collectRequires(full, results);
    } else if (e.name.endsWith('.js')) {
      const src = fs.readFileSync(full, 'utf8');
      const re = /\brequire\s*\(\s*['"](\.[/\\][^'"]+|\.\.[/\\][^'"]+)['"]\s*\)/g;
      let m;
      while ((m = re.exec(src)) !== null) {
        results.push({ file: full, req: m[1] });
      }
    }
  }
  return results;
}

let missing = 0;
let total = 0;
const root = path.resolve(__dirname, '..', '..');
for (const { file, req } of collectRequires(path.resolve(root, 'scripts'))) {
  total++;
  const resolved = path.resolve(path.dirname(file), req);
  const exists = fs.existsSync(resolved) || fs.existsSync(resolved + '.js');
  if (!exists) {
    console.log('MISSING: ' + path.relative(root, file) + ' -> ' + req);
    missing++;
  }
}

// Also check hooks/ directory JSON files for scripts references
const hooksDir = path.resolve(root, 'hooks');
if (fs.existsSync(hooksDir)) {
  for (const e of fs.readdirSync(hooksDir)) {
    if (e.endsWith('.json')) {
      const json = JSON.parse(fs.readFileSync(path.join(hooksDir, e), 'utf8'));
      // Walk the JSON looking for script paths
      function walk(obj, key) {
        // Skip $comment fields — they're documentation, not paths
        if (key === '$comment') return;
        if (typeof obj === 'string' && (obj.includes('scripts/hooks/') || obj.includes('hooks-scripts/'))) {
          // Skip command strings — these are CLI invocations, not file paths.
          // e.g. "node \"<workflow-root>/scripts/hooks/lifecycle-hook-bootstrap.js\" stop:cost-tracker scripts/hooks/cost-tracker.js ..."
          if (/^\s*node\s/.test(obj.trim())) return;

          const scriptPath = obj.replace('<workflow-root>/', '');
          const resolved = path.resolve(root, scriptPath);
          if (!fs.existsSync(resolved)) {
            console.log('HOOKS-JSON MISSING: ' + e + ' -> ' + obj);
          }
        }
        if (obj && typeof obj === 'object') {
          for (const key of Object.keys(obj)) {
            walk(obj[key], key);
          }
        }
      }
      walk(json);  // top-level call, key is undefined so $comment won't be skipped there but we handle it above
    }
  }
}

if (missing === 0) {
  console.log('OK: All ' + total + ' local require() paths resolve correctly.');
} else {
  console.log('FAIL: ' + missing + ' missing require() paths.');
  process.exitCode = 1;
}