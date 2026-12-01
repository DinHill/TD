--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Plays sounds and music by name (names come from Shared/Data/Sounds).

		SoundController:Play("UI_Click")              -- 2D, heard everywhere
		SoundController:Play("Misc_Example", part)    -- 3D, heard around the part (or attachment)
		SoundController:Stop("Misc_Example")
		SoundController:PlayMusic("Music_Example")    -- one track at a time, crossfades
		SoundController:StopMusic()

	Each sound belongs to a category ("Music" or "Sfx") whose volume follows the player's settings.
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Sounds = require(ReplicatedStorage.Shared.Data.Sounds)

type Category = Sounds.Category

local DEFAULT_VOLUME = 0.5
local DEFAULT_MUSIC_FADE = 1

local SoundController = {}

local groups: { [string]: SoundGroup } = {}
local playing: { [string]: { Sound } } = {}
local warnedNames: { [string]: boolean } = {}
local currentMusic: { name: string, sound: Sound }? = nil

local function warnOnce(name: string, message: string)
	if not warnedNames[name] then
		warnedNames[name] = true
		warn(`[SoundController] {message}`)
	end
end

local function getInfo(name: string): Sounds.SoundInfo?
	local info = Sounds[name]
	if info == nil then
		warnOnce(name, `Unknown sound "{name}"`)
		return nil
	end
	if info.Id == 0 then
		warnOnce(name, `Sound "{name}" has no Id yet`)
		return nil
	end
	return info
end

local function track(name: string, sound: Sound)
	local list = playing[name]
	if list == nil then
		list = {}
		playing[name] = list
	end
	table.insert(list, sound)

	sound.Destroying:Once(function()
		local index = table.find(list, sound)
		if index then
			table.remove(list, index)
		end
	end)
end

local function createSound(name: string, info: Sounds.SoundInfo, parent: Instance?): Sound
	local group = groups[info.Category] or groups.Sfx

	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = `rbxassetid://{info.Id}`
	sound.Volume = info.Volume or DEFAULT_VOLUME
	sound.Looped = info.Looped == true
	sound.PlaybackSpeed = info.PlaybackSpeed or 1
	sound.SoundGroup = group
	if info.RollOffMinDistance then
		sound.RollOffMinDistance = info.RollOffMinDistance
	end
	if info.RollOffMaxDistance then
		sound.RollOffMaxDistance = info.RollOffMaxDistance
	end
	-- Inside a part/attachment the sound is 3D; inside SoundService it plays everywhere
	sound.Parent = parent or group

	track(name, sound)
	return sound
end

local function fadeTo(sound: Sound, volume: number, duration: number): Tween
	local tween = TweenService:Create(sound, TweenInfo.new(duration), { Volume = volume })
	tween:Play()
	return tween
end

--|| Public ||--

function SoundController:Play(name: string, parent: Instance?): Sound?
	local info = getInfo(name)
	if info == nil then
		return nil
	end

	local active = playing[name]
	if info.Spammable == false and active and #active > 0 then
		return active[1]
	end

	local sound = createSound(name, info, parent)
	if not sound.Looped then
		sound.Ended:Once(function()
			sound:Destroy()
		end)
	end
	sound:Play()
	return sound
end

function SoundController:Stop(name: string)
	local active = playing[name]
	if active == nil then
		return
	end
	for _, sound in table.clone(active) do
		sound:Destroy()
	end
end

function SoundController:PlayMusic(name: string, fadeTime: number?)
	if currentMusic and currentMusic.name == name then
		return
	end

	local info = getInfo(name)
	if info == nil then
		return
	end

	local duration = fadeTime or DEFAULT_MUSIC_FADE
	self:StopMusic(duration)

	local sound = createSound(name, info, nil)
	sound.Looped = true
	sound.Volume = 0
	sound:Play()
	fadeTo(sound, info.Volume or DEFAULT_VOLUME, duration)

	currentMusic = { name = name, sound = sound }
end

function SoundController:StopMusic(fadeTime: number?)
	if currentMusic == nil then
		return
	end

	local sound = currentMusic.sound
	currentMusic = nil
	fadeTo(sound, 0, fadeTime or DEFAULT_MUSIC_FADE).Completed:Once(function()
		sound:Destroy()
	end)
end

function SoundController:SetCategoryVolume(category: Category, volume: number)
	local group = groups[category]
	if group then
		group.Volume = math.clamp(volume, 0, 1)
	end
end

--|| Lifecycle ||--

function SoundController:Init()
	local categories: { Category } = { "Music", "Sfx" }
	for _, category in categories do
		local group = Instance.new("SoundGroup")
		group.Name = category
		group.Parent = SoundService
		groups[category] = group
	end
end

return SoundController
