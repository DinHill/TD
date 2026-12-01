--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Client entry point.
	  1. The Preloader shows the loading screen and requires every controller (with progress).
	  2. Every module in Controllers whose name ends with "Controller" gets :Init() (one after another),
	     then :Start() (in parallel) - same rules as server services.
	  3. The UI is mounted while images and sounds finish preloading behind the loading screen.

	To add a controller: create Controllers/MyController.luau returning a table with optional Init/Start.
]=]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Loader = require(ReplicatedStorage.Packages.Loader)

local Preloader = require(script.Modules.Preloader)
local UI = require(script.UI)

-- Gamepad navigation for menus
GuiService.AutoSelectGuiEnabled = true
GuiService.GuiNavigationEnabled = true

-- Landscape on phones and tablets
if UserInputService.TouchEnabled then
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui
	playerGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeRight
end

local function startControllers()
	local controllers = Loader.LoadChildren(script.Controllers, Loader.MatchesName("Controller$"))

	for name, controller in controllers do
		if type(controller.Init) == "function" then
			local ok, err = pcall(controller.Init, controller)
			if not ok then
				warn(`[Client] {name}:Init() failed:`, err)
			end
		end
	end

	Loader.SpawnAll(controllers, "Start")
	UI.mount()
end

Preloader:Configure({
	showLoadingScreen = true,
	loadControllers = true,
	loadImages = true,
	loadSounds = true,
	initialDelay = 0,
	finalDelay = 1,
	skipEnabled = false,
	batchSize = 200,
	keepLoadingScreen = false,
	paths = {
		controllersPath = script.Controllers,
		imagesPath = ReplicatedStorage.Shared.Data.Images,
		soundsPath = ReplicatedStorage.Shared.Data.Sounds,
	},
})

Preloader.ControllersLoadedSignal:Connect(startControllers)

Preloader:PreloadContent()
