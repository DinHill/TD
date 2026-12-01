--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Default data for every player profile. New fields added here are filled in for existing
	players automatically when their profile loads (ProfileStore Reconcile).

	Rules for saved data (DataStore limits):
	  - no Instances, functions, buffers or userdata (Vector3, Color3...) - serialize them first
	  - no arrays with gaps, no tables mixing array and string keys
	  - saved keys are permanent: to rename, remove or reshape one, bump DataVersion and add a
	    migration in src/server/Migrations.luau
]=]

export type Settings = {
	MusicVolume: number,
	SfxVolume: number,
	LowGraphics: boolean,
}

export type Data = {
	-- Shape version of this table, upgraded by src/server/Migrations.luau. Must equal
	-- #Migrations + 1.
	DataVersion: number,
	Coins: number,
	Settings: Settings,
	-- Server only (not sent to the client): last processed developer product purchases, used by
	-- PurchaseService to never grant twice
	PurchaseIdCache: { string },
}

local DataTemplate: Data = {
	DataVersion = 1,
	Coins = 0,
	Settings = {
		MusicVolume = 0.5,
		SfxVolume = 0.5,
		LowGraphics = false,
	},
	PurchaseIdCache = {},
}

return DataTemplate
