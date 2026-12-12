local Component, Registry, Factory = require("Component"), require("Registry"), require("Factory")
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
    local tab = setmetatable(Component.new("Tab", config, self), { __index = require("Tab") }); tab.Window = self; self.Tabs:Add(tab)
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
    for _, item in ipairs(self.Tabs._items or {}) do if item.Gui then item.Gui.Visible = item == tab end; if item.Nav then item.Nav.TextColor3 = self.Library.Theme:Color(item == tab and "Text" or "Muted"); item.Nav.BackgroundColor3 = self.Library.Theme:Color(item == tab and "Component" or "Surface") end end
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
