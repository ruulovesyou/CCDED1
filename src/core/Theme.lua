local Signal = require("Signal")
local Theme = {}; Theme.__index = Theme
Theme.Dark = { Name = "dark", Font = "Gotham", Animation = 0.2, Window = { Width = 540, Height = 360, Radius = 10, Padding = 10 }, Colors = { Background = "#151515", Surface = "#202020", Component = "#262626", Hover = "#303030", Border = "#353535", Text = "#EEEEEE", Muted = "#999999", Accent = "#D4D4D4" } }
Theme.Light = { Name = "light", Font = "Gotham", Animation = 0.2, Window = { Width = 540, Height = 360, Radius = 10, Padding = 10 }, Colors = { Background = "#F5F5F5", Surface = "#FFFFFF", Component = "#EAEAEA", Hover = "#DDDDDD", Border = "#CCCCCC", Text = "#171717", Muted = "#666666", Accent = "#333333" } }
function Theme.new() return setmetatable({ Current = Theme.Dark, Changed = Signal.new() }, Theme) end
function Theme:Set(theme) if type(theme) == "string" then theme = theme:lower() == "light" and Theme.Light or Theme.Dark end; if type(theme) ~= "table" then return self end; self.Current = theme; self.Changed:Fire(theme); return self end
function Theme:Get() return self.Current end
function Theme:Color(name)
    local hex = self.Current.Colors[name] or name or "#FFFFFF"; hex = hex:gsub("#", ""); local r = tonumber(hex:sub(1,2), 16) or 255; local g = tonumber(hex:sub(3,4), 16) or 255; local b = tonumber(hex:sub(5,6), 16) or 255; return Color3.fromRGB(r, g, b)
end
function Theme:Destroy() self.Changed:Destroy() end
return Theme
