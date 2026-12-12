local Component = require("Component"); local M = {}
function M.new(parent, config) local item = Component.new("Button", config, parent); item.ControlType = "Button"; item.Activate = function(self) self.Changed:Fire(self:Get(), nil, self) end; return item end
return M
