-- CCD_UI v1.0.0-alpha | executor standalone | static module factories | runtime revision 2
local __ccd_modules = {}
local __ccd_factories = {}
__ccd_factories["Component"] = function(__ccd_require)
local State, Signal, Lifecycle = __ccd_require("State"), __ccd_require("Signal"), __ccd_require("Lifecycle")
local Component = {}; Component.__index = Component
function Component.new(kind, config, parent)
    config = config or {}
    local self = setmetatable({ Kind = kind, Name = config.Name or config.name or kind, Config = config, Changed = Signal.new(), Lifecycle = Lifecycle.new(), State = State.new(), Disabled = false, Locked = false, Destroyed = false, Parent = parent }, Component)
    self.value = config.Value ~= nil and config.Value or config.value
    if self.value ~= nil then self.State:Set("Value", self.value) end
    self.State.Changed:Connect(function(key, value, old) if key == "Value" then self.value = value end; self.Changed:Fire(value, old, self) end)
    return self
end
function Component:Get() return self.State:Get("Value") end
function Component:Set(value, silent) if not self.Destroyed and not self.Locked then self.State:Set("Value", value, silent) end; return self end
function Component:OnChanged(callback) return self.Changed:Connect(callback) end
function Component:Lock(reason) self.Locked = true; self.LockReason = reason; return self end
function Component:Unlock() self.Locked = false; self.LockReason = nil; return self end
function Component:IsLocked() return self.Locked end
function Component:SetDisabled(value) self.Disabled = value == true; return self end
Component.Remove = function(self) return self:Destroy() end
Component.MoveTo = function(self, index) self.Index = index; return self end
Component.MoveToTop = function(self) return self:MoveTo(1) end
Component.MoveToBottom = function(self) return self:MoveTo(math.huge) end
Component.MoveUp = function(self) return self:MoveTo((self.Index or 1) - 1) end
Component.MoveDown = function(self) return self:MoveTo((self.Index or 0) + 1) end
function Component:Destroy() if self.Destroyed then return end; self.Destroyed = true; self.Lifecycle:Destroy(); self.Changed:Destroy(); self.State:Destroy() end
return Component

end
__ccd_factories["Factory"] = function(__ccd_require)
local Component, Registry = __ccd_require("Component"), __ccd_require("Registry")
local Factory = {}
local Constructors = {
    Button = __ccd_require("button"), Toggle = __ccd_require("toggle"), Slider = __ccd_require("slider"), Dropdown = __ccd_require("dropdown"), Textbox = __ccd_require("textbox"), Keybind = __ccd_require("keybind"), ColorPicker = __ccd_require("colorPicker"), Label = __ccd_require("label"), Paragraph = __ccd_require("paragraph"), Divider = __ccd_require("divider"), Stat = __ccd_require("stat"), Progress = __ccd_require("progress"), Console = __ccd_require("console"), Notification = __ccd_require("notification"), Toast = __ccd_require("toast"), Popup = __ccd_require("popup"), Tooltip = __ccd_require("tooltip"), Section = __ccd_require("section"), Group = __ccd_require("group")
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

end
__ccd_factories["Lifecycle"] = function(__ccd_require)
local Lifecycle = {}
Lifecycle.__index = Lifecycle
function Lifecycle.new() return setmetatable({ _items = {}, _destroyed = false }, Lifecycle) end
function Lifecycle:Add(item) if self._destroyed then return item end; table.insert(self._items, item); return item end
function Lifecycle:Destroy()
    if self._destroyed then return end; self._destroyed = true
    for i = #self._items, 1, -1 do local item = self._items[i]; if type(item) == "function" then pcall(item) elseif item.Destroy then pcall(function() item:Destroy() end) elseif item.Disconnect then pcall(function() item:Disconnect() end) end end
    table.clear(self._items)
end
return Lifecycle

end
__ccd_factories["Registry"] = function(__ccd_require)
local Registry = {}; Registry.__index = Registry
function Registry.new() return setmetatable({ Items = {} }, Registry) end
function Registry:Add(item) table.insert(self.Items, item); return item end
function Registry:Find(name) for _, item in ipairs(self.Items) do if item.Name == name then return item end end end
function Registry:Destroy() for _, item in ipairs(self.Items) do item:Destroy() end; table.clear(self.Items) end
return Registry

end
__ccd_factories["Runtime"] = function(__ccd_require)
local Runtime = {}
Runtime.__index = Runtime
function Runtime.new()
    local self = setmetatable({}, Runtime)
    local ok = pcall(function() self.Gui = Instance end)
    if not ok or not self.Gui or type(self.Gui.new) ~= "function" then self.Gui = nil end
    local inputOk = pcall(function() return game:GetService("UserInputService") end)
    self.UserInput = inputOk
    return self
end
function Runtime:HasGui() return self.Gui ~= nil end
function Runtime:Create(className) if not self.Gui then return { ClassName = className, Destroy = function() end } end; return self.Gui.new(className) end
function Runtime:Tween(instance, duration, properties)
    if not instance or type(instance.IsA) ~= "function" then return end
    local ok, tweenService = pcall(function() return game:GetService("TweenService") end)
    if not ok then return end
    local tween = tweenService:Create(instance, TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), properties); tween:Play(); return tween
