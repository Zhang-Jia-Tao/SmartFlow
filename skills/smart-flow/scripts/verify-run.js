#!/usr/bin/env node
/**
 * SmartFlow run-state verifier.
 *
 * 用法：
 *   node verify-run.js [repoRoot]          # 校验，PASS 退出码 0，FAIL 退出码 1
 *   node verify-run.js [repoRoot] --init   # 生成 .smartflow/run-state.json 骨架（不覆盖已存在）
 *
 * 只依赖 Node 内置模块；无网络、无第三方依赖。
 * 判据见 SKILL.md「运行状态与证据门禁」与 references/evidence-gates.md。
 */
'use strict';

const fs = require('fs');
const path = require('path');

const args = process.argv.slice(2);
const initMode = args.includes('--init');
const root = path.resolve(args.find((a) => !a.startsWith('--')) || '.');
const sfDir = path.join(root, '.smartflow');
const stateFile = path.join(sfDir, 'run-state.json');
const evDir = path.join(sfDir, 'evidence');

const problems = [];
const warnings = [];
const passes = [];

const fail = (m) => problems.push(m);
const warn = (m) => warnings.push(m);
const pass = (m) => passes.push(m);

function readJson(file) {
  try {
    const raw = fs.readFileSync(file, 'utf8').replace(/^\uFEFF/, ''); // 兼容 Windows 编辑器写入的 BOM
    return JSON.parse(raw);
  } catch {
    return null;
  }
}

function fileNonEmpty(rel) {
  if (!rel) return false;
  const p = path.isAbsolute(rel) ? rel : path.join(root, rel);
  try {
    return fs.statSync(p).size > 0;
  } catch {
    return false;
  }
}

function listEvidence() {
  try {
    return fs.readdirSync(evDir).filter((f) => fs.statSync(path.join(evDir, f)).isFile());
  } catch {
    return [];
  }
}

function writeJsonAtomic(file, obj) {
  fs.mkdirSync(path.dirname(file), { recursive: true });
  const tmp = file + '.tmp';
  fs.writeFileSync(tmp, JSON.stringify(obj, null, 2) + '\n', 'utf8');
  fs.renameSync(tmp, file);
}

// ---------------------------------------------------------------- --init
if (initMode) {
  if (fs.existsSync(stateFile)) {
    console.log(`SKIP: ${path.relative(root, stateFile)} 已存在，不覆盖。`);
    process.exit(0);
  }
  writeJsonAtomic(stateFile, {
    runId: new Date().toISOString() + '-smartflow',
    mode: 'smart',
    profilePath: '.smartflow/requirement-profile.json',
    capabilities: { probedAt: null, probes: [], primaryBuild: null, fallback: null },
    conventions: [],
    phases: {},
    contract: { identifiers: [], persistence: [], dialect: null },
    requirementTraceability: [],
    gates: {},
    claims: [],
    provenance: {},
    reviewFindings: []
  });
  fs.mkdirSync(evDir, { recursive: true });
  console.log(`INIT: 已创建 ${path.relative(root, stateFile)} 与 .smartflow/evidence/`);
  process.exit(0);
}

