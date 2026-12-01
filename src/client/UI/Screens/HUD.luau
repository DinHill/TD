--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Always-visible game HUD: coins counter and a settings button.
	Positions are relative to the safe area set on the ScreenGui in App.
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

local Number = require(ReplicatedStorage.Shared.Utils.Number)
local SettingsController = require(script.Parent.Parent.Parent.Controllers.SettingsController)
local State = require(script.Parent.Parent.Parent.State)
local Theme = require(script.Parent.Parent.Theme)
local Button = require(script.Parent.Parent.Components.Button)

-- Reads its own atom, so a coin change re-renders only this label
local function CoinsLabel()
	local coins = ReactCharm.useAtom(function()
		local data = State.playerData()
		return if data then data.Coins else 0
	end)

	return React.createElement("TextLabel", {
		Text = `Coins: {Number.abbreviate(coins)}`,
		Position = UDim2.fromScale(0.01, 0.02),
		Size = UDim2.fromScale(0.16, 0.07),
		BackgroundColor3 = Theme.Colors.Background,
		BackgroundTransparency = Theme.HudTransparency,
		FontFace = Theme.Font,
		TextColor3 = Theme.Colors.Text,
		TextScaled = true,
	}, {
		AspectRatio = React.createElement("UIAspectRatioConstraint", { AspectRatio = 4 }),
		Corner = React.createElement("UICorner", { CornerRadius = Theme.CornerRadius }),
		Padding = React.createElement("UIPadding", {
			PaddingTop = Theme.Padding,
			PaddingBottom = Theme.Padding,
			PaddingLeft = Theme.Padding,
			PaddingRight = Theme.Padding,
		}),
		TextSize = React.createElement("UITextSizeConstraint", {
			MinTextSize = Theme.TextSize.Min,
			MaxTextSize = Theme.TextSize.Button,
		}),
	})
end

local function HUD()
	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, {
		Coins = React.createElement(CoinsLabel),

		SettingsButton = React.createElement(Button, {
			Text = "Settings",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.fromScale(0.99, 0.98),
			Size = UDim2.fromScale(0.12, 0.08),
			AspectRatio = 3.2,
			OnActivated = function()
				SettingsController:ToggleMenu()
			end,
		}),
	})
end

return HUD
