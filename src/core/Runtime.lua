local Runtime = {}
Runtime.__index = Runtime
function Runtime.new()
    local self = setmetatable({}, Runtime)
    local ok, instanceFactory = pcall(function() return Instance end)
    self.Gui = ok and instanceFactory and instanceFactory.new and instanceFactory or nil
    local inputOk = pcall(function() return game:GetService("UserInputService") end)
    self.UserInput = inputOk
    return self
end
function Runtime:HasGui() return self.Gui ~= nil end
function Runtime:Create(className) if not self.Gui then return { ClassName = className, Destroy = function() end } end; return self.Gui.new(className) end
function Runtime:GetContainer(requested)
    if requested then return requested end
    local ok, players = pcall(function() return game:GetService("Players") end)
    if ok and players.LocalPlayer then return players.LocalPlayer:FindFirstChildOfClass("PlayerGui") end
    return nil
end
function Runtime:Mount(config)
    local parent = self:GetContainer(config and (config.Parent or config.parent))
    if not parent then return nil end
    local gui = self:Create("ScreenGui"); gui.Name = "CCD_UI"; gui.ResetOnSpawn = false; gui.Parent = parent
    return gui
end
function Runtime:Protect(callback, ...) return pcall(callback, ...) end
return Runtime
