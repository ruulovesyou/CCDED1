import { readdir, readFile, mkdir, writeFile } from 'node:fs/promises';
import path from 'node:path';
const root = new URL('.', import.meta.url).pathname.replace(/^\//, '').replaceAll('/', path.sep);
const files = [];
async function walk(dir) { for (const e of (await readdir(dir, { withFileTypes: true })).sort((a,b)=>a.name.localeCompare(b.name))) { const p = path.join(dir, e.name); if (e.isDirectory()) await walk(p); else if (e.name.endsWith('.lua')) files.push(p); } }
await walk(path.join(root, 'src'));
const modules = {};
const include = files.filter(file => !/[\\/]utility[\\/]|[\\/]themes[\\/]|[\\/]components[\\/](button|colorPicker|console|divider|dropdown|group|keybind|label|notification|paragraph|popup|progress|section|sidebar|slider|stat|tab|textbox|titlebar|toast|toggle|tooltip|window)\.lua$/.test(file));
for (const file of include) { const key = path.basename(file, '.lua'); if (modules[key]) throw new Error(`duplicate module identifier: ${key}`); modules[key] = (await readFile(file, 'utf8')).replace(/\brequire\s*\(/g, '__ccd_require('); }
const factories = Object.keys(modules).sort().map(k => `__ccd_factories[${JSON.stringify(k)}] = function(__ccd_require)\n${modules[k]}\nend`).join('\n');
const header = `-- CCD_UI v1.0.0-alpha | executor standalone | static module factories | runtime revision 2\nlocal __ccd_modules = {}\nlocal __ccd_factories = {}\n${factories}\nlocal function __ccd_require(name) if __ccd_modules[name] ~= nil then return __ccd_modules[name] end local factory = __ccd_factories[name] if not factory then error('missing bundled module: '..name) end local value = factory(__ccd_require) __ccd_modules[name] = value return value end\n`;
const out = `${header}return __ccd_require("init")\n`;
const demoSource = (await readFile(path.join(root, 'example.lua'), 'utf8')).replace(/^local Library = .*\r?\n/m, 'local Library = __ccd_require("init")\n');
const demo = `${header}${demoSource}`;
await mkdir(path.join(root, 'dist'), { recursive: true }); await writeFile(path.join(root, 'dist', 'Library.lua'), out); await writeFile(path.join(root, 'dist', 'demo.lua'), demo); await writeFile(path.join(root, 'demo.lua'), demo);
console.log(`bundled ${files.length} modules -> dist/Library.lua`);
