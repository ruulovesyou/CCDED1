local Component = require("Component"); local M = {}; function M.new(parent, config) local item = Component.new("Section", config, parent); item.ControlType = "Section"; return item end; return M
