--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Runs a callback once for every player: those already in the server and those who join later.
	Using only Players.PlayerAdded misses players who joined before your script connected.

		onPlayerAdded(function(player)
			print(player.Name, "is here")
		end)
]=]

local Players = game:GetService("Players")

local function onPlayerAdded(callback: (player: Player) -> ()): RBXScriptConnection
	-- A player can show up both in GetPlayers and in a PlayerAdded event that is still queued
	-- (deferred signals), so each player is handled only once.
	local handled: { [Player]: boolean } = setmetatable({}, { __mode = "k" }) :: any

	local function handle(player: Player)
		if handled[player] then
			return
		end
		handled[player] = true
		callback(player)
	end

	local connection = Players.PlayerAdded:Connect(handle)
	for _, player in Players:GetPlayers() do
		task.spawn(handle, player)
	end
	return connection
end

return onPlayerAdded
