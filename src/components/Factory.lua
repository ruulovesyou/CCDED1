local Component, Registry = require("Component"), require("Registry")
local Factory = {}

local function windowOf(parent)
    local current = parent
    while current do
        if current.Kind == "Window" then return current end
        current = current.Parent
    end
end

local function attach(container)
    for name, constructor in pairs(Factory) do
        if type(constructor) == "function" then
            container[name] = function(self, config) return constructor(self, config) end
        end
    end
    return container
end

local function guiClass(kind)
    if kind == "Button" or kind == "Toggle" or kind == "Dropdown" or kind == "Keybind" or kind == "ColorPicker" then return "TextButton" end
    if kind == "Textbox" then return "TextBox" end
    if kind == "Section" or kind == "Group" then return "Frame" end
    return "TextLabel"
end

local function addGui(item, parent)
    local window = windowOf(parent)
    if not window or not window.Content then return end
    local runtime = window.Library.Runtime
    local gui = runtime:Create(guiClass(item.Kind)); gui.Name = item.Name; gui.Size = UDim2.new(1, -6, 0, 28); gui.BackgroundColor3 = Color3.fromRGB(36, 36, 36)
    if not gui or type(gui.IsA) ~= "function" then return end
    local target = parent.Gui or window.Content
    gui.Parent = target
    if item.Kind == "Section" or item.Kind == "Group" then
        gui.AutomaticSize = Enum.AutomaticSize.Y
        local layout = runtime:Create("UIListLayout"); layout.Padding = UDim.new(0, 6); layout.SortOrder = Enum.SortOrder.LayoutOrder; layout.Parent = gui
    elseif gui:IsA("TextLabel") or gui:IsA("TextButton") or gui:IsA("TextBox") then
        gui.TextColor3 = Color3.fromRGB(238, 238, 238); gui.Text = tostring(item.Config.Text or item:Get() or item.Name)
    end
    item.Gui = gui
    if gui:IsA("GuiButton") then
        item.Lifecycle:Add(gui.Activated:Connect(function()
            if item.Disabled or item.Locked then return end
            if item.Kind == "Toggle" then item:Set(not item:Get()) else item.Changed:Fire(item:Get(), nil, item) end
        end))
    elseif gui:IsA("TextBox") then
        item.Lifecycle:Add(gui.FocusLost:Connect(function() if not item.Disabled and not item.Locked then item:Set(gui.Text) end end))
    end
    item.Lifecycle:Add(function() if gui and gui.Parent then gui:Destroy() end end)
end

local function method(kind)
    return function(parent, config)
        if type(config) == "string" then config = { Name = config } end
        config = config or {}
        local item = Component.new(kind, config, parent)
        parent.Children = parent.Children or Registry.new(); parent.Children:Add(item)
        if kind == "Section" or kind == "Group" then attach(item) end
        addGui(item, parent)
        if config.Default ~= nil and config.value == nil and config.Value == nil then item:Set(config.Default, true) end
        local callback = config.Callback or config.callback
        if callback then item:OnChanged(function(value) if not item.Disabled then pcall(callback, value, item) end end) end
        return item
    end
end

for _, kind in ipairs({ "Button", "Toggle", "Slider", "Dropdown", "Textbox", "Keybind", "ColorPicker", "Label", "Paragraph", "Divider", "Stat", "Progress", "Console", "Notification", "Toast", "Popup", "Tooltip", "Section", "Group" }) do
    Factory["Create" .. kind] = method(kind)
end
Factory.CreateInput = Factory.CreateTextbox
Factory.Attach = attach
return Factory
