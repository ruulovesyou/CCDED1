local Library = require("src")
local window = Library:CreateWindow("bebebe v3", { Size = { 540, 320 } })
local tab = window:CreateTab("Dashboard")
tab:CreateSubTab("Overview")
local left = tab:CreateSection("Controls")
local right = tab:CreateSection("Inspection")
for _, item in ipairs({
    left:CreateButton("Apply", { Callback = function() print("apply") end }),
    left:CreateToggle("Enabled", { Default = true, Callback = function(value) print("enabled", value) end }),
    left:CreateCheckbox("Safe mode", { Default = true }),
    left:CreateSlider("Opacity", { Default = 94, Min = 0, Max = 100 }),
    left:CreateDropdown("Profile", { Default = "Default" }),
    left:CreateMultiSelectDropdown("Tags", { Default = {} }),
    left:CreateTextbox("Name"), left:CreateKeybind("Hotkey"), left:CreateColorPicker("Accent"),
    right:CreateRadioGroup("Mode"), right:CreateCheckboxGroup("Features"), right:CreateLabel("Status"),
    right:CreateParagraph("All components use shared tokens and lifecycle cleanup."), right:CreateBadge("ALPHA"),
    right:CreateProgressBar("Progress", { Default = 72 }), right:CreateImageViewer("Preview"), right:CreateTooltip("Help"),
    right:CreateModal("Details"), right:CreateConfirmationDialog("Confirm"), right:CreateNotification("Ready"),
    right:CreateContextMenu("Actions"), right:CreateSearch("Search"), right:CreateFavorites("Favorites"), right:CreateSettings("Settings"),
}) do item:OnChanged(function(key, value) print(item.Name, key, value) end) end
return Library
