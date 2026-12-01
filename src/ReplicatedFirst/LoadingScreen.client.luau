--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Shows the loading screen as early as possible (ReplicatedFirst runs before anything else).
	The Preloader (client/Modules/Preloader) fills the bar, updates the status text and removes it.
	The Preloader finds the parts by name: LoadingUI > Background > Bar > Fill, and Background > Status.

	The UI Theme isn't replicated yet when this runs, so the colors are local copies of it.
]=]

local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")

local BACKGROUND_COLOR = Color3.fromRGB(16, 17, 22)
local BAR_COLOR = Color3.fromRGB(45, 48, 58)
local FILL_COLOR = Color3.fromRGB(240, 242, 247)
local TEXT_COLOR = Color3.fromRGB(160, 166, 180)
local MIN_TEXT_SIZE = 10
local MAX_TEXT_SIZE = 22

ReplicatedFirst:RemoveDefaultLoadingScreen()

local loadingUI = Instance.new("ScreenGui")
loadingUI.Name = "LoadingUI"
loadingUI.DisplayOrder = 100
-- Cover the whole screen, top bar and notches included
loadingUI.ScreenInsets = Enum.ScreenInsets.None
loadingUI.ResetOnSpawn = false -- must survive the character spawning while loading

local background = Instance.new("Frame")
background.Name = "Background"
background.Size = UDim2.fromScale(1, 1)
background.BackgroundColor3 = BACKGROUND_COLOR
background.BorderSizePixel = 0
background.Parent = loadingUI

local bar = Instance.new("Frame")
bar.Name = "Bar"
bar.AnchorPoint = Vector2.new(0.5, 0.5)
bar.Position = UDim2.fromScale(0.5, 0.8)
bar.Size = UDim2.fromScale(0.4, 0.015)
bar.BackgroundColor3 = BAR_COLOR
bar.BorderSizePixel = 0
bar.Parent = background

local barSizeLimit = Instance.new("UISizeConstraint")
barSizeLimit.MinSize = Vector2.new(0, 6)
barSizeLimit.Parent = bar

local barCorner = Instance.new("UICorner")
barCorner.CornerRadius = UDim.new(1, 0)
barCorner.Parent = bar

local fill = Instance.new("Frame")
fill.Name = "Fill"
fill.Size = UDim2.fromScale(0, 1)
fill.BackgroundColor3 = FILL_COLOR
fill.BorderSizePixel = 0
fill.Parent = bar

local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(1, 0)
fillCorner.Parent = fill

local status = Instance.new("TextLabel")
status.Name = "Status"
status.AnchorPoint = Vector2.new(0.5, 0)
status.Position = UDim2.fromScale(0.5, 0.83)
status.Size = UDim2.fromScale(0.6, 0.04)
status.BackgroundTransparency = 1
status.FontFace = Font.fromEnum(Enum.Font.GothamBold)
status.Text = "Loading..."
status.TextColor3 = TEXT_COLOR
status.TextScaled = true
status.Parent = background

local statusTextSize = Instance.new("UITextSizeConstraint")
statusTextSize.MinTextSize = MIN_TEXT_SIZE
statusTextSize.MaxTextSize = MAX_TEXT_SIZE
statusTextSize.Parent = status

loadingUI.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
