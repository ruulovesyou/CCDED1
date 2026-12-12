local Component = require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Divider", config, parent); item.ControlType = "Divider"; return item end; return M
