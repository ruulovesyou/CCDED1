local Component = require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Label", config, parent); item.ControlType = "Label"; return item end; return M
