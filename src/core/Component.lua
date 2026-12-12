local State, Signal, Lifecycle = require("State"), require("Signal"), require("Lifecycle")
local Component = {}; Component.__index = Component
function Component.new(kind, config, parent)
    config = config or {}
    local self = setmetatable({ Kind = kind, Name = config.Name or config.name or kind, Config = config, Changed = Signal.new(), Lifecycle = Lifecycle.new(), State = State.new(), Disabled = false, Locked = false, Destroyed = false, Parent = parent }, Component)
    self.value = config.Value ~= nil and config.Value or config.value
    if self.value ~= nil then self.State:Set("Value", self.value) end
    self.State.Changed:Connect(function(key, value, old) if key == "Value" then self.value = value end; self.Changed:Fire(value, old, self) end)
    return self
end
function Component:Get() return self.State:Get("Value") end
function Component:Set(value, silent) if not self.Destroyed and not self.Locked then self.State:Set("Value", value, silent) end; return self end
function Component:OnChanged(callback) return self.Changed:Connect(callback) end
function Component:Lock(reason) self.Locked = true; self.LockReason = reason; return self end
function Component:Unlock() self.Locked = false; self.LockReason = nil; return self end
function Component:IsLocked() return self.Locked end
function Component:SetDisabled(value) self.Disabled = value == true; return self end
Component.Remove = function(self) return self:Destroy() end
Component.MoveTo = function(self, index) self.Index = index; return self end
Component.MoveToTop = function(self) return self:MoveTo(1) end
Component.MoveToBottom = function(self) return self:MoveTo(math.huge) end
Component.MoveUp = function(self) return self:MoveTo((self.Index or 1) - 1) end
Component.MoveDown = function(self) return self:MoveTo((self.Index or 0) + 1) end
function Component:Destroy() if self.Destroyed then return end; self.Destroyed = true; self.Lifecycle:Destroy(); self.Changed:Destroy(); self.State:Destroy() end
return Component
