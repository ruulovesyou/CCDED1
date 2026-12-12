local Component, Registry, Factory = require("Component"), require("Registry"), require("Factory")
local Tab = {}; Tab.__index = Tab
function Tab:CreateSubTab(name, config) local item = Component.new("SubTab", name, config); item.Parent = self; self.SubTabs = self.SubTabs or Registry.new(); self.SubTabs:Add(item); return item end
function Tab:CreateSection(name, config) local section = Component.new("Section", name, config); section.Parent = self; self.Sections = self.Sections or Registry.new(); self.Sections:Add(section); for key, fn in pairs(Factory) do section[key] = fn end; return section end
function Tab:Destroy() if self.SubTabs then self.SubTabs:Destroy() end; if self.Sections then self.Sections:Destroy() end; Component.Destroy(self) end
return Tab
