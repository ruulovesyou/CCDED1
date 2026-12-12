-- Standalone executor loader:
-- local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/ruulovesyou/CCDED1/main/dist/Library.lua"))()
local Library = Library or (getgenv and getgenv().CCD_UI)
assert(Library, "Load dist/Library.lua before running this example")

local window = Library:CreateWindow({ name = "CCD_UI component gallery", subtitle = "Every public component", theme = "dark" })
local controls = window:CreateTab({ name = "Controls" })
local display = window:CreateTab({ name = "Display" })
local overlays = window:CreateTab({ name = "Overlays" })

-- Structural: Tab, Section, and Group.
local inputSection = controls:CreateSection({ name = "Interactive components" })
local inputGroup = inputSection:CreateGroup({ name = "Input group", layout = "vertical" })

-- Interactive: Button, Toggle, Slider, Dropdown, Textbox/Input, Keybind, ColorPicker.
inputGroup:CreateButton({ name = "Button", callback = function() print("button pressed") end })
inputGroup:CreateToggle({ name = "Toggle", value = false, callback = print })
inputGroup:CreateSlider({ name = "Slider", value = 50, min = 0, max = 100, increment = 1 })
inputGroup:CreateDropdown({ name = "Dropdown", value = "One", options = { "One", "Two", "Three" } })
inputGroup:CreateTextbox({ name = "Textbox", placeholder = "Type here" })
inputGroup:CreateInput({ name = "Input alias", placeholder = "Also a textbox" })
inputGroup:CreateKeybind({ name = "Keybind" })
inputGroup:CreateColorPicker({ name = "Color picker", value = Color3.fromRGB(212, 212, 212) })

-- Display: Label, Paragraph, Divider, Stat, Progress, Console.
local displaySection = display:CreateSection({ name = "Display components" })
displaySection:CreateLabel({ name = "Label", value = "A short piece of text" })
displaySection:CreateParagraph({ name = "Paragraph", value = "Wrapped descriptive text for a longer explanation." })
displaySection:CreateDivider({ name = "Divider" })
displaySection:CreateStat({ name = "Stat", value = 128 })
displaySection:CreateProgress({ name = "Progress", value = 72, max = 100 })
displaySection:CreateConsole({ name = "Console", value = "[INFO] Console output" })

-- Overlays: Notification, Toast, Popup, Tooltip.
local overlaySection = overlays:CreateSection({ name = "Overlay components" })
overlaySection:CreateNotification({ name = "Notification", value = "A dismissible notification" })
overlaySection:CreateToast({ name = "Toast", value = "A lightweight timed message" })
overlaySection:CreatePopup({ name = "Popup", value = "A modal dialog" })
overlaySection:CreateTooltip({ name = "Tooltip", value = "Contextual help text" })

-- Getter/setter, locking, silent updates, visibility, and cleanup contracts.
local apiToggle = inputGroup:CreateToggle({ name = "API test", value = false })
apiToggle:OnChanged(function(value) print("API test:", value) end)
apiToggle:Set(true)
apiToggle:Set(false, true)
apiToggle:Lock("Locked by showcase")
apiToggle:Unlock()
window:Hide(); window:Show()

return Library
