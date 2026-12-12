local Component, Registry, Factory = require("Component"), require("Registry"), require("Factory")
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
function Window:CreateTab(config) if type(config) == "string" then config = { Name = config } end; local tab = setmetatable(Component.new("Tab", config, self), { __index = require("Tab") }); tab.Window = self; self.Tabs:Add(tab); if not self.ActiveTab then self.ActiveTab = tab end; return tab end
function Window:ToggleMinimize() self.Minimized = not self.Minimized; self.Changed:Fire("Minimized", self.Minimized); return self end
function Window:Show() self.Hidden = false; return self end
function Window:Hide() self.Hidden = true; return self end
function Window:ToggleHide() self.Hidden = not self.Hidden; return self end
function Window:Navigate(tab) self.ActiveTab = tab; return self end
function Window:Unload() if self.Gui then self.Gui:Destroy(); self.Gui = nil end; return self:Destroy() end
return Window