end
function Runtime:Corner(instance, radius)
    if not instance or type(instance.IsA) ~= "function" or not instance:IsA("GuiObject") then return end
    local corner = self:Create("UICorner"); corner.CornerRadius = UDim.new(0, radius or 6); corner.Parent = instance; return corner
end
function Runtime:Stroke(instance, color, transparency)
    if not instance or type(instance.IsA) ~= "function" or not instance:IsA("GuiObject") then return end
    local stroke = self:Create("UIStroke"); stroke.Color = color; stroke.Transparency = transparency or 0; stroke.Thickness = 1; stroke.Parent = instance; return stroke
end
function Runtime:GetContainer(requested)
    if requested then return requested end
    local ok, players = pcall(function() return game:GetService("Players") end)
    if ok and players.LocalPlayer then return players.LocalPlayer:FindFirstChildOfClass("PlayerGui") end
    return nil
end
function Runtime:Mount(config)
    local parent = self:GetContainer(config and (config.Parent or config.parent))
    if not parent then return nil end
    local gui = self:Create("ScreenGui"); gui.Name = "CCD_UI"; gui.ResetOnSpawn = false; gui.Parent = parent
    return gui
end
function Runtime:Protect(callback, ...) return pcall(callback, ...) end
return Runtime

end
__ccd_factories["Signal"] = function(__ccd_require)
local Signal = {}
Signal.__index = Signal

function Signal.new()
    return setmetatable({ _listeners = {}, _next = 0, _destroyed = false }, Signal)
end

function Signal:Connect(callback)
    assert(type(callback) == "function", "Signal callback must be a function")
    if self._destroyed then return { Disconnect = function() end } end
    self._next += 1
    local id = self._next
    self._listeners[id] = callback
    local connection = { Connected = true }
    function connection:Disconnect()
        if self.Connected then self.Connected = false; self._signal._listeners[id] = nil end
    end
    connection._signal = self
    return connection
end

function Signal:Fire(...)
    if self._destroyed then return end
    for _, callback in pairs(self._listeners) do pcall(callback, ...) end
end

function Signal:Destroy()
    self._destroyed = true
    table.clear(self._listeners)
end

return Signal

end
__ccd_factories["State"] = function(__ccd_require)
local Signal = __ccd_require("Signal")
local State = {}
State.__index = State

function State.new(initial)
    return setmetatable({ _values = initial or {}, Changed = Signal.new() }, State)
end
function State:Get(key) return self._values[key] end
function State:Set(key, value, silent)
    if self._values[key] == value then return value end
    local old = self._values[key]; self._values[key] = value; if not silent then self.Changed:Fire(key, value, old) end; return value
end
function State:Destroy() self.Changed:Destroy(); table.clear(self._values) end
return State

end
__ccd_factories["Storage"] = function(__ccd_require)
local Storage = {}; Storage.__index = Storage
function Storage.new() return setmetatable({ Data = {} }, Storage) end
function Storage:Save(name, data) self.Data[name] = data; return true end
function Storage:Load(name) return self.Data[name] end
function Storage:Delete(name) self.Data[name] = nil end
return Storage

