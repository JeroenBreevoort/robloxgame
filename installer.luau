local sources = {}
assert(not game:GetService("RunService"):IsRunning(), "Stop Play before installing FarmGame")
assert(sources.Server, "Use the generated installer, not the template")
local marker = "FarmGameFirstPlayable"
local writes = {}

local function stage(parent,name,class,key)
	local target
	for _,child in parent:GetChildren() do
		if child.Name == name then
			assert(not target and child.ClassName == class and child:GetAttribute(marker) == key,
				"FarmGame name conflict: "..name.."; no changes made")
			target = child
		end
	end
	if not target then
		target = Instance.new(class)
		target.Name = name
		target:SetAttribute(marker,key)
	end
	table.insert(writes,{object=target,parent=parent,source=sources[key]})
	return target
end

local server = stage(game:GetService("ServerScriptService"),"FarmSession","Script","Server")
for _,key in {"Art","Economy","Scene"} do
	stage(server,key,"ModuleScript",key)
end
stage(game:GetService("StarterPlayer").StarterPlayerScripts,"FarmView","LocalScript","Client")
assert(not game:GetService("Workspace"):FindFirstChild("FarmSession"), "Workspace.FarmSession is reserved at runtime; no changes made")
for _,write in writes do
	if write.object.Source ~= write.source then
		write.object.Source = write.source
	end
	if not write.object.Parent then
		write.object.Parent = write.parent
	end
end
print("FarmGame installed: FarmSession + 3 modules, FarmView")
