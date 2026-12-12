local Component, Registry, Factory = require("Component"), require("Registry"), require("Factory")
local Window = {}; Window.__index = Window
function Window.new(library, title, config)
    local self = setmetatable(Component.new("Window", title, config), Window); self.Library = library; self.Tabs = Registry.new(); self.Minimized = false; return self
end
function Window:CreateTab(name, config) local tab = setmetatable(Component.new("Tab", name, config), { __index = require("Tab") }); tab.Window = self; self.Tabs:Add(tab); return tab end
function Window:ToggleMinimize() self.Minimized = not self.Minimized; self.Changed:Fire("Minimized", self.Minimized); return self end
return Window
