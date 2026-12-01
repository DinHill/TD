--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Saves player settings sent by the client. Values are validated and kept in range before saving,
	and each player is rate-limited, since anything coming from a client can't be trusted.
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataTemplate = require(ReplicatedStorage.Shared.Data.DataTemplate)
local RateLimit = require(ReplicatedStorage.Shared.Utils.RateLimit)
local DataService = require(script.Parent.DataService)
local Net = require(script.Parent.Parent.Net)

type Settings = DataTemplate.Settings

local DEFAULTS = DataTemplate.Settings

-- The client only sends settings after the player stops changing them, so this is generous
local updateLimit = RateLimit.new(1, 5)

local SettingsService = {}

--|| Private ||--

local function toVolume(value: unknown, default: number): number
	if type(value) ~= "number" or value ~= value then -- not a number, or NaN
		return default
	end
	return math.clamp(value, 0, 1)
end

local function saveSettings(player: Player, settings: { [string]: unknown })
	if not updateLimit:Allow(player) then
		return
	end

	local nextSettings: Settings = {
		MusicVolume = toVolume(settings.MusicVolume, DEFAULTS.MusicVolume),
		SfxVolume = toVolume(settings.SfxVolume, DEFAULTS.SfxVolume),
		LowGraphics = settings.LowGraphics == true,
	}

	DataService:Update(player, function(data)
		data.Settings = nextSettings
		return nil
	end)
end

--|| Lifecycle ||--

function SettingsService:Start()
	Net.UpdateSettings.On(function(player, settings)
		saveSettings(player, settings :: any)
	end)
end

return SettingsService
