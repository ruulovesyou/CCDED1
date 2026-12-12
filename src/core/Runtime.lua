local Runtime = {}
Runtime.__index = Runtime
function Runtime.new()
    local self = setmetatable({}, Runtime)
    self.Gui = rawget(_G, "Instance") and Instance or nil
    self.UserInput = rawget(_G, "game") and pcall(function() return game:GetService("UserInputService") end) or false
    return self
end
function Runtime:HasGui() return self.Gui ~= nil end
function Runtime:Create(className) if not self.Gui then return { ClassName = className } end; return self.Gui.new(className) end
function Runtime:Protect(callback, ...) return pcall(callback, ...) end
return Runtime
