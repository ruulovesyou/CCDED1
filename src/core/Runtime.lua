local Runtime = {}
Runtime.__index = Runtime
function Runtime.new()
    local self = setmetatable({}, Runtime)
    local ok = pcall(function() self.Gui = Instance end)
    if not ok or not self.Gui or type(self.Gui.new) ~= "function" then self.Gui = nil end
    local inputOk = pcall(function() return game:GetService("UserInputService") end)
    self.UserInput = inputOk
    return self
end
function Runtime:HasGui() return self.Gui ~= nil end
function Runtime:Create(className) if not self.Gui then return { ClassName = className, Destroy = function() end } end; return self.Gui.new(className) end
function Runtime:Tween(instance, duration, properties)
    if not instance or type(instance.IsA) ~= "function" then return end
    local ok, tweenService = pcall(function() return game:GetService("TweenService") end)
    if not ok then return end
    local tween = tweenService:Create(instance, TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), properties); tween:Play(); return tween
end
function Runtime:Corner(instance, radius)
    if not instance or type(instance.IsA) ~= "function" or not instance:IsA("GuiObject") then return end
    local corner = self:Create("UICorner"); corner.CornerRadius = UDim.new(0, radius or 6); corner.Parent = instance; return corner
end
function Runtime:Stroke(instance, color, transparency)
    if not instance or type(instance.IsA) ~= "function" or not instance:IsA("GuiObject") then return end
    local stroke = self:Create("UIStroke"); stroke.Color = color; stroke.Transparency = transparency or 0; stroke.Thickness = 1; stroke.Parent = instance; return stroke
end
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
