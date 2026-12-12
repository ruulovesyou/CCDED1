local Component = require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Stat", config, parent); item.ControlType = "Stat"; return item end; return M
