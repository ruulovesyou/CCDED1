import { readdir, readFile, mkdir, writeFile } from 'node:fs/promises';
import path from 'node:path';
const root = new URL('.', import.meta.url).pathname.replace(/^\//, '').replaceAll('/', path.sep);
const files = [];
async function walk(dir) { for (const e of (await readdir(dir, { withFileTypes: true })).sort((a,b)=>a.name.localeCompare(b.name))) { const p = path.join(dir, e.name); if (e.isDirectory()) await walk(p); else if (e.name.endsWith('.lua')) files.push(p); } }
await walk(path.join(root, 'src'));
const modules = {};
for (const file of files) { const key = path.basename(file, '.lua'); modules[key] = (await readFile(file, 'utf8')).replace(/\brequire\s*\(/g, '__bebebe_require('); }
const entries = Object.keys(modules).sort().map(k => `__bebebe_sources[${JSON.stringify(k)}] = ${JSON.stringify(modules[k])}`).join('\n');
const header = `-- CCD_UI v1.0.0-alpha | deterministic self-contained bundle\nlocal __bebebe_modules = {}\nlocal __bebebe_sources = {}\n${entries}\nlocal function __bebebe_require(name) if __bebebe_modules[name] then return __bebebe_modules[name] end local source = __bebebe_sources[name] if not source then error('missing bundled module: '..name) end local chunk, err = loadstring(source, '@' .. name .. '.lua') if not chunk then error(err) end if setfenv then setfenv(chunk, setmetatable({ __bebebe_require = __bebebe_require }, { __index = _G })) end local value = chunk() __bebebe_modules[name] = value return value end\n`;
const out = `${header}return __bebebe_require("init")\n`;
const demoSource = (await readFile(path.join(root, 'example.lua'), 'utf8')).replace(/^local Library = require\("src"\)\r?\n/, 'local Library = __bebebe_require("init")\n');
const demo = `${header}${demoSource}`;
await mkdir(path.join(root, 'dist'), { recursive: true }); await writeFile(path.join(root, 'dist', 'Library.lua'), out); await writeFile(path.join(root, 'dist', 'demo.lua'), demo); await writeFile(path.join(root, 'demo.lua'), demo);
console.log(`bundled ${files.length} modules -> dist/Library.lua`);