end
__ccd_factories["Tab"] = function(__ccd_require)
local Component, Registry, Factory = __ccd_require("Component"), __ccd_require("Registry"), __ccd_require("Factory")
local Tab = {}; Tab.__index = Tab
Factory.Attach(Tab)
function Tab:CreateSubTab(config) if type(config) == "string" then config = { Name = config } end; local item = Component.new("SubTab", config, self); item.Parent = self; self.SubTabs = self.SubTabs or Registry.new(); self.SubTabs:Add(item); return item end
function Tab:CreateSection(config) return Factory.CreateSection(self, config) end
function Tab:Destroy() if self.SubTabs then self.SubTabs:Destroy() end; if self.Sections then self.Sections:Destroy() end; Component.Destroy(self) end
return Tab

end
__ccd_factories["Theme"] = function(__ccd_require)
local Signal = __ccd_require("Signal")
local Theme = {}; Theme.__index = Theme
Theme.Dark = { Name = "dark", Font = "Gotham", Animation = 0.2, Window = { Width = 540, Height = 360, Radius = 10, Padding = 10 }, Colors = { Background = "#151515", Surface = "#202020", Component = "#262626", Hover = "#303030", Border = "#353535", Text = "#EEEEEE", Muted = "#999999", Accent = "#D4D4D4" } }
Theme.Light = { Name = "light", Font = "Gotham", Animation = 0.2, Window = { Width = 540, Height = 360, Radius = 10, Padding = 10 }, Colors = { Background = "#F5F5F5", Surface = "#FFFFFF", Component = "#EAEAEA", Hover = "#DDDDDD", Border = "#CCCCCC", Text = "#171717", Muted = "#666666", Accent = "#333333" } }
function Theme.new() return setmetatable({ Current = Theme.Dark, Changed = Signal.new() }, Theme) end
function Theme:Set(theme) if type(theme) == "string" then theme = theme:lower() == "light" and Theme.Light or Theme.Dark end; if type(theme) ~= "table" then return self end; self.Current = theme; self.Changed:Fire(theme); return self end
function Theme:Get() return self.Current end
function Theme:Color(name)
    local hex = self.Current.Colors[name] or name or "#FFFFFF"; hex = hex:gsub("#", ""); local r = tonumber(hex:sub(1,2), 16) or 255; local g = tonumber(hex:sub(3,4), 16) or 255; local b = tonumber(hex:sub(5,6), 16) or 255; return Color3.fromRGB(r, g, b)
end
function Theme:Destroy() self.Changed:Destroy() end
return Theme

end
__ccd_factories["Window"] = function(__ccd_require)
local Component, Registry, Factory = __ccd_require("Component"), __ccd_require("Registry"), __ccd_require("Factory")
local Window = {}; Window.__index = Window

local function text(runtime, parent, name, value, size, position)
    local label = runtime:Create("TextLabel"); label.Name = name; label.Text = value; label.Size = size; label.Position = position; label.BackgroundTransparency = 1; label.TextXAlignment = Enum.TextXAlignment.Left; label.Font = Enum.Font.Gotham; label.TextSize = 13; label.Parent = parent; return label
end

