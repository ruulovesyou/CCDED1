local Component = require("Component"); local M = {}
function M.new(parent, config) config = config or {}; local item = Component.new("Keybind", config, parent); item.ControlType = "Keybind"; item.Key = item:Get() or config.key or config.Key; item.Capture = function(self, key) self.Key = key; return self:Set(key) end; item.Activate = function(self) self.Changed:Fire(self:Get(), "Activated", self) end; return item end
return M
