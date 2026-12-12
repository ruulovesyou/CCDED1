local M = {}; function M.config(value) if type(value) == 'string' then return { Name = value } end; return value or {} end; return M
