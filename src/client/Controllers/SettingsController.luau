--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Applies the player's settings, sends changes to the server to be saved, and opens/closes the
	settings menu (HUD button or the ToggleSettings input action).

		SettingsController:Set("MusicVolume", 0.8)
		SettingsController:Set("LowGraphics", true)
		SettingsController:ToggleMenu()

	Changes apply instantly on the client; they are sent to the server shortly after the player
	stops changing them, so dragging a slider doesn't flood the network.

	To react to a setting in your own code:
		Charm.subscribe(function() return State.settings().LowGraphics end, function(isLow) ... end)
]=]

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local DataTemplate = require(ReplicatedStorage.Shared.Data.DataTemplate)
local Net = require(script.Parent.Parent.Net)
local State = require(script.Parent.Parent.State)
local InputController = require(script.Parent.InputController)
local SoundController = require(script.Parent.SoundController)

type Settings = DataTemplate.Settings
export type SettingKey = "MusicVolume" | "SfxVolume" | "LowGraphics"

local SEND_DELAY = 0.5
local MENU_NAME = "Settings"

local SettingsController = {}

local pendingSend: thread? = nil

--|| Private ||--

local function apply(settings: Settings)
	SoundController:SetCategoryVolume("Music", settings.MusicVolume)
	SoundController:SetCategoryVolume("Sfx", settings.SfxVolume)
	Lighting.GlobalShadows = not settings.LowGraphics
end

local function sendToServer()
	pendingSend = nil
	local settings = Charm.untracked(State.settings)
	Net.UpdateSettings.Fire({
		MusicVolume = settings.MusicVolume,
		SfxVolume = settings.SfxVolume,
		LowGraphics = settings.LowGraphics,
	})
end

--|| Public ||--

function SettingsController:Set(key: SettingKey, value: number | boolean)
	State.settings(function(current)
		local nextSettings = table.clone(current) :: any
		nextSettings[key] = value
		return nextSettings
	end)

	if pendingSend then
		task.cancel(pendingSend)
	end
	pendingSend = task.delay(SEND_DELAY, sendToServer)
end

function SettingsController:ToggleMenu()
	local isOpen = Charm.untracked(State.openScreen) == MENU_NAME
	State.openScreen(if isOpen then nil else MENU_NAME)
end

--|| Lifecycle ||--

function SettingsController:Start()
	-- Use the saved settings when they arrive from the server (unless the player is editing)
	Charm.listen(function()
		local data = State.playerData()
		return data and data.Settings
	end, function(savedSettings)
		if savedSettings and pendingSend == nil then
			State.settings(savedSettings)
		end
	end)

	Charm.listen(State.settings, apply)

	InputController:OnPressed("ToggleSettings", function()
		self:ToggleMenu()
	end)
end

return SettingsController
