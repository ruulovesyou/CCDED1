local Component, Registry, Factory = require("Component"), require("Registry"), require("Factory")
local Tab = {}; Tab.__index = Tab
for name, constructor in pairs(Factory) do
    Tab[name] = function(self, config) return constructor(self, config) end
end
function Tab:CreateSubTab(config) if type(config) == "string" then config = { Name = config } end; local item = Component.new("SubTab", config, self); item.Parent = self; self.SubTabs = self.SubTabs or Registry.new(); self.SubTabs:Add(item); return item end
function Tab:CreateSection(config) if type(config) == "string" then config = { Name = config } end; local section = Component.new("Section", config, self); section.Parent = self; self.Sections = self.Sections or Registry.new(); self.Sections:Add(section); for key, fn in pairs(Factory) do section[key] = fn end; return section end
function Tab:Destroy() if self.SubTabs then self.SubTabs:Destroy() end; if self.Sections then self.Sections:Destroy() end; Component.Destroy(self) end
return Tab
