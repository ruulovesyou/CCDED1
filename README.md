# CCD_UI v1.0.0-alpha

Dependency-free, modular Luau UI architecture with capability-gated Roblox rendering. The source is organized into components, utility services, themes, layout, and storage. Components expose `Get`, `Set`, `OnChanged`, locking, ordering, and removal contracts.

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/ruulovesyou/CCDED1/main/dist/Library.lua"))()
local window = Library:CreateWindow({ name = "Example UI", subtitle = "v1.0", theme = "dark" })
local tab = window:CreateTab({ name = "General" })
local toggle = tab:CreateToggle({ name = "Enabled", value = false, callback = print })
toggle:Set(true)
```

Build with `node build.mjs`, then load `dist/Library.lua` or `dist/demo.lua` through `loadstring(game:HttpGet(URL))()`. The generated files are standalone executor artifacts and contain no runtime filesystem imports or ModuleScript requirements. Roblox rendering is capability-gated; headless state and lifecycle behavior remains usable without GUI capabilities.

Components: Window, Titlebar, Sidebar, Tab, Section, Group, Button, Toggle, Slider, Dropdown, Textbox/Input, Keybind, ColorPicker, Label, Paragraph, Divider, Stat, Progress, Console, Notification, Toast, Popup, and Tooltip.

Live Roblox rendering is UNVERIFIED in this workspace because no Roblox runtime is available.

Live Roblox behavior is UNVERIFIED in this workspace.