function Window.new(library, config)
    local self = setmetatable(Component.new("Window", config or {}), Window); self.Library = library; self.Tabs = Registry.new(); self.Minimized = false; self.Hidden = false
    self.Gui = library.Runtime:Mount(config)
    if not self.Gui then return self end
    local theme = library.Theme
    local frame = library.Runtime:Create("Frame"); frame.Name = "Window"; frame.Size = UDim2.fromOffset(theme.Current.Window.Width, theme.Current.Window.Height); frame.Position = UDim2.fromScale(.5, .5); frame.AnchorPoint = Vector2.new(.5, .5); frame.BackgroundColor3 = theme:Color("Background"); frame.Parent = self.Gui; self.Frame = frame; library.Runtime:Corner(frame, theme.Current.Window.Radius); library.Runtime:Stroke(frame, theme:Color("Border"), .15)
    local titlebar = library.Runtime:Create("Frame"); titlebar.Name = "Titlebar"; titlebar.Size = UDim2.new(1, 0, 0, 42); titlebar.BackgroundColor3 = theme:Color("Surface"); titlebar.Parent = frame; library.Runtime:Corner(titlebar, theme.Current.Window.Radius)
    text(library.Runtime, titlebar, "Title", self.Name, UDim2.new(1, -120, 0, 20), UDim2.fromOffset(14, 7)).TextColor3 = theme:Color("Text")
    local subtitle = config.subtitle or config.Subtitle; if subtitle then local s = text(library.Runtime, titlebar, "Subtitle", subtitle, UDim2.new(1, -120, 0, 14), UDim2.fromOffset(14, 24)); s.TextColor3 = theme:Color("Muted"); s.TextSize = 10 end
    local hide = library.Runtime:Create("TextButton"); hide.Name = "Hide"; hide.Text = "—"; hide.Size = UDim2.fromOffset(28, 26); hide.Position = UDim2.new(1, -68, 0, 8); hide.BackgroundTransparency = 1; hide.TextColor3 = theme:Color("Muted"); hide.Parent = titlebar
    local close = library.Runtime:Create("TextButton"); close.Name = "Close"; close.Text = "×"; close.Size = UDim2.fromOffset(28, 26); close.Position = UDim2.new(1, -36, 0, 8); close.BackgroundTransparency = 1; close.TextColor3 = theme:Color("Muted"); close.Parent = titlebar
    self.Library.Runtime:Stroke(hide, theme:Color("Border"), 1); self.Library.Runtime:Stroke(close, theme:Color("Border"), 1)
    self.Library.Runtime:Corner(hide, 6); self.Library.Runtime:Corner(close, 6)
    self.Lifecycle:Add(hide.Activated:Connect(function() self:Hide() end)); self.Lifecycle:Add(close.Activated:Connect(function() self:Unload() end))
    local body = library.Runtime:Create("Frame"); body.Name = "Body"; body.Position = UDim2.fromOffset(0, 42); body.Size = UDim2.new(1, 0, 1, -42); body.BackgroundTransparency = 1; body.Parent = frame; self.Body = body
    local sidebar = library.Runtime:Create("Frame"); sidebar.Name = "Sidebar"; sidebar.Size = UDim2.fromOffset(132, 1); sidebar.Size = UDim2.new(0, 132, 1, 0); sidebar.BackgroundColor3 = theme:Color("Surface"); sidebar.Parent = body; self.Sidebar = sidebar
    local sidebarLayout = library.Runtime:Create("UIListLayout"); sidebarLayout.Padding = UDim.new(0, 5); sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder; sidebarLayout.Parent = sidebar
    local pad = library.Runtime:Create("UIPadding"); pad.PaddingTop = UDim.new(0, 10); pad.PaddingLeft = UDim.new(0, 8); pad.PaddingRight = UDim.new(0, 8); pad.Parent = sidebar
    local content = library.Runtime:Create("Frame"); content.Name = "Content"; content.Position = UDim2.fromOffset(132, 0); content.Size = UDim2.new(1, -132, 1, 0); content.BackgroundColor3 = theme:Color("Background"); content.Parent = body; self.Content = content
    self.Lifecycle:Add(self.Library.Theme.Changed:Connect(function() self:ApplyTheme() end))
    local restore = library.Runtime:Create("TextButton"); restore.Name = "Restore"; restore.Text = self.Name; restore.Size = UDim2.fromOffset(120, 28); restore.Position = UDim2.new(1, -130, 1, -38); restore.BackgroundColor3 = theme:Color("Surface"); restore.TextColor3 = theme:Color("Text"); restore.Visible = false; restore.Parent = self.Gui; library.Runtime:Corner(restore, 6); self.Lifecycle:Add(restore.Activated:Connect(function() self:Show() end)); self.Restore = restore
    self._hideButton = hide; self._closeButton = close
    return self
end

