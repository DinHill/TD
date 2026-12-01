--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Receives server state (CharmSync) and writes it into the client State atoms.
	To sync something new: register it on the server (SyncService) and add the same key below.
]=]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharmSync = require(ReplicatedStorage.Packages.CharmSync)
local SyncKeys = require(ReplicatedStorage.Shared.SyncKeys)
local Net = require(script.Parent.Parent.Net)
local State = require(script.Parent.Parent.State)

local SyncController = {}

--|| Lifecycle ||--

function SyncController:Start()
	local userId = Players.LocalPlayer.UserId

	-- Atoms of different types, so the table is typed loosely
	local setters: { [string]: any } = {}
	setters[SyncKeys.forPlayer(SyncKeys.PlayerData, userId)] = State.playerData
	setters[SyncKeys.forPlayer(SyncKeys.GamePasses, userId)] = State.gamePasses
	setters[SyncKeys.forPlayer(SyncKeys.Policy, userId)] = State.policy
	CharmSync.client.addSignals(setters)

	Net.SyncPatch.On(function(payloads)
		CharmSync.client.patch(payloads :: any)
	end)

	-- Tell the server we're ready; it answers with the full state, then only changes
	Net.SyncReady.Fire()
end

return SyncController