// ---------------------------------------------------------------- checks
const st = readJson(stateFile);
if (!st) {
  fail('.smartflow/run-state.json 不存在或不是合法 JSON —— 先执行 `node verify-run.js . --init` 并按 phase 填充');
} else {
  // G1
  const cap = st.capabilities || {};
  if (!cap.probedAt) fail('G1: capabilities.probedAt 未填 —— 能力探针没做过');
  else if (!Array.isArray(cap.probes) || cap.probes.length === 0) fail('G1: capabilities.probes 为空 —— 至少记录一条命令与其 exitCode');
  else pass(`G1 能力探针：${cap.probes.length} 条命令；primaryBuild=${cap.primaryBuild || '(未指定)'}`);

  // phases
  const phases = st.phases || {};
  const required = ['0', '1', '2', '4', '5', '6', '7', '8'];
  for (const p of required) {
    const rec = phases[p];
    if (!rec) {
      fail(`phase ${p}: 未记录状态（应为 done 或 skipped+reason）`);
      continue;
    }
    if (rec.status === 'skipped') {
      if (!rec.reason) fail(`phase ${p}: skipped 但没写 reason`);
      else warn(`phase ${p}: skipped（${rec.reason}）`);
    } else if (rec.status !== 'done') {
      fail(`phase ${p}: 状态 ${rec.status || '空'}，应为 done/skipped`);
    }
  }

  // G2
  const c = st.contract || {};
  const idOk = Array.isArray(c.identifiers) && c.identifiers.length > 0;
  const perOk = Array.isArray(c.persistence) && c.persistence.length > 0;
  if (!idOk) fail('G2: contract.identifiers 为空 —— 需求点名的接口/字段/函数名未逐字核对');
  if (!perOk) fail('G2: contract.persistence 为空 —— 未记录真实表 schema（主键/非空/唯一索引）');
  if (!c.dialect) fail('G2: contract.dialect 未填 —— DDL/DML 方言未确认');
  if (idOk && perOk && c.dialect) {
    const mismatch = c.identifiers.filter((i) => i && i.match === false);
    if (mismatch.length) warn(`G2: ${mismatch.length} 个标识符与需求不一致（需列入待确认项）：` + mismatch.map((m) => `${m.spec}→${m.impl}`).join(', '));
    else pass('G2 契约核对：标识符全一致、schema 已记录、方言已确认');
  }

  // G3
  const g = st.gates || {};
  const G3 = g.G3;
  if (!G3) fail('G3: gates.G3 未记录 —— 没有编译证据');
  else if (G3.status !== 'pass') fail(`G3: status=${G3.status || '空'}（${G3.reason || '未说明'}）`);
  else if (typeof G3.exitCode !== 'number') fail('G3: exitCode 未记录');
  else if (G3.exitCode !== 0) fail(`G3: exitCode=${G3.exitCode}，编译未通过`);
  else if (!fileNonEmpty(G3.evidence)) fail(`G3: 证据文件缺失或为空（${G3.evidence || '未填'}）`);
  else if (G3.testsCompiled !== true) fail('G3: testsCompiled 必须为 true —— 测试源码也要编译');
  else pass('G3 编译：exitCode=0，主源码与测试源码均编译通过');

  // G4
  const G4 = g.G4;
  if (!G4 || G4.status !== 'pass') fail('G4: 运行期冒烟未通过（每个新增函数/接口/SQL 必须真实调用）');
  else if (!fileNonEmpty(G4.evidence)) fail(`G4: 证据文件缺失或为空（${G4.evidence || '未填'}）`);
  else pass(`G4 冒烟：${G4.cases || '?'} 个用例，证据 ${G4.evidence}`);

  // G5
  const trace = st.requirementTraceability || [];
  if (!Array.isArray(trace) || trace.length === 0) fail('G5: requirementTraceability 为空 —— 需求未拆成可勾选条目');
  else {
    const bad = trace.filter((t) => !t || !t.id || !['done', 'partial', 'skipped', 'todo'].includes(t.status));
    if (bad.length) fail(`G5: ${bad.length} 个追溯项缺 id 或状态非法`);
    const open = trace.filter((t) => t && t.status !== 'done');
    if (open.length) warn(`G5: ${open.length}/${trace.length} 项未闭环：` + open.map((t) => `${t.id}(${t.status}${t.note ? ':' + t.note : ''})`).join(', '));
    const doneItems = trace.filter((t) => t && t.status === 'done');
    if (doneItems.length && !fileNonEmpty(G4 && G4.evidence)) fail('G5: 有 done 项但缺少 G4 冒烟证据');
  }
  const claims = st.claims || [];
  if (!Array.isArray(claims) || claims.length === 0) warn('G5: claims 为空 —— 文档里的数量型断言未登记（无断言可填 []，但需确认）');
  claims.forEach((cl, i) => {
    if (!cl || cl.command == null || cl.command === '') fail(`G5: claims[${i}] 缺少验证命令`);
    else if (String(cl.expected) !== String(cl.actual)) fail(`G5: claims[${i}] 不一致 expected=${cl.expected} actual=${cl.actual}${cl.claim ? '（' + cl.claim + '）' : ''}`);
  });
  if (claims.length && claims.every((cl) => cl && String(cl.expected) === String(cl.actual) && cl.command)) pass(`G5 断言核对：${claims.length} 条断言全部有命令支撑`);

  // G6
  const G6 = g.G6;
  if (!G6 || G6.status !== 'pass') fail('G6: 独立评审未记录');
  else if (!G6.agent) fail('G6: 未记录评审 agent');
  else if (G6.sameContext === true) fail('G6: sameContext=true —— 同一上下文自审不算评审');
  else if (!fileNonEmpty(G6.evidence)) fail(`G6: 证据文件缺失或为空（${G6.evidence || '未填'}）`);
  else pass(`G6 独立评审：${G6.agent}`);

  // G7
  const G7 = g.G7;
  if (!G7 || G7.status !== 'pass') fail('G7: 交付完整性未通过');
  else {
    if (Array.isArray(G7.untrackedDeliverables) && G7.untrackedDeliverables.length) fail('G7: 仍有未跟踪交付物：' + G7.untrackedDeliverables.join(', '));
    if (!G7.commit) warn('G7: commit message 未记录');
    if (!fileNonEmpty(G7.evidence)) fail(`G7: 证据文件缺失或为空（${G7.evidence || '未填'}）`);
    if (!problems.some((p) => p.startsWith('G7: 仍有') || p.startsWith('G7: 证据'))) pass('G7 交付完整');
  }

  // provenance
  const prov = st.provenance || {};
  if (Array.isArray(prov.readOtherImplementations) && prov.readOtherImplementations.length && !prov.decision) {
    fail('provenance: 读过其他实现但未写 decision（复用还是重写）');
  }

  // delegation（编排形态自证）
  const delegation = st.delegation || [];
  if (!Array.isArray(delegation)) fail('delegation: 必须是数组');
  else {
    const byPhase = (p) => delegation.filter((d) => d && String(d.phase) === p);
    const p6 = byPhase('6');
    const p7 = byPhase('7');
    const inline6 = p6.some((d) => d.inline === true && d.purpose);
    const inline7 = p7.some((d) => d.inline === true && d.purpose);
    if (p6.length === 0) fail('delegation: phase 6 没有任何 Skill/Agent 调用记录 —— 编排未生效（如确为内联，写 {phase:"6", inline:true, purpose:"..."}）');
    else if (!inline6 && !p6.some((d) => d.target)) fail('delegation: phase 6 记录缺少 target');
    if (p7.length === 0) fail('delegation: phase 7 没有任何 Skill/Agent 调用记录 —— 编排未生效');
    else if (!inline7 && !p7.some((d) => d.target)) fail('delegation: phase 7 记录缺少 target');
    if (p6.length && p7.length) pass(`delegation: phase6=${p6.length} 条、phase7=${p7.length} 条`);
  }

  // review findings
  const rf = st.reviewFindings || [];
  const openFatal = rf.filter((f) => f && f.fixed === false && /fatal|致命/i.test(String(f.severity)));
  if (openFatal.length) fail(`reviewFindings: ${openFatal.length} 个致命问题未修（` + openFatal.map((f) => f.file || f.issue).join(', ') + '）');
}

// evidence dir sanity
if (!fs.existsSync(evDir)) fail('.smartflow/evidence/ 目录不存在 —— 证据必须落盘');
else {
  const files = listEvidence();
  if (files.length === 0) warn('.smartflow/evidence/ 为空');
}

// ---------------------------------------------------------------- report
const line = '─'.repeat(64);
console.log(line);
console.log(`SmartFlow 运行校验  root=${root}`);
console.log(line);
for (const p of passes) console.log('  PASS  ' + p);
for (const w of warnings) console.log('  WARN  ' + w);
for (const p of problems) console.log('  FAIL  ' + p);
console.log(line);
console.log(
  `RESULT: ${problems.length === 0 ? 'PASS' : 'FAIL'}  (pass=${passes.length}, warn=${warnings.length}, fail=${problems.length})`
);
if (problems.length) console.log('下一步：逐条补齐证据或修掉问题，然后重跑本脚本；不要在 FAIL 状态下宣称"已完成"。');
process.exit(problems.length === 0 ? 0 : 1);
