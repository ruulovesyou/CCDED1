local Component, Registry, Factory = require("Component"), require("Registry"), require("Factory")
local Tab = {}; Tab.__index = Tab
Factory.Attach(Tab)
function Tab:CreateSubTab(config) if type(config) == "string" then config = { Name = config } end; local item = Component.new("SubTab", config, self); item.Parent = self; self.SubTabs = self.SubTabs or Registry.new(); self.SubTabs:Add(item); return item end
function Tab:CreateSection(config) return Factory.CreateSection(self, config) end
function Tab:Destroy() if self.SubTabs then self.SubTabs:Destroy() end; if self.Sections then self.Sections:Destroy() end; Component.Destroy(self) end
return Tab
