local State, Signal, Lifecycle = require("State"), require("Signal"), require("Lifecycle")
local Component = {}; Component.__index = Component
function Component.new(kind, name, config)
    local self = setmetatable({ Kind = kind, Name = name or kind, Config = config or {}, Changed = Signal.new(), Lifecycle = Lifecycle.new(), State = State.new(), Disabled = false, Destroyed = false }, Component)
    self.State.Changed:Connect(function(key, value, old) self.Changed:Fire(key, value, old) end)
    return self
end
function Component:Get(key) return self.State:Get(key) end
function Component:Set(key, value) if not self.Destroyed then self.State:Set(key, value) end; return self end
function Component:SetDisabled(value) self.Disabled = value == true; return self end
function Component:OnChanged(callback) return self.Changed:Connect(callback) end
function Component:Destroy() if self.Destroyed then return end; self.Destroyed = true; self.Lifecycle:Destroy(); self.Changed:Destroy(); self.State:Destroy() end
return Component
