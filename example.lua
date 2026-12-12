-- CCD_UI standalone showcase.
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/ruulovesyou/CCDED1/main/dist/Library.lua"))()

local window = Library:CreateWindow({
    name = "CCD_UI Showcase",
    subtitle = "Rayfield Gen2-style API example",
    theme = "dark",
    icon = "rbxassetid://0",
})

local controls = window:CreateTab({ name = "Controls", icon = "settings" })
local display = window:CreateTab({ name = "Display", icon = "info" })
local layout = window:CreateTab({ name = "Layout", icon = "layout" })
local overlays = window:CreateTab({ name = "Overlays", icon = "bell" })
local settings = window:CreateTab({ name = "Settings", icon = "sliders" })

-- Controls: constructors work directly on tabs; wrappers are optional.
controls:CreateButton({ name = "Say hello", icon = "hand", callback = function() print("Hello from CCD_UI") end })
local enabled = controls:CreateToggle({ name = "Enabled", value = true, callback = function(value) print("Enabled:", value) end })
controls:CreateSlider({ name = "Volume", value = 65, min = 0, max = 100, increment = 5, callback = function(value) print("Volume:", value) end })
controls:CreateDropdown({ name = "Profile", value = "Balanced", options = { "Quiet", "Balanced", "Performance" }, callback = function(value) print("Profile:", value) end })
controls:CreateTextbox({ name = "Display name", value = "Builder", placeholder = "Enter a name", callback = function(value) print("Name:", value) end })
controls:CreateKeybind({ name = "Quick action", value = "RightShift", callback = function(value) print("Keybind:", value) end })
controls:CreateColorPicker({ name = "Accent color", value = Color3.fromRGB(212, 212, 212), callback = function(value) print("Accent changed", value) end })

-- Display.
display:CreateLabel({ name = "Status", value = "All systems nominal" })
display:CreateParagraph({ name = "About", value = "A compact, standalone Luau interface with no ModuleScript setup." })
display:CreateDivider({ name = "Metrics" })
display:CreateStat({ name = "Active users", value = 128 })
display:CreateProgress({ name = "Task progress", value = 72, min = 0, max = 100 })
display:CreateConsole({ name = "Console", value = "[INFO] Showcase loaded" })

-- Layout: Sections and Groups are optional organization helpers.
local section = layout:CreateSection({ name = "Optional section" })
section:CreateLabel({ name = "Section label", value = "Components can also live in a section." })
local group = layout:CreateGroup({ name = "Optional group" })
group:CreateButton({ name = "Grouped action", callback = function() print("Grouped action") end })
group:CreateToggle({ name = "Grouped toggle", value = false })

-- Overlays.
overlays:CreateNotification({ name = "Notification", value = "Settings saved successfully" })
overlays:CreateToast({ name = "Toast", value = "This is a lightweight message" })
overlays:CreatePopup({ name = "Popup", value = "This is a modal-style dialog" })
overlays:CreateTooltip({ name = "Tooltip", value = "Helpful context appears here" })

-- Settings and lifecycle contracts.
settings:CreateButton({ name = "Use light theme", callback = function() Library:SetTheme("light") end })
settings:CreateButton({ name = "Use dark theme", callback = function() Library:SetTheme("dark") end })
settings:CreateButton({ name = "Hide window", callback = function() window:Hide() end })
settings:CreateButton({ name = "Show window", callback = function() window:Show() end })
settings:CreateButton({ name = "Read enabled value", callback = function() print("Enabled:", enabled:Get()) end })
settings:CreateButton({ name = "Enable silently", callback = function() enabled:Set(true, true) end })
settings:CreateButton({ name = "Lock enabled", callback = function() enabled:Lock("Demo lock") end })
settings:CreateButton({ name = "Unlock enabled", callback = function() enabled:Unlock() end })
settings:CreateButton({ name = "Unload", callback = function() window:Unload() end })

return Library
