// node tools/check.js -- syntax, TOC against disk, stray globals, strings in
// all languages, copies current. Needs VuloForeverUI next to this folder.
const fs = require("fs"), path = require("path"), cp = require("child_process");
const root = path.join(__dirname, "..");
const lp = require(path.join(root, "..", "VuloForeverUI", "tools", "node_modules", "luaparse"));
const read = f => fs.readFileSync(path.join(root, f), "utf8");
const errors = [];
const listed = read("VuloBiom.toc").split(/\r?\n/).filter(l => l && !l.startsWith("#")).map(l => l.replace(/\\/g, "/"));
const onDisk = [...fs.readdirSync(root), ...fs.readdirSync(path.join(root, "Shared")).map(f => "Shared/" + f)].filter(f => f.endsWith(".lua"));
for (const f of listed) if (!onDisk.includes(f)) errors.push("in the TOC, not on disk: " + f);
for (const f of onDisk) if (!listed.includes(f)) errors.push("on disk, not in the TOC: " + f);
const OWN = new Set(["VuloBiomDB", "VuloBiomCharDB", "SLASH_VULOBIOM1"]);
const keys = new Set();
for (const f of onDisk) {
  let ast;
  try { ast = lp.parse(read(f), { luaVersion: "5.1", scope: true }); } catch (e) { errors.push(f + ": " + e.message); continue; }
  (function walk(n) {
    if (!n || typeof n !== "object") return;
    if (Array.isArray(n)) return n.forEach(walk);
    if (n.type === "AssignmentStatement") for (const v of n.variables)
      if (v.type === "Identifier" && !v.isLocal && !OWN.has(v.name)) errors.push(f + ": writes the global " + v.name);
    if (n.type === "IndexExpression" && n.base.name === "L" && n.index.type === "StringLiteral") keys.add(n.index.raw);
    for (const k in n) walk(n[k]);
  })(ast.body);
}
const strings = read("Shared/Strings.lua") + read("Locales.lua");
for (const code of ["deDE", "frFR", "esES", "ptBR", "ruRU"]) {
  const have = strings.split('ns.AddStrings("').filter(b => b.startsWith(code)).join("");
  for (const k of keys) if (!have.includes("[" + k + "] =")) errors.push(code + " lacks " + k);
}
const sync = cp.spawnSync("python3", [path.join(__dirname, "sync.py"), "--check"], { encoding: "utf8" });
if (sync.status) errors.push("copies: " + (sync.stdout + sync.stderr).trim());
errors.forEach(e => console.log("  " + e));
console.log(errors.length ? "RESULT: FAIL" : `RESULT: OK (${onDisk.length} files, ${keys.size} strings)`);
process.exit(errors.length ? 1 : 0);