function Window:CreateTab(config)
    if type(config) == "string" then config = { Name = config } end; config = config or {}
    local tab = setmetatable(Component.new("Tab", config, self), { __index = __ccd_require("Tab") }); tab.Window = self; self.Tabs:Add(tab)
    if self.Content then
        local button = self.Library.Runtime:Create("TextButton"); button.Name = tab.Name .. "Nav"; button.Text = tab.Name; button.Size = UDim2.new(1, 0, 0, 30); button.BackgroundColor3 = self.Library.Theme:Color("Surface"); button.TextColor3 = self.Library.Theme:Color("Muted"); button.Font = Enum.Font.Gotham; button.TextSize = 12; button.Parent = self.Sidebar; self.Library.Runtime:Corner(button, 6)
        local panel = self.Library.Runtime:Create("ScrollingFrame"); panel.Name = tab.Name; panel.Size = UDim2.new(1, -20, 1, -20); panel.Position = UDim2.fromOffset(10, 10); panel.BackgroundTransparency = 1; panel.ScrollBarThickness = 3; panel.AutomaticCanvasSize = Enum.AutomaticSize.Y; panel.CanvasSize = UDim2.new(); panel.Visible = false; panel.Parent = self.Content
        local padding = self.Library.Runtime:Create("UIPadding"); padding.PaddingTop = UDim.new(0, 2); padding.PaddingBottom = UDim.new(0, 2); padding.PaddingLeft = UDim.new(0, 2); padding.PaddingRight = UDim.new(0, 2); padding.Parent = panel
        local layout = self.Library.Runtime:Create("UIListLayout"); layout.Padding = UDim.new(0, 5); layout.SortOrder = Enum.SortOrder.LayoutOrder; layout.Parent = panel
        tab.Gui = panel; tab.Nav = button; self.Lifecycle:Add(button.Activated:Connect(function() self:Navigate(tab) end))
        if not self.ActiveTab then self:Navigate(tab) end
    elseif not self.ActiveTab then self.ActiveTab = tab end
    return tab
end
function Window:Navigate(tab)
    self.ActiveTab = tab
    for _, item in ipairs(self.Tabs.Items or {}) do if item.Gui then item.Gui.Visible = item == tab end; if item.Nav then item.Nav.TextColor3 = self.Library.Theme:Color(item == tab and "Text" or "Muted"); item.Nav.BackgroundColor3 = self.Library.Theme:Color(item == tab and "Component" or "Surface") end end
    return self
end
function Window:ApplyTheme()
    if not self.Frame then return end; local theme = self.Library.Theme; self.Frame.BackgroundColor3 = theme:Color("Background"); self.Content.BackgroundColor3 = theme:Color("Background"); self.Sidebar.BackgroundColor3 = theme:Color("Surface")
end
function Window:ToggleMinimize() self.Minimized = not self.Minimized; if self.Body then self.Body.Visible = not self.Minimized end; self.Changed:Fire("Minimized", self.Minimized); return self end
function Window:Show() self.Hidden = false; if self.Frame then self.Frame.Visible = true end; if self.Restore then self.Restore.Visible = false end; return self end
function Window:Hide() self.Hidden = true; if self.Frame then self.Frame.Visible = false end; if self.Restore then self.Restore.Visible = true end; return self end
function Window:ToggleHide() if self.Hidden then return self:Show() else return self:Hide() end end
function Window:Unload() if self.Gui then self.Gui:Destroy(); self.Gui = nil end; if self.Tabs then self.Tabs:Destroy() end; Component.Destroy(self); return self end
return Window

end
__ccd_factories["button"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}
function M.new(parent, config) local item = Component.new("Button", config, parent); item.ControlType = "Button"; item.Activate = function(self) self.Changed:Fire(self:Get(), nil, self) end; return item end
return M

end
__ccd_factories["colorPicker"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}
function M.new(parent, config) config = config or {}; local item = Component.new("ColorPicker", config, parent); item.ControlType = "ColorPicker"; item.Color = item:Get() or config.color or config.Color; item.SetColor = function(self, color) self.Color = color; return self:Set(color) end; return item end
return M

