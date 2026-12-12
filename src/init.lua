local Signal, State, Theme, Runtime, Lifecycle, Registry = require("Signal"), require("State"), require("Theme"), require("Runtime"), require("Lifecycle"), require("Registry")
local Window = require("Window")
local Library = { Version = "0.1.0-alpha", Runtime = Runtime.new(), Theme = Theme.new(), Windows = Registry.new(), Signals = Signal, State = State }
function Library:CreateWindow(title, config) local window = Window.new(self, title or "bebebe", config); self.Windows:Add(window); return window end
function Library:SetTheme(theme) self.Theme:Set(theme); return self end
function Library:Destroy() self.Windows:Destroy(); self.Theme:Destroy() end
return Library
