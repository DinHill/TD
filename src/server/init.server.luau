--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Server entry point. Loads every module in Services whose name ends with "Service", then:
	  1. calls :Init() on each, one after another (set up your own state here, don't call other services)
	  2. calls :Start() on each, in parallel (safe to use other services and yield here)

	To add a service: create Services/MyService.luau returning a table with optional Init/Start methods.
	Other code uses it with a normal require: require(ServerScriptService.Server.Services.MyService)
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loader = require(ReplicatedStorage.Packages.Loader)

local services = Loader.LoadChildren(script.Services, Loader.MatchesName("Service$"))

for name, service in services do
	if type(service.Init) == "function" then
		local ok, err = pcall(service.Init, service)
		if not ok then
			warn(`[Server] {name}:Init() failed:`, err)
		end
	end
end

Loader.SpawnAll(services, "Start")

print("[Server] Started")
