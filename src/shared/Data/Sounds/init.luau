--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	All sounds of the game, by name. Every ModuleScript under this one (folders allowed) returns
	a table of `Name = SoundInfo`; they are merged here. Names must be unique.

	Used by SoundController (playing) and the Preloader (preloading every Id).
]=]

export type Category = "Music" | "Sfx"

export type SoundInfo = {
	Id: number,
	Category: Category, -- which volume setting controls this sound
	Volume: number?, -- default 0.5
	Looped: boolean?,
	PlaybackSpeed: number?,
	Spammable: boolean?, -- false: ignore Play() while this sound is already playing (default true)
	-- 3D only (when played inside a part):
	RollOffMinDistance: number?,
	RollOffMaxDistance: number?,
}

local sounds: { [string]: SoundInfo } = {}

for _, module in script:GetDescendants() do
	if not module:IsA("ModuleScript") then
		continue
	end

	local ok, result = pcall(require, module)
	if not ok or type(result) ~= "table" then
		warn(`[Sounds] Could not load {module:GetFullName()}:`, result)
		continue
	end

	for name, info in result do
		if sounds[name] then
			warn(`[Sounds] Duplicate sound name "{name}" in {module:GetFullName()}`)
		end
		sounds[name] = info
	end
end

return table.freeze(sounds)
