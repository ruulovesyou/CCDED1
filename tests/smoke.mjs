import { readFile } from 'node:fs/promises';
const bundle = await readFile(new URL('../dist/Library.lua', import.meta.url), 'utf8');
const required = ['Signal','State','Theme','Runtime','Lifecycle','Component','Registry','Factory','Window','Tab','Storage','init'];
for (const name of required) if (!bundle.includes(`"${name}"`)) throw new Error(`missing module ${name}`);
const example = await readFile(new URL('../example.lua', import.meta.url), 'utf8');
const demo = await readFile(new URL('../demo.lua', import.meta.url), 'utf8');
for (const name of ['Button','Toggle','Checkbox','Slider','Dropdown','MultiSelectDropdown','Textbox','Keybind','ColorPicker','RadioGroup','CheckboxGroup','Label','Paragraph','Badge','ProgressBar','ImageViewer','Tooltip','Modal','ConfirmationDialog','Notification','ContextMenu','Search','Favorites','Settings']) if (!example.includes(`Create${name}`)) throw new Error(`missing API ${name}`);
if (!demo.includes('local Library = require("init")') || demo.length < 10000) throw new Error('demo is not standalone bundled output');
console.log(`bundle smoke passed; ${required.length} modules and 25 component APIs present`);
