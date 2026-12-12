local Component, Registry = require("Component"), require("Registry")
local Factory = {}
local function method(kind)
    return function(parent, config)
        if type(config) == "string" then config = { Name = config } end
        local item = Component.new(kind, config, parent)
        item.Parent = parent; parent.Children = parent.Children or Registry.new(); parent.Children:Add(item)
        if kind == "Section" or kind == "Group" then
            for childName, childConstructor in pairs(Factory) do
                item[childName] = function(self, childConfig) return childConstructor(self, childConfig) end
            end
        end
        if parent.Window and parent.Window.Content then item.Gui = parent.Window.Library.Runtime:Create(kind == "Button" and "TextButton" or "TextLabel"); item.Gui.Name = item.Name; item.Gui.Text = tostring(config and (config.Text or config.Value or config.value or item.Name) or item.Name); item.Gui.Size = UDim2.new(1, -6, 0, 28); item.Gui.BackgroundColor3 = Color3.fromRGB(36,36,36); item.Gui.TextColor3 = Color3.fromRGB(238,238,238); item.Gui.Parent = parent.Window.Content end
        if config and config.Default ~= nil then item:Set(config.Default, true) end
        if item.Gui and item.Gui:IsA("TextButton") then item.Gui.Activated:Connect(function() if not item.Disabled then if kind == "Toggle" then item:Set(not item:Get()) else item.Changed:Fire(item:Get(), nil, item) end end end) end
        if config and (config.Callback or config.callback) then item:OnChanged(function(value) if not item.Disabled then pcall(config.Callback or config.callback, value, item) end end) end
        return item
    end
end
for _, kind in ipairs({ "Button", "Toggle", "Slider", "Dropdown", "Textbox", "Keybind", "ColorPicker", "Label", "Paragraph", "Divider", "Stat", "Progress", "Console", "Notification", "Toast", "Popup", "Tooltip", "Section", "Group" }) do Factory["Create" .. kind] = method(kind) end
Factory.CreateInput = Factory.CreateTextbox
return Factory
