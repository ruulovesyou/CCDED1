-- Executor usage: loadstring(game:HttpGet("https://raw.githubusercontent.com/ruulovesyou/CCDED1/main/dist/Library.lua"))()



local Library = Library or (getgenv and getgenv().CCD_UI)
assert(Library, "Use the public loadstring(HttpGet(...)) loader before running this example")
local window = Library:CreateWindow({ name = "CCD_UI showcase", subtitle = "v1.0.0-alpha", theme = "dark" })
local tab = window:CreateTab("Dashboard")
tab:CreateSubTab("Overview")
local left = tab:CreateSection("Controls")
local right = tab:CreateSection("Inspection")
for _, item in ipairs({
    left:CreateButton({ name = "Apply", callback = function() print("apply") end }),
    left:CreateToggle({ name = "Enabled", value = true, callback = function(value) print("enabled", value) end }),
    left:CreateSlider({ name = "Opacity", value = 94, min = 0, max = 100 }),
    left:CreateDropdown({ name = "Profile", value = "Default", options = { "Default", "Compact" } }),
    left:CreateTextbox({ name = "Name", placeholder = "Display name" }), left:CreateKeybind({ name = "Hotkey" }), left:CreateColorPicker({ name = "Accent" }),
    right:CreateLabel({ name = "Status", value = "Ready" }),
    right:CreateParagraph({ name = "About", value = "Standalone executor UI with lifecycle cleanup." }),
    right:CreateProgress({ name = "Progress", value = 72 }), right:CreateTooltip({ name = "Help", value = "Contextual help" }),
    right:CreateNotification({ name = "Ready", value = "Showcase loaded" }), right:CreatePopup({ name = "Details" }),
}) do item:OnChanged(function(key, value) print(item.Name, key, value) end) end
return Library
