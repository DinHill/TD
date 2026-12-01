--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Loads, saves and changes player data (ProfileStore + Charm).

	Reading:
		local data = DataService:GetData(player)          -- read-only table, or nil if not loaded yet
		local data = DataService:WaitForData(player, 10)  -- yields until loaded (nil on timeout or leave)

	Changing (always through Update - the data table itself is read-only):
		DataService:Update(player, function(data)
			data.Coins += 100
		end)

	Reacting to changes:
		Charm.subscribe(DataService:GetDataSignal(player), function(data) ... end)

	Every change is saved automatically and synced to that player's client (State.playerData),
	except server-only fields (SERVER_ONLY_KEYS). Profiles are upgraded by src/server/Migrations
	when they load.
]=]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Signal = require(ReplicatedStorage.Packages.Signal)
local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)

local DataTemplate = require(ReplicatedStorage.Shared.Data.DataTemplate)
local SyncKeys = require(ReplicatedStorage.Shared.SyncKeys)
local Table = require(ReplicatedStorage.Shared.Utils.Table)
local onPlayerAdded = require(ReplicatedStorage.Shared.Utils.PlayerAdded)
local Migrations = require(script.Parent.Parent.Migrations)
local SyncService = require(script.Parent.SyncService)

type Data = DataTemplate.Data

type Connection = { Disconnect: (self: any) -> () }
type ProfileSignal<T...> = { Connect: (self: any, listener: (T...) -> ()) -> Connection }

-- The parts of a ProfileStore profile this base uses (the package's own types aren't re-exported
-- by Wally's link file).
export type Profile = {
	Data: any,
	LastSavedData: any,
	OnSessionEnd: ProfileSignal<()>,
	OnAfterSave: ProfileSignal<any>,
	IsActive: (self: any) -> boolean,
	Save: (self: any) -> (),
	EndSession: (self: any) -> (),
	Reconcile: (self: any) -> (),
	AddUserId: (self: any, userId: number) -> (),
}

-- Changing the store name starts everyone with fresh data
local STORE_NAME = "PlayerData"
local LOAD_FAILED_MESSAGE = "Your data couldn't be loaded. Please rejoin."
local SESSION_ENDED_MESSAGE = "Your data was loaded on another server. Please rejoin."
local NEWER_DATA_MESSAGE = "This server is running an older version of the game. Please rejoin."
local WAIT_POLL_INTERVAL = 0.1
local CURRENT_DATA_VERSION = #Migrations + 1

-- Saved, but never sent to the client
local SERVER_ONLY_KEYS = { "PurchaseIdCache" }

local DataService = {}

-- Fires (player, data) once a player's data is loaded
DataService.DataLoaded = Signal.new()

local playerStore = ProfileStore.New(STORE_NAME, DataTemplate)
local profiles: { [Player]: Profile } = {}

-- Source of truth for loaded data, by UserId. Values are frozen in Studio (Charm), so they can't
-- be changed by accident - use DataService:Update.
local allData = Charm.atom({} :: { [number]: Data })

--|| Private ||--

local function setData(userId: number, data: Data?)
	allData(function(current)
		local nextData = table.clone(current)
		if data then
			nextData[userId] = data
		else
			nextData[userId] = nil
		end
		return nextData
	end)
end

-- Upgrades `data` in place to CURRENT_DATA_VERSION and returns that version. Errors if a
-- migration fails.
local function migrate(data: { [string]: any }): number
	local version = data.DataVersion or 1
	while version < CURRENT_DATA_VERSION do
		Migrations[version](data)
		version += 1
		data.DataVersion = version
	end
	return version
end

local function kick(player: Player, message: string)
	if player.Parent == Players then
		player:Kick(message)
	end
end

local function loadProfile(player: Player)
	local profile: Profile? = playerStore:StartSessionAsync(
		`Player_{player.UserId}`,
		{
			Cancel = function()
				return player.Parent ~= Players
			end,
		} :: any
	) :: any

	if profile == nil then
		kick(player, LOAD_FAILED_MESSAGE)
		return
	end

	-- Data saved by a newer server (during an update): don't touch it, it would be downgraded
	local savedVersion = profile.Data.DataVersion or 1
	if savedVersion > CURRENT_DATA_VERSION then
		profile:EndSession()
		kick(player, NEWER_DATA_MESSAGE)
		return
	end

	-- Migrate a copy, so a failing migration leaves the saved data untouched
	if savedVersion < CURRENT_DATA_VERSION then
		local migrated = Table.deepCopy(profile.Data)
		local ok, err = pcall(migrate, migrated)
		if not ok then
			warn(`[DataService] Migration failed for {player.Name} (version {savedVersion}):`, err)
			profile:EndSession()
			kick(player, LOAD_FAILED_MESSAGE)
			return
		end
		profile.Data = migrated
	end

	profile:AddUserId(player.UserId) -- GDPR compliance
	profile:Reconcile() -- fill in fields added to DataTemplate since the last session

	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		setData(player.UserId, nil)
		kick(player, SESSION_ENDED_MESSAGE)
	end)

	if player.Parent ~= Players then
		profile:EndSession()
		return
	end

	profiles[player] = profile
	setData(player.UserId, profile.Data)
	DataService.DataLoaded:Fire(player, profile.Data)
