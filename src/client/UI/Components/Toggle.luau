--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Labeled on/off switch (mouse, touch and gamepad).

		React.createElement(Toggle, {
			Label = "Low graphics",
			Value = false,
			Size = UDim2.fromScale(1, 0.2),
			OnChanged = function(value) ... end,
		})

	Like Button, it plays its click through SoundController.
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local ReactSpring = require(ReplicatedStorage.Packages.ReactSpring)

local SoundController = require(script.Parent.Parent.Parent.Controllers.SoundController)
local Theme = require(script.Parent.Parent.Theme)

export type Props = {
	Label: string,
	Value: boolean,
	OnChanged: (value: boolean) -> (),
	Size: UDim2?,
	LayoutOrder: number?,
}

local DEFAULT_SIZE = UDim2.fromScale(1, 0.2)
-- Switch width / height, and the knob's gap to the switch edge (fraction of switch width)
local SWITCH_ASPECT = 1.8
local KNOB_MARGIN = 0.07

local function Toggle(props: Props)
	local styles = ReactSpring.useSpring({
		alpha = if props.Value then 1 else 0,
		config = { tension = 350, friction = 26 },
	}, { props.Value })

	return React.createElement("Frame", {
		Size = props.Size or DEFAULT_SIZE,
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
	}, {
		Label = React.createElement("TextLabel", {
			Text = props.Label,
			Size = UDim2.fromScale(0.7, 0.8),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			BackgroundTransparency = 1,
			FontFace = Theme.FontRegular,
			TextColor3 = Theme.Colors.Text,
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, {
			TextSize = React.createElement("UITextSizeConstraint", {
				MinTextSize = Theme.TextSize.Min,
				MaxTextSize = Theme.TextSize.Body,
			}),
		}),

		Switch = React.createElement("TextButton", {
			Text = "",
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromScale(1, 0.85),
			BackgroundColor3 = styles.alpha:map(function(alpha: number)
				return Theme.Colors.Off:Lerp(Theme.Colors.Accent, alpha)
			end),
			[React.Event.Activated] = function()
				SoundController:Play("UI_Click")
				props.OnChanged(not props.Value)
			end,
		}, {
			AspectRatio = React.createElement("UIAspectRatioConstraint", {
				AspectRatio = SWITCH_ASPECT,
				DominantAxis = Enum.DominantAxis.Height,
			}),
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			-- Slides from the left edge (off) to the right edge (on); the anchor moves with it so
			-- the gap to each edge stays KNOB_MARGIN.
			Knob = React.createElement("Frame", {
				AnchorPoint = styles.alpha:map(function(alpha: number)
					return Vector2.new(alpha, 0.5)
				end),
				Position = styles.alpha:map(function(alpha: number)
					return UDim2.fromScale(KNOB_MARGIN + (1 - 2 * KNOB_MARGIN) * alpha, 0.5)
				end),
				Size = UDim2.fromScale(1, 0.75),
				BackgroundColor3 = Theme.Colors.Text,
			}, {
				AspectRatio = React.createElement("UIAspectRatioConstraint", {
					AspectRatio = 1,
					DominantAxis = Enum.DominantAxis.Height,
				}),
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			}),
		}),
	})
end

return Toggle
