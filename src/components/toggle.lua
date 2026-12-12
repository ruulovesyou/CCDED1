local Component = require("Component"); local M = {}
function M.new(parent, config) local item = Component.new("Toggle", config, parent); item.ControlType = "Toggle"; item:Set(item:Get() == true, true); item.Toggle = function(self) return self:Set(not self:Get()) end; return item end
return M
