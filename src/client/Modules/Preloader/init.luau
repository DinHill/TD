--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Preloader
	Client-side loading screen + asset preloader.

	Flow of :PreloadContent():
	  1. Take over the "LoadingUI" screen built in ReplicatedFirst, hide core UI and disable the
	     player's controls.
	  2. Require every controller module (blocking), then fire ControllersLoadedSignal (the client
	     entry starts the controllers there).
	  3. Preload images and sounds from the data modules in batches, updating the progress bar.
	  4. Show the final message, restore UI and controls, fire EndPreloaderSignal.

	If skipping is enabled, :Skip() ends the loading screen early; asset preloading keeps running in the background.

	Usage:
		Preloader:Configure({ ... }) -- see DEFAULT_CONFIG below
		Preloader.ControllersLoadedSignal:Connect(startControllers)
		Preloader:PreloadContent()
]=]

-- Services
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

-- Packages
local Signal = require(ReplicatedStorage.Packages.Signal)

-- Modules
local LoadingTracker = require(script.LoadingTracker)

-- Types
export type Paths = {
	controllersPath: Instance?, -- Folder of controller ModuleScripts
	imagesPath: ModuleScript?, -- ModuleScript returning a (nested) table of "rbxassetid://" strings
	soundsPath: ModuleScript?, -- ModuleScript returning a (nested) table of { Id = number } sound definitions
}

export type Config = {
	showLoadingScreen: boolean,
	loadControllers: boolean,
	loadImages: boolean,
	loadSounds: boolean,
	initialDelay: number,
	finalDelay: number,
	skipEnabled: boolean,
	keepLoadingScreen: boolean,
	batchSize: number,
	paths: Paths,
}

type Controls = {
	Enable: (self: any) -> (),
	Disable: (self: any) -> (),
}

-- Constants
local LOADING_UI_NAME = "LoadingUI"
local LOADING_UI_TIMEOUT = 5
local SKIP_BUTTON_DELAY = 3.5
local SKIP_POLL_INTERVAL = 0.1
local FINAL_MESSAGE = "Loading Complete! Have Fun!"
local KEEP_SCREEN_MESSAGE = "You'll be teleported to a new place..."

local DEFAULT_CONFIG: Config = {
	showLoadingScreen = true, -- use the LoadingUI screen, hide core UI and disable controls while loading
	loadControllers = false, -- require every ModuleScript under paths.controllersPath before firing ControllersLoadedSignal
	loadImages = true, -- preload every "rbxassetid://" string returned by paths.imagesPath
	loadSounds = true, -- preload every { Id = number } entry returned by paths.soundsPath
	initialDelay = 0.5, -- seconds to wait after showing the screen, before loading starts
	finalDelay = 1.5, -- seconds the final message stays on screen
	skipEnabled = true, -- allow :Skip() and fire ShowSkipButtonSignal after SKIP_BUTTON_DELAY
	keepLoadingScreen = false, -- keep LoadingUI after loading (e.g. before a teleport); remove it with :DestroyLoadingScreen()
	batchSize = 10, -- assets per ContentProvider:PreloadAsync call
	paths = {},
}

-- Module
local Preloader = {}

Preloader.ControllersLoadedSignal = Signal.new()
Preloader.EndPreloaderSignal = Signal.new()
Preloader.ShowSkipButtonSignal = Signal.new()

-- State
local config: Config = table.clone(DEFAULT_CONFIG)
config.paths = {}

local loadingTracker = LoadingTracker.new()
local hasStarted = false
local hasEnded = false
local isSkipped = false

-- Loading screen cache
local loadingUI: ScreenGui? = nil
local fillFrame: Frame? = nil
local loadingText: TextLabel? = nil
local touchControlFrame: GuiObject? = nil

-- Controls are disabled through the default PlayerModule, so movement, jumping and touch/gamepad
-- input all stop without touching Humanoid values other systems may own.
local controls: Controls? = nil
local wantsFrozen = false

--|| Private ||--

local function findPath(root: Instance, ...: string): Instance?
	local current: Instance? = root
	for _, name in { ... } do
		current = (current :: Instance):FindFirstChild(name)
		if current == nil then
			return nil
		end
	end
	return current
end

local function toAssetId(id: unknown): string?
	if type(id) == "number" then
		-- 0 (or less) is a placeholder for an asset that isn't set up yet
		return if id > 0 then `rbxassetid://{id}` else nil
	elseif type(id) == "string" then
		return if id:match("^rbxassetid://") then id else `rbxassetid://{id}`
	end
	return nil
end

