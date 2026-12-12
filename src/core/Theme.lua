local Theme = {}
Theme.__index = Theme
Theme.Default = {
    Name = "Obsidian", Font = "Gotham", AnimationDuration = 0.24, Radius = 6,
    Window = { Width = 540, Height = 320, Opacity = 0.94, Padding = 6, Radius = 12 },
    Colors = { Background = "#0D0D0F", Surface = "#151518", Raised = "#262626", Text = "#F2F2F2", Muted = "#9999A3", Accent = "#D9D9DE", Border = "#303038" },
}
function Theme.new() return setmetatable({ Current = Theme.Default, Changed = require("Signal").new() }, Theme) end
function Theme:Set(theme) self.Current = theme; self.Changed:Fire(theme) end
function Theme:Destroy() self.Changed:Destroy() end
return Theme
