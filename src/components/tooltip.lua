local Component = require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Tooltip", config, parent); item.ControlType = "Tooltip"; return item end; return M
