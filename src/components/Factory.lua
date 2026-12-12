local Component, Registry = require("Component"), require("Registry")
local Factory = {}
local Constructors = {
    Button = require("button"), Toggle = require("toggle"), Slider = require("slider"), Dropdown = require("dropdown"), Textbox = require("textbox"), Keybind = require("keybind"), ColorPicker = require("colorPicker"), Label = require("label"), Paragraph = require("paragraph"), Divider = require("divider"), Stat = require("stat"), Progress = require("progress"), Console = require("console"), Notification = require("notification"), Toast = require("toast"), Popup = require("popup"), Tooltip = require("tooltip"), Section = require("section"), Group = require("group")
}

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
    local runtime = window.Library.Runtime; local theme = window.Library.Theme
    local gui = runtime:Create(guiClass(item.Kind)); gui.Name = item.Name; gui.Size = UDim2.new(1, -6, 0, item.Kind == "Paragraph" and 48 or 30); gui.BackgroundColor3 = theme:Color("Component")
    if not gui or type(gui.IsA) ~= "function" then return end
    local target = parent.Gui or window.Content
    gui.Parent = target
    if item.Kind == "Section" or item.Kind == "Group" then
        gui.AutomaticSize = Enum.AutomaticSize.Y
        local layout = runtime:Create("UIListLayout"); layout.Padding = UDim.new(0, 6); layout.SortOrder = Enum.SortOrder.LayoutOrder; layout.Parent = gui
    elseif gui:IsA("TextLabel") or gui:IsA("TextButton") or gui:IsA("TextBox") then
        gui.TextColor3 = theme:Color("Text"); gui.Text = tostring(item.Config.Text or item:Get() or item.Name); gui.Font = Enum.Font.Gotham; gui.TextSize = 12; gui.TextXAlignment = Enum.TextXAlignment.Left
    end
    runtime:Corner(gui, theme.Current.Window.Radius == 10 and 6 or 6); runtime:Stroke(gui, theme:Color("Border"), .35)
    if gui:IsA("GuiButton") then
        item.Lifecycle:Add(gui.MouseEnter:Connect(function() runtime:Tween(gui, theme.Current.Animation, { BackgroundColor3 = theme:Color("Hover") }) end))
        item.Lifecycle:Add(gui.MouseLeave:Connect(function() runtime:Tween(gui, theme.Current.Animation, { BackgroundColor3 = theme:Color("Component") }) end))
    end
    item.Lifecycle:Add(theme.Changed:Connect(function()
        if gui and gui.Parent then gui.BackgroundColor3 = theme:Color("Component"); if gui:IsA("TextLabel") or gui:IsA("TextButton") or gui:IsA("TextBox") then gui.TextColor3 = theme:Color("Text") end end
    end))
    if item.Kind == "Toggle" and gui:IsA("TextButton") then
        local state = runtime:Create("Frame"); state.Name = "State"; state.Size = UDim2.fromOffset(10, 10); state.Position = UDim2.new(1, -18, .5, -5); state.BackgroundColor3 = theme:Color("Muted"); state.Parent = gui; runtime:Corner(state, 5); item.StateGui = state
    elseif item.Kind == "Slider" and gui:IsA("TextLabel") then
        local track = runtime:Create("Frame"); track.Name = "Track"; track.Size = UDim2.new(.35, 0, 0, 3); track.Position = UDim2.new(.62, 0, .5, -1); track.BackgroundColor3 = theme:Color("Border"); track.Parent = gui; runtime:Corner(track, 2)
    end
    item.Gui = gui
    if gui:IsA("GuiButton") then
        item.Lifecycle:Add(gui.Activated:Connect(function()
            if item.Disabled or item.Locked then return end
            if item.Kind == "Toggle" then item:Set(not item:Get()); if item.StateGui then runtime:Tween(item.StateGui, theme.Current.Animation, { BackgroundColor3 = theme:Color(item:Get() and "Accent" or "Muted") }) end else item.Changed:Fire(item:Get(), nil, item) end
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
        local implementation = Constructors[kind]
        local item = implementation and implementation.new(parent, config) or Component.new(kind, config, parent)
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
