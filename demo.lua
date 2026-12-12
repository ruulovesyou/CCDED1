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
local Theme = {}
Theme.__index = Theme
Theme.Default = {
    Name = "Obsidian", Font = "Gotham", AnimationDuration = 0.24, Radius = 6,
    Window = { Width = 540, Height = 320, Opacity = 0.94, Padding = 6, Radius = 12 },
    Colors = { Background = "#0D0D0F", Surface = "#151518", Raised = "#262626", Text = "#F2F2F2", Muted = "#9999A3", Accent = "#D9D9DE", Border = "#303038" },
}
function Theme.new() return setmetatable({ Current = Theme.Default, Changed = __ccd_require("Signal").new() }, Theme) end
function Theme:Set(theme) self.Current = theme; self.Changed:Fire(theme) end
function Theme:Destroy() self.Changed:Destroy() end
return Theme

end
__ccd_factories["Window"] = function(__ccd_require)
local Component, Registry, Factory = __ccd_require("Component"), __ccd_require("Registry"), __ccd_require("Factory")
local Window = {}; Window.__index = Window
function Window.new(library, config)
    local self = setmetatable(Component.new("Window", config or {}), Window); self.Library = library; self.Tabs = Registry.new(); self.Minimized = false; self.Hidden = false
    self.Gui = library.Runtime:Mount(config)
    if self.Gui then
        local frame = library.Runtime:Create("Frame"); frame.Name = "Window"; frame.Size = UDim2.fromOffset(540, 360); frame.Position = UDim2.fromScale(.5, .5); frame.AnchorPoint = Vector2.new(.5, .5); frame.BackgroundColor3 = Color3.fromRGB(21,21,21); frame.Parent = self.Gui; self.Frame = frame
        local title = library.Runtime:Create("TextLabel"); title.Name = "Title"; title.Text = self.Name; title.Size = UDim2.new(1, -24, 0, 30); title.Position = UDim2.fromOffset(12, 6); title.BackgroundTransparency = 1; title.TextColor3 = Color3.fromRGB(238,238,238); title.TextXAlignment = Enum.TextXAlignment.Left; title.Parent = frame
        local content = library.Runtime:Create("ScrollingFrame"); content.Name = "Content"; content.Position = UDim2.fromOffset(12, 42); content.Size = UDim2.new(1, -24, 1, -54); content.BackgroundTransparency = 1; content.AutomaticCanvasSize = Enum.AutomaticSize.Y; content.CanvasSize = UDim2.new(); content.Parent = frame; self.Content = content
        local layout = library.Runtime:Create("UIListLayout"); layout.Padding = UDim.new(0, 6); layout.SortOrder = Enum.SortOrder.LayoutOrder; layout.Parent = content
    end
    return self
end
function Window:CreateTab(config) if type(config) == "string" then config = { Name = config } end; local tab = setmetatable(Component.new("Tab", config, self), { __index = __ccd_require("Tab") }); tab.Window = self; self.Tabs:Add(tab); if not self.ActiveTab then self.ActiveTab = tab end; return tab end
function Window:ToggleMinimize() self.Minimized = not self.Minimized; self.Changed:Fire("Minimized", self.Minimized); return self end
function Window:Show() self.Hidden = false; return self end
function Window:Hide() self.Hidden = true; return self end
function Window:ToggleHide() self.Hidden = not self.Hidden; return self end
function Window:Navigate(tab) self.ActiveTab = tab; return self end
function Window:Unload() if self.Gui then self.Gui:Destroy(); self.Gui = nil end; return self:Destroy() end
return Window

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
