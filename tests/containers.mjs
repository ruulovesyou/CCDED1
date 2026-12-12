import { readFile } from 'node:fs/promises';

const factory = await readFile(new URL('../src/components/Factory.lua', import.meta.url), 'utf8');
const tab = await readFile(new URL('../src/layout/Tab.lua', import.meta.url), 'utf8');
const example = await readFile(new URL('../example.lua', import.meta.url), 'utf8');
const componentFiles = ['button','toggle','slider','dropdown','textbox','keybind','colorPicker','label','paragraph','divider','stat','progress','console','notification','toast','popup','tooltip','section','group'];
const constructors = ['Button', 'Toggle', 'Slider', 'Dropdown', 'Textbox', 'Keybind', 'ColorPicker', 'Label', 'Paragraph', 'Divider', 'Stat', 'Progress', 'Console', 'Notification', 'Toast', 'Popup', 'Tooltip', 'Section', 'Group'];
for (const name of constructors) {
  if (!factory.includes(`"${name}"`)) throw new Error(`Factory missing ${name}`);
  if (!example.includes(`Create${name}`)) throw new Error(`example missing Create${name}`);
}
for (const name of componentFiles) {
  const source = await readFile(new URL(`../src/components/${name}.lua`, import.meta.url), 'utf8');
  if (/^return\s+require\(['"]Component['"]\)/m.test(source)) throw new Error(`placeholder implementation: ${name}`);
  if (!source.includes('function M.new')) throw new Error(`missing concrete constructor: ${name}`);
}
if (!factory.includes('function attach(container)')) throw new Error('container attachment helper missing');
if (!factory.includes('while current do')) throw new Error('ancestor window resolution missing');
if (!factory.includes('guiClass(kind)')) throw new Error('component GUI class mapping missing');
if (!factory.includes('gui:IsA("TextLabel") or gui:IsA("TextButton") or gui:IsA("TextBox")')) throw new Error('text property validation missing');
if (!factory.includes('local target = parent.Gui or window.Content')) throw new Error('nested GUI parent resolution missing');
if (!factory.includes('UIListLayout')) throw new Error('layout spacing missing');
if (!factory.includes('item.Lifecycle:Add')) throw new Error('GUI connection lifecycle ownership missing');
if (!tab.includes('Factory.Attach(Tab)')) throw new Error('tab constructor inheritance missing');
if (!tab.includes('Factory.CreateSection(self, config)')) throw new Error('section factory delegation missing');
console.log(`container regression passed; ${constructors.length} constructors attached through Tab, Section, and Group paths`);