end
__ccd_factories["console"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Console", config, parent); item.ControlType = "Console"; item.Lines = {}; item.Append = function(self, line) table.insert(self.Lines, line); return self end; return item end; return M

end
__ccd_factories["divider"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Divider", config, parent); item.ControlType = "Divider"; return item end; return M

end
__ccd_factories["dropdown"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}
function M.new(parent, config) config = config or {}; local item = Component.new("Dropdown", config, parent); item.ControlType = "Dropdown"; item.Options = config.options or config.Options or {}; item:Set(item:Get() or item.Options[1], true); item.Select = function(self, value) for _, option in ipairs(self.Options) do if option == value then return self:Set(value) end end; return self end; item.ReplaceOptions = function(self, options) self.Options = options or {}; if self:Get() then self:Set(self.Options[1]) end; return self end; return item end
return M

end
__ccd_factories["group"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Group", config, parent); item.ControlType = "Group"; return item end; return M

end
__ccd_factories["init"] = function(__ccd_require)
local Signal, State, Theme, Runtime, Lifecycle, Registry = __ccd_require("Signal"), __ccd_require("State"), __ccd_require("Theme"), __ccd_require("Runtime"), __ccd_require("Lifecycle"), __ccd_require("Registry")
local Window = __ccd_require("Window")
local Library = { Version = "1.0.0-alpha", Runtime = Runtime.new(), Theme = Theme.new(), Windows = Registry.new(), Signals = Signal, State = State }
function Library:CreateWindow(config) if type(config) == "string" then config = { Name = config } end; local window = Window.new(self, config or {}); self.Windows:Add(window); return window end
function Library:SetTheme(theme) self.Theme:Set(theme); return self end
function Library:Destroy() self.Windows:Destroy(); self.Theme:Destroy() end
return Library

end
__ccd_factories["keybind"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}
function M.new(parent, config) config = config or {}; local item = Component.new("Keybind", config, parent); item.ControlType = "Keybind"; item.Key = item:Get() or config.key or config.Key; item.Capture = function(self, key) self.Key = key; return self:Set(key) end; item.Activate = function(self) self.Changed:Fire(self:Get(), "Activated", self) end; return item end
return M

end
__ccd_factories["label"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Label", config, parent); item.ControlType = "Label"; return item end; return M

end
__ccd_factories["notification"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Notification", config, parent); item.ControlType = "Notification"; item.Dismiss = function(self) self:Remove() end; return item end; return M

end
__ccd_factories["paragraph"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Paragraph", config, parent); item.ControlType = "Paragraph"; item.Wrap = true; return item end; return M

end
__ccd_factories["popup"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Popup", config, parent); item.ControlType = "Popup"; item.Open = function(self) self.Visible = true; return self end; item.Close = function(self) self.Visible = false; return self end; return item end; return M

end
__ccd_factories["progress"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}; function M.new(parent, config) config = config or {}; local item = Component.new("Progress", config, parent); item.ControlType = "Progress"; item.Min = config.min or 0; item.Max = config.max or 100; return item end; return M

end
__ccd_factories["section"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Section", config, parent); item.ControlType = "Section"; return item end; return M

end
__ccd_factories["sidebar"] = function(__ccd_require)
return __ccd_require('Component')

end
__ccd_factories["slider"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}
function M.new(parent, config) config = config or {}; local item = Component.new("Slider", config, parent); item.ControlType = "Slider"; item.Min = config.min or config.Min or 0; item.Max = config.max or config.Max or 100; item.Increment = config.increment or config.Increment or 1; item:Set(item:Get() or item.Min, true); item:SetValue = function(self, value) value = math.clamp(value, self.Min, self.Max); value = self.Min + math.floor((value - self.Min) / self.Increment + .5) * self.Increment; return self:Set(value) end; return item end
return M

end
__ccd_factories["stat"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Stat", config, parent); item.ControlType = "Stat"; return item end; return M

end
__ccd_factories["tab"] = function(__ccd_require)
return __ccd_require('Tab')

end
__ccd_factories["textbox"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}
function M.new(parent, config) config = config or {}; local item = Component.new("Textbox", config, parent); item.ControlType = "Textbox"; item.Placeholder = config.placeholder or config.Placeholder or ""; item.Submit = function(self, value) return self:Set(value) end; return item end
return M

end
__ccd_factories["titlebar"] = function(__ccd_require)
return __ccd_require('Component')

end
__ccd_factories["toast"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Toast", config, parent); item.ControlType = "Toast"; item.Duration = (config or {}).duration or 3; return item end; return M

end
__ccd_factories["toggle"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}
function M.new(parent, config) local item = Component.new("Toggle", config, parent); item.ControlType = "Toggle"; item:Set(item:Get() == true, true); item.Toggle = function(self) return self:Set(not self:Get()) end; return item end
return M

end
__ccd_factories["tooltip"] = function(__ccd_require)
local Component = __ccd_require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Tooltip", config, parent); item.ControlType = "Tooltip"; return item end; return M

end
__ccd_factories["window"] = function(__ccd_require)
return __ccd_require('Window')

end
local function __ccd_require(name) if __ccd_modules[name] ~= nil then return __ccd_modules[name] end local factory = __ccd_factories[name] if not factory then error('missing bundled module: '..name) end local value = factory(__ccd_require) __ccd_modules[name] = value return value end
-- CCD_UI standalone showcase.
local Library = __ccd_require("init")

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
