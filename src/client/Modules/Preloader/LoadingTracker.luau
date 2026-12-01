--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	LoadingTracker
	Weighted progress counter used by the Preloader.
	Each asset type has a weight so heavier work (requiring controllers) moves the bar more.
]=]

local ASSET_WEIGHTS: { [string]: number } = {
	controllers = 2,
	images = 1,
	sounds = 1,
}

export type LoadingTracker = {
	totalAssets: number,
	loadedAssets: number,
	totalWeight: number,
	loadedWeight: number,

	registerAssets: (self: LoadingTracker, assetType: string, count: number) -> (),
	assetLoaded: (self: LoadingTracker, assetType: string) -> (),
	getProgress: (self: LoadingTracker) -> number,
	getProgressText: (self: LoadingTracker) -> string,
}

local LoadingTracker = {}

local function registerAssets(self: LoadingTracker, assetType: string, count: number)
	self.totalAssets += count
	self.totalWeight += count * (ASSET_WEIGHTS[assetType] or 1)
end

local function assetLoaded(self: LoadingTracker, assetType: string)
	self.loadedAssets += 1
	self.loadedWeight += ASSET_WEIGHTS[assetType] or 1
end

local function getProgress(self: LoadingTracker): number
	if self.totalWeight == 0 then
		return 1
	end
	return math.clamp(self.loadedWeight / self.totalWeight, 0, 1)
end

local function getProgressText(self: LoadingTracker): string
	if self.totalAssets == 0 then
		return "Loading..."
	end

	return string.format(
		"Loading... %d/%d (%d%%)",
		self.loadedAssets,
		self.totalAssets,
		math.floor(self:getProgress() * 100)
	)
end

function LoadingTracker.new(): LoadingTracker
	return {
		totalAssets = 0,
		loadedAssets = 0,
		totalWeight = 0,
		loadedWeight = 0,

		registerAssets = registerAssets,
		assetLoaded = assetLoaded,
		getProgress = getProgress,
		getProgressText = getProgressText,
	}
end

return LoadingTracker
