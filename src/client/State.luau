--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Client state (Charm atoms). Read an atom by calling it, e.g. State.playerData().

	In React:      local data = ReactCharm.useAtom(State.playerData)
	Anywhere else: Charm.subscribe(State.playerData, function(data) ... end)

	playerData, gamePasses and policy are synced from the server (read-only here: change them on
	the server).
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local DataTemplate = require(ReplicatedStorage.Shared.Data.DataTemplate)
local Policy = require(ReplicatedStorage.Shared.Policy)
local Table = require(ReplicatedStorage.Shared.Utils.Table)

local State = {
	-- This player's saved data, nil until it has loaded (synced from DataService).
	-- Server-only fields such as PurchaseIdCache are not included.
	playerData = Charm.atom(nil :: DataTemplate.Data?),

	-- Game passes this player owns, e.g. { VIP = true } (synced from PurchaseService)
	gamePasses = Charm.atom({} :: { [string]: boolean }),

	-- What this player may see or buy under Roblox policy (synced from ComplianceService).
	-- Restricted until the server has checked.
	policy = Charm.atom(Policy.RESTRICTED),

	-- Settings currently applied on this client. Includes unsaved edits while the player is
	-- dragging a slider; change them with SettingsController:Set
	settings = Charm.atom(Table.deepCopy(DataTemplate.Settings)),

	-- Name of the open menu (e.g. "Settings"), or nil when none is open
	openScreen = Charm.atom(nil :: string?),
}

return State
