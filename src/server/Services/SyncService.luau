--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Sends server state to clients with CharmSync. Only changes are sent after the first sync.

	Register state during your service's Init():
		-- Same value for everyone (round status, timer...)
		SyncService:AddSharedSignal("roundStatus", roundStatusAtom)

		-- Different value per player; each player only receives their own
		SyncService:AddPlayerSignal(SyncKeys.PlayerData, function(player)
			return Charm.computed(function() return allData()[player.UserId] end)
		end)

	The client must subscribe with the same keys (see client/Controllers/SyncController).
]=]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharmSync = require(ReplicatedStorage.Packages.CharmSync)
local SyncKeys = require(ReplicatedStorage.Shared.SyncKeys)
local Net = require(script.Parent.Parent.Net)

type Getter = () -> any

local SyncService = {}

local sharedSignals: { [string]: Getter } = {}
local playerSignalFactories: { [string]: (player: Player) -> Getter } = {}
local syncingPlayers: { [Player]: boolean } = {}

--|| Private ||--

local function startSyncing(player: Player)
	-- Ignore repeated requests (only the first one is legitimate)
	if syncingPlayers[player] then
		return
	end
	syncingPlayers[player] = true

	local signals = table.clone(sharedSignals)
	for key, factory in playerSignalFactories do
		signals[SyncKeys.forPlayer(key, player.UserId)] = factory(player)
	end

	CharmSync.server.addSignalsToClient(player, signals)
end

--|| Public ||--

function SyncService:AddSharedSignal(key: string, getter: Getter)
	sharedSignals[key] = getter
end

function SyncService:AddPlayerSignal(key: string, factory: (player: Player) -> Getter)
	playerSignalFactories[key] = factory
end

--|| Lifecycle ||--

function SyncService:Start()
	CharmSync.server.connect(function(player, payloads)
		Net.SyncPatch.Fire(player, payloads)
	end)

	Net.SyncReady.On(startSyncing)

	Players.PlayerRemoving:Connect(function(player)
		syncingPlayers[player] = nil
		CharmSync.server.removeClient(player)
	end)
end

return SyncService
