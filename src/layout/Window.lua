local Component, Registry, Factory = require("Component"), require("Registry"), require("Factory")
local Window = {}; Window.__index = Window
function Window.new(library, config)
    local self = setmetatable(Component.new("Window", config or {}), Window); self.Library = library; self.Tabs = Registry.new(); self.Minimized = false; self.Hidden = false; return self
end
function Window:CreateTab(config) if type(config) == "string" then config = { Name = config } end; local tab = setmetatable(Component.new("Tab", config, self), { __index = require("Tab") }); tab.Window = self; self.Tabs:Add(tab); if not self.ActiveTab then self.ActiveTab = tab end; return tab end
function Window:ToggleMinimize() self.Minimized = not self.Minimized; self.Changed:Fire("Minimized", self.Minimized); return self end
function Window:Show() self.Hidden = false; return self end
function Window:Hide() self.Hidden = true; return self end
function Window:ToggleHide() self.Hidden = not self.Hidden; return self end
function Window:Navigate(tab) self.ActiveTab = tab; return self end
function Window:Unload() return self:Destroy() end
return Window
