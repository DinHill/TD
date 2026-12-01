--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Mounts the React UI into the player's PlayerGui.
]=]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)

local App = require(script.App)

local UI = {}

function UI.mount()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local root = ReactRoblox.createRoot(Instance.new("Folder"))
	root:render(ReactRoblox.createPortal({ GameUI = React.createElement(App) }, playerGui))
	return root
end

return UI
