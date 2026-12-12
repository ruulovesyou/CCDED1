local Signal, State, Theme, Runtime, Lifecycle, Registry = require("Signal"), require("State"), require("Theme"), require("Runtime"), require("Lifecycle"), require("Registry")
local Window = require("Window")
local Library = { Version = "1.0.0-alpha", Runtime = Runtime.new(), Theme = Theme.new(), Windows = Registry.new(), Signals = Signal, State = State }
function Library:CreateWindow(config) if type(config) == "string" then config = { Name = config } end; local window = Window.new(self, config or {}); self.Windows:Add(window); return window end
function Library:SetTheme(theme) self.Theme:Set(theme); return self end
function Library:Destroy() self.Windows:Destroy(); self.Theme:Destroy() end
return Library