end

-- The player's data without server-only fields. Memoized so other players' changes (which
-- re-run this computed) don't produce a new table and an empty sync patch.
local function getClientDataSignal(player: Player): () -> { [string]: any }?
	local userId = player.UserId
	local lastSource: Data? = nil
	local lastView: { [string]: any }? = nil

	return Charm.computed(function()
		local data = allData()[userId]
		if data ~= lastSource then
			lastSource = data
			if data == nil then
				lastView = nil
			else
				local view: { [string]: any } = table.clone(data) :: any
				for _, key in SERVER_ONLY_KEYS do
					view[key] = nil
				end
				lastView = view
			end
		end
		return lastView
	end)
end

--|| Public ||--

function DataService:GetData(player: Player): Data?
	return Charm.untracked(allData)[player.UserId]
end

-- Yields until the player's data is loaded. Returns nil if the player leaves, or after `timeout`
-- seconds if one is given.
function DataService:WaitForData(player: Player, timeout: number?): Data?
	local deadline = if timeout then os.clock() + timeout else math.huge
	while profiles[player] == nil and player.Parent == Players and os.clock() < deadline do
		task.wait(WAIT_POLL_INTERVAL)
	end
	return self:GetData(player)
end

-- A Charm getter for one player's data, for Charm.subscribe / computed / effect.
function DataService:GetDataSignal(player: Player): () -> Data?
	local userId = player.UserId
	return Charm.computed(function()
		return allData()[userId]
	end)
end

-- The raw ProfileStore profile. Only needed for advanced use (e.g. waiting for a save).
function DataService:GetProfile(player: Player): Profile?
	return profiles[player]
end

--[=[
	Changes a player's data. The updater receives a writable copy: change it in place, or return a
	new table. It must not yield: two updates running at once would overwrite each other.
	If the updater errors or yields, nothing is changed.
	Returns true on success, or false and the error message.
]=]
function DataService:Update(player: Player, updater: (data: Data) -> Data?): (boolean, string?)
	local profile = profiles[player]
	local current = self:GetData(player)
	if profile == nil or current == nil or not profile:IsActive() then
		return false, "Data not loaded"
	end

	local draft = Table.deepCopy(current)
	local thread = coroutine.create(updater)
	local ok, result = coroutine.resume(thread, draft)

	if coroutine.status(thread) ~= "dead" then
		coroutine.close(thread)
		warn(`[DataService] Update for {player.Name} yielded - updaters must not yield`)
		return false, "Updater yielded"
	end
	if not ok then
		warn(`[DataService] Update failed for {player.Name}:`, debug.traceback(thread, tostring(result)))
		return false, tostring(result)
	end

	local nextData: Data = if result ~= nil then result else draft
	profile.Data = nextData
	setData(player.UserId, nextData)
	return true
end

--|| Lifecycle ||--

function DataService:Init()
	if DataTemplate.DataVersion ~= CURRENT_DATA_VERSION then
		warn(
			`[DataService] DataTemplate.DataVersion is {DataTemplate.DataVersion} but Migrations expects`
				.. ` {CURRENT_DATA_VERSION}. New players would skip migrations - fix one of them.`
		)
	end

	SyncService:AddPlayerSignal(SyncKeys.PlayerData, getClientDataSignal)
end

function DataService:Start()
	onPlayerAdded(loadProfile)

	Players.PlayerRemoving:Connect(function(player)
		local profile = profiles[player]
		if profile then
			profile:EndSession()
		end
	end)
end

return DataService
