local Registry = {}; Registry.__index = Registry
function Registry.new() return setmetatable({ Items = {} }, Registry) end
function Registry:Add(item) table.insert(self.Items, item); return item end
function Registry:Find(name) for _, item in ipairs(self.Items) do if item.Name == name then return item end end end
function Registry:Destroy() for _, item in ipairs(self.Items) do item:Destroy() end; table.clear(self.Items) end
return Registry
