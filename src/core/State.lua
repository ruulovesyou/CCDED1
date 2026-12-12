local Signal = require("Signal")
local State = {}
State.__index = State

function State.new(initial)
    return setmetatable({ _values = initial or {}, Changed = Signal.new() }, State)
end
function State:Get(key) return self._values[key] end
function State:Set(key, value, silent)
    if self._values[key] == value then return value end
    local old = self._values[key]; self._values[key] = value; if not silent then self.Changed:Fire(key, value, old) end; return value
end
function State:Destroy() self.Changed:Destroy(); table.clear(self._values) end
return State
