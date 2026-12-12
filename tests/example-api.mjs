import { readFile } from 'node:fs/promises';

const example = await readFile(new URL('../example.lua', import.meta.url), 'utf8');
const factory = await readFile(new URL('../src/components/Factory.lua', import.meta.url), 'utf8');
const components = ['Button', 'Toggle', 'Slider', 'Dropdown', 'Textbox', 'Keybind', 'ColorPicker', 'Label', 'Paragraph', 'Divider', 'Stat', 'Progress', 'Console', 'Notification', 'Toast', 'Popup', 'Tooltip'];
for (const name of components) {
  if (!factory.includes(`"${name}"`)) throw new Error(`source constructor missing: Create${name}`);
  if (!example.includes(`:Create${name}(`)) throw new Error(`example constructor missing: Create${name}`);
}
for (const property of ['name', 'value', 'callback', 'options', 'min', 'max', 'increment', 'icon', 'placeholder']) {
  if (!example.includes(`${property} =`)) throw new Error(`example property missing: ${property}`);
}
for (const method of ['SetTheme', 'Hide', 'Show', 'Get', 'Set', 'Lock', 'Unlock', 'Unload']) {
  if (!example.includes(`:${method}(`) && !example.includes(`.${method}(`)) throw new Error(`example method missing: ${method}`);
}
console.log(`example API coverage passed; ${components.length} direct tab constructors and settings methods verified`);
