local Signal = {}
Signal.__index = Signal

function Signal.new()
    return setmetatable({ _listeners = {}, _next = 0, _destroyed = false }, Signal)
end

function Signal:Connect(callback)
    assert(type(callback) == "function", "Signal callback must be a function")
    if self._destroyed then return { Disconnect = function() end } end
    self._next += 1
    local id = self._next
    self._listeners[id] = callback
    local connection = { Connected = true }
    function connection:Disconnect()
        if self.Connected then self.Connected = false; self._signal._listeners[id] = nil end
    end
    connection._signal = self
    return connection
end

function Signal:Fire(...)
    if self._destroyed then return end
    for _, callback in pairs(self._listeners) do pcall(callback, ...) end
end

function Signal:Destroy()
    self._destroyed = true
    table.clear(self._listeners)
end

return Signal
