local Component = require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Group", config, parent); item.ControlType = "Group"; return item end; return M