-- Collects unique "rbxassetid://" strings from a nested table of image ids.
local function collectImageIds(source: { [any]: any }, output: { string }, seen: { [string]: boolean })
	for _, value in source do
		if type(value) == "table" then
			collectImageIds(value, output, seen)
		elseif type(value) == "string" and value:match("^rbxassetid://") and not seen[value] then
			seen[value] = true
			table.insert(output, value)
		end
	end
end

-- Collects unique sound ids from a nested table where each sound is a table with an `Id` field.
local function collectSoundIds(source: { [any]: any }, output: { string }, seen: { [string]: boolean })
	for _, value in source do
		if type(value) ~= "table" then
			continue
		end

		if value.Id ~= nil then
			local assetId = toAssetId(value.Id)
			if assetId and not seen[assetId] then
				seen[assetId] = true
				table.insert(output, assetId)
			end
		else
			collectSoundIds(value, output, seen)
		end
	end
end

local function getControls(): Controls?
	local playerScripts = Players.LocalPlayer:FindFirstChildOfClass("PlayerScripts")
	local playerModule = playerScripts and playerScripts:WaitForChild("PlayerModule", LOADING_UI_TIMEOUT)
	if playerModule == nil or not playerModule:IsA("ModuleScript") then
		warn("[Preloader] PlayerModule not found, controls stay enabled while loading")
		return nil
	end

	local ok, result = pcall(function()
		return (require :: any)(playerModule):GetControls()
	end)
	if not ok then
		warn("[Preloader] Could not get the player's controls:", result)
		return nil
	end
	return result
end

local function freezePlayer()
	wantsFrozen = true
	task.spawn(function()
		controls = getControls()
		-- Loading may have ended while the PlayerModule was loading
		if controls and wantsFrozen then
			controls:Disable()
		end
	end)
end

local function unfreezePlayer()
	wantsFrozen = false
	if controls then
		controls:Enable()
	end
end

function Preloader:_RefreshProgress()
	if not isSkipped then
		self:UpdateProgressBar(loadingTracker:getProgress(), loadingTracker:getProgressText())
	end
end

function Preloader:_ShowLoadingScreen()
	if not config.showLoadingScreen then
		return
	end

	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	ReplicatedFirst:RemoveDefaultLoadingScreen()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)

	if UserInputService.TouchEnabled then
		local touchGui = playerGui:WaitForChild("TouchGui", LOADING_UI_TIMEOUT)
		local frame = touchGui and touchGui:FindFirstChild("TouchControlFrame")
		if frame and frame:IsA("GuiObject") then
			touchControlFrame = frame
			frame.Visible = false
		end
	end

	freezePlayer()

	-- LoadingUI is created by ReplicatedFirst/LoadingScreen.client.luau
	local screen = playerGui:WaitForChild(LOADING_UI_NAME, LOADING_UI_TIMEOUT)
	if screen and screen:IsA("ScreenGui") then
		loadingUI = screen
		fillFrame = findPath(screen, "Background", "Bar", "Fill") :: Frame?
		loadingText = findPath(screen, "Background", "Status") :: TextLabel?
	else
		warn("[Preloader] LoadingUI not found in PlayerGui, progress will not be displayed")
	end
end

