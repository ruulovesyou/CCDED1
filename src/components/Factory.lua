local Component, Registry = require("Component"), require("Registry")
local Factory = {}
local function method(kind)
    return function(parent, name, config)
        local item = Component.new(kind, name, config)
        item.Parent = parent; parent.Children = parent.Children or Registry.new(); parent.Children:Add(item)
        if config and config.Default ~= nil then item:Set("Value", config.Default) end
        if config and config.Callback then item:OnChanged(function(_, value) if not item.Disabled then pcall(config.Callback, value, item) end end) end
        return item
    end
end
for _, kind in ipairs({ "Button", "Toggle", "Checkbox", "Slider", "Dropdown", "MultiSelectDropdown", "Textbox", "Keybind", "ColorPicker", "RadioGroup", "CheckboxGroup", "Label", "Paragraph", "Badge", "ProgressBar", "ImageViewer", "Tooltip", "Modal", "ConfirmationDialog", "Notification", "ContextMenu", "Search", "Favorites", "Settings" }) do Factory["Create" .. kind] = method(kind) end
return Factory
