local Component = require("Component"); local M = {}
function M.new(parent, config) config = config or {}; local item = Component.new("ColorPicker", config, parent); item.ControlType = "ColorPicker"; item.Color = item:Get() or config.color or config.Color; item.SetColor = function(self, color) self.Color = color; return self:Set(color) end; return item end
return M
