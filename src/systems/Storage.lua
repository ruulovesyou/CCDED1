local Storage = {}; Storage.__index = Storage
function Storage.new() return setmetatable({ Data = {} }, Storage) end
function Storage:Save(name, data) self.Data[name] = data; return true end
function Storage:Load(name) return self.Data[name] end
function Storage:Delete(name) self.Data[name] = nil end
return Storage
