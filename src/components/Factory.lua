local Component, Registry = require("Component"), require("Registry")
local Factory = {}
local function method(kind)
    return function(parent, config)
        if type(config) == "string" then config = { Name = config } end
        local item = Component.new(kind, config, parent)
        item.Parent = parent; parent.Children = parent.Children or Registry.new(); parent.Children:Add(item)
        if config and config.Default ~= nil then item:Set(config.Default, true) end
        if config and (config.Callback or config.callback) then item:OnChanged(function(value) if not item.Disabled then pcall(config.Callback or config.callback, value, item) end end) end
        return item
    end
end
for _, kind in ipairs({ "Button", "Toggle", "Slider", "Dropdown", "Textbox", "Keybind", "ColorPicker", "Label", "Paragraph", "Divider", "Stat", "Progress", "Console", "Notification", "Toast", "Popup", "Tooltip", "Section", "Group" }) do Factory["Create" .. kind] = method(kind) end
Factory.CreateInput = Factory.CreateTextbox
return Factory