function Preloader:_LoadControllers()
	local controllersPath = config.paths.controllersPath
	if not config.loadControllers or not controllersPath then
		return
	end

	local controllerModules: { ModuleScript } = {}
	for _, descendant in controllersPath:GetDescendants() do
		if descendant:IsA("ModuleScript") then
			table.insert(controllerModules, descendant)
		end
	end

	loadingTracker:registerAssets("controllers", #controllerModules)

	for _, controllerModule in controllerModules do
		local success, err = pcall(require :: any, controllerModule)
		if not success then
			warn("[Preloader] Failed to load controller:", controllerModule:GetFullName(), err)
		end

		loadingTracker:assetLoaded("controllers")
		self:_RefreshProgress()
		task.wait()
	end
end

-- Preloads content ids in batches. `createInstance` turns an id into the Instance handed to PreloadAsync.
function Preloader:_PreloadAssets(assetType: string, assetIds: { string }, createInstance: (string) -> Instance)
	loadingTracker:registerAssets(assetType, #assetIds)

	local batchSize = math.max(1, config.batchSize)
	for batchStart = 1, #assetIds, batchSize do
		local batchEnd = math.min(batchStart + batchSize - 1, #assetIds)
		local batch: { Instance } = {}
		for index = batchStart, batchEnd do
			table.insert(batch, createInstance(assetIds[index]))
		end

		-- PreloadAsync yields until the whole batch is done; the callback only drives the progress bar.
		local reported = 0
		ContentProvider:PreloadAsync(batch, function(contentId: string, status: Enum.AssetFetchStatus)
			if status ~= Enum.AssetFetchStatus.Success then
				warn("[Preloader] Failed to preload", assetType, contentId, status)
			end
			if reported < #batch then
				reported += 1
				loadingTracker:assetLoaded(assetType)
				self:_RefreshProgress()
			end
		end)

		-- Count anything the callback didn't report so progress always reaches 100%.
		for _ = reported + 1, #batch do
			loadingTracker:assetLoaded(assetType)
		end
		self:_RefreshProgress()

		for _, instance in batch do
			instance:Destroy()
		end
	end
end

function Preloader:_LoadImages()
	local imagesPath = config.paths.imagesPath
	if not config.loadImages or not imagesPath then
		return
	end

	local imageIds: { string } = {}
	collectImageIds((require :: any)(imagesPath), imageIds, {})

	self:_PreloadAssets("images", imageIds, function(assetId: string): Instance
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Image = assetId
		return imageLabel
	end)
end

function Preloader:_LoadSounds()
	local soundsPath = config.paths.soundsPath
	if not config.loadSounds or not soundsPath then
		return
	end

	local soundIds: { string } = {}
	collectSoundIds((require :: any)(soundsPath), soundIds, {})

	self:_PreloadAssets("sounds", soundIds, function(assetId: string): Instance
		local sound = Instance.new("Sound")
		sound.SoundId = assetId
		return sound
	end)
end

--|| Public ||--

-- Merges `options` over the defaults. Call before :PreloadContent().
function Preloader:Configure(options: { [string]: any })
	local newConfig: { [string]: any } = table.clone(DEFAULT_CONFIG) :: any
	for key, value in options do
		if key ~= "paths" then
			newConfig[key] = value
		end
	end

	newConfig.paths = table.clone(options.paths or {})

	config = newConfig :: any
end

function Preloader:UpdateProgressBar(percent: number, text: string)
	if not config.showLoadingScreen then
		return
	end

	if fillFrame then
		fillFrame.Size = UDim2.fromScale(math.clamp(percent, 0, 1), 1)
	end
	if loadingText then
		loadingText.Text = text
	end
end

-- Ends the loading screen now. Remaining assets keep preloading in the background.
function Preloader:Skip()
	if not config.skipEnabled or isSkipped or hasEnded then
		return
	end

	isSkipped = true
	self:EndPreload()
end

function Preloader:IsSkipped(): boolean
	return isSkipped
end

function Preloader:DestroyLoadingScreen()
	if loadingUI then
		loadingUI:Destroy()
		loadingUI = nil
	end
end

-- Restores UI and controls, then fires EndPreloaderSignal. Safe to call more than once.
function Preloader:EndPreload()
	if hasEnded then
		return
	end
	hasEnded = true

	if config.showLoadingScreen then
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
		-- This base doesn't use the default backpack; a game with Tools can remove this line
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)

		if touchControlFrame then
			touchControlFrame.Visible = true
		end

		if not config.keepLoadingScreen then
			self:DestroyLoadingScreen()
		end

		unfreezePlayer()
	end

	task.defer(function()
		Preloader.EndPreloaderSignal:Fire(true)
	end)
end

-- Runs the whole loading sequence. Yields until the loading screen ends (or is skipped).
function Preloader:PreloadContent()
	if hasStarted then
		warn("[Preloader] PreloadContent was already called")
		return
	end
	hasStarted = true

	self:_ShowLoadingScreen()
	task.wait(config.initialDelay)

	if config.skipEnabled then
		task.delay(SKIP_BUTTON_DELAY, function()
			if not hasEnded then
				Preloader.ShowSkipButtonSignal:Fire(true)
			end
		end)
	end

	-- Controllers must all be required before they start, so this step blocks.
	self:_LoadControllers()
	Preloader.ControllersLoadedSignal:Fire(true)

	local assetsLoaded = false
	task.spawn(function()
		self:_LoadImages()
		self:_LoadSounds()
		assetsLoaded = true
	end)

	while not assetsLoaded and not isSkipped do
		task.wait(SKIP_POLL_INTERVAL)
	end

	if isSkipped then
		return
	end

	self:UpdateProgressBar(1, if config.keepLoadingScreen then KEEP_SCREEN_MESSAGE else FINAL_MESSAGE)
	task.wait(config.finalDelay)
	self:EndPreload()
end

return Preloader
