local Instance = {}
function Instance.new(class)
	local item = {ClassName=class,attributes={},children={}}
	function item:GetChildren() return self.children end
	function item:FindFirstChild(name)
		for _,child in self.children do
			if child.Name == name then return child end
		end
	end
	function item:SetAttribute(k,v) self.attributes[k] = v end
	function item:GetAttribute(k) return self.attributes[k] end
	return setmetatable(item,{
		__newindex = function(t,k,value)
			if k == "Parent" then table.insert(value.children,t) end
			rawset(t,k,value)
		end,
	})
end
local server, client, world = Instance.new("ServerScriptService"),Instance.new("StarterPlayerScripts"),Instance.new("Workspace")
local running = false
local game = {
	ServerScriptService=server, StarterPlayer={StarterPlayerScripts=client}, Workspace=world,
	RunService={ IsRunning=function() return running end },
}
function game:GetService(name) return self[name] end

local function install()
	__INSTALL__
end

local art = Instance.new("Model")
art.Name = "Crate"
art.Parent = world
running = true
assert(not pcall(install) and #server.children == 0)
running = false
art.Name = "FarmSession"
assert(not pcall(install) and #server.children == 0)
art.Name = "Crate"
install()
local main, view = server.children[1],client.children[1]
assert(main.Name == "FarmSession" and view.Name == "FarmView")
local nested = Instance.new("MeshPart")
nested.Name = "Art"
nested.Parent = main
view.Source = "stale"
assert(not pcall(install) and view.Source == "stale")
nested.Name = "Preserve"
install()
install()
assert(#server.children == 1 and #client.children == 1 and #main.children == 4)
assert(main == server.children[1] and view == client.children[1])
assert(nested == main.children[4] and world.children[1] == art)
assert(main.Source == expected.Server and view.Source == expected.Client)
for _,name in {"Art","Scene","Economy"} do
	assert(main:FindFirstChild(name).Source == expected[name])
end
print("Installer repeat, recovery, source equality, conflicts and art preservation passed")
