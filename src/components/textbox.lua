local Component = require("Component"); local M = {}
function M.new(parent, config) config = config or {}; local item = Component.new("Textbox", config, parent); item.ControlType = "Textbox"; item.Placeholder = config.placeholder or config.Placeholder or ""; item.Submit = function(self, value) return self:Set(value) end; return item end
return M
