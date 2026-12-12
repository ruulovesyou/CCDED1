local Lifecycle = {}
Lifecycle.__index = Lifecycle
function Lifecycle.new() return setmetatable({ _items = {}, _destroyed = false }, Lifecycle) end
function Lifecycle:Add(item) if self._destroyed then return item end; table.insert(self._items, item); return item end
function Lifecycle:Destroy()
    if self._destroyed then return end; self._destroyed = true
    for i = #self._items, 1, -1 do local item = self._items[i]; if type(item) == "function" then pcall(item) elseif item.Destroy then pcall(function() item:Destroy() end) elseif item.Disconnect then pcall(function() item:Disconnect() end) end end
    table.clear(self._items)
end
return Lifecycle
