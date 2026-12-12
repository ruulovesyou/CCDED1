import { readdir, readFile, mkdir, writeFile } from 'node:fs/promises';
import path from 'node:path';
const root = new URL('.', import.meta.url).pathname.replace(/^\//, '').replaceAll('/', path.sep);
const files = [];
async function walk(dir) { for (const e of await readdir(dir, { withFileTypes: true })) { const p = path.join(dir, e.name); if (e.isDirectory()) await walk(p); else if (e.name.endsWith('.lua')) files.push(p); } }
await walk(path.join(root, 'src'));
const modules = {};
for (const file of files) { const key = path.basename(file, '.lua'); modules[key] = await readFile(file, 'utf8'); }
const out = `-- bebebe UI Library v0.1.0-alpha | generated ${new Date().toISOString()}\nlocal modules = {}\nlocal sources = ${JSON.stringify(modules)}\nlocal function require(name) if modules[name] then return modules[name] end local chunk, err = loadstring(sources[name], "@" .. name .. ".lua") if not chunk then error(err) end if setfenv then setfenv(chunk, setmetatable({ require = require }, { __index = _G })) end local value = chunk() modules[name] = value return value end\nreturn require("init")\n`;
await mkdir(path.join(root, 'dist'), { recursive: true }); await writeFile(path.join(root, 'dist', 'Library.lua'), out);
console.log(`bundled ${files.length} modules -> dist/Library.lua`);
