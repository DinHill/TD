--!strict
--[=[
	Owner: ItsnotHiu
	Version: 1.0.0
	Contact owner if any question, concern or feedback

	Labeled slider from 0 to 1. Drag with mouse or touch; with a gamepad, select the track and use
	the D-pad (or arrow keys) left/right.

		React.createElement(Slider, {
			Label = "Music",
			Value = 0.5,
			Size = UDim2.fromScale(1, 0.3),
			OnChanged = function(value) ... end,
		})
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local React = require(ReplicatedStorage.Packages.React)

local Theme = require(script.Parent.Parent.Theme)

export type Props = {
	Label: string,
	Value: number,
	OnChanged: (value: number) -> (),
	Size: UDim2?,
	LayoutOrder: number?,
}

local DEFAULT_SIZE = UDim2.fromScale(1, 0.3)
-- How much one D-pad / arrow key press moves the value
local STEP = 0.05

local function isPointerDown(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isPointerMove(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

local function getStepDirection(keyCode: Enum.KeyCode): number
	if keyCode == Enum.KeyCode.DPadLeft or keyCode == Enum.KeyCode.Left then
		return -1
	elseif keyCode == Enum.KeyCode.DPadRight or keyCode == Enum.KeyCode.Right then
		return 1
	end
	return 0
end

local function roundValue(value: number): number
	return math.round(math.clamp(value, 0, 1) * 100) / 100
end

local function Slider(props: Props)
	local trackRef = React.useRef(nil :: TextButton?)
	local onChangedRef = React.useRef(props.OnChanged)
	onChangedRef.current = props.OnChanged
	local valueRef = React.useRef(props.Value)
	valueRef.current = props.Value

	local dragging, setDragging = React.useState(false)
	local selected, setSelected = React.useState(false)

	local updateFromX = React.useCallback(function(x: number)
		local track = trackRef.current
		if track == nil then
			return
		end
		local alpha = (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
		onChangedRef.current(roundValue(alpha))
	end, {})

	-- Keep gamepad selection on the track for left/right, so those presses change the value
	React.useEffect(function()
		local track = trackRef.current
		if track then
			track.NextSelectionLeft = track
			track.NextSelectionRight = track
		end
		return nil
	end, {})

	-- While dragging, follow the pointer anywhere on screen until it is released
	React.useEffect(function(): (() -> ())?
		if not dragging then
			return nil
		end
		local moved = UserInputService.InputChanged:Connect(function(input)
			if isPointerMove(input) then
				updateFromX(input.Position.X)
			end
		end)
		local ended = UserInputService.InputEnded:Connect(function(input)
			if isPointerDown(input) then
				setDragging(false)
			end
		end)
		return function()
			moved:Disconnect()
			ended:Disconnect()
		end
	end, { dragging })

	-- While selected (gamepad / keyboard navigation), step the value
	React.useEffect(function(): (() -> ())?
		if not selected then
			return nil
		end
		local stepped = UserInputService.InputBegan:Connect(function(input)
			local direction = getStepDirection(input.KeyCode)
			if direction ~= 0 then
				onChangedRef.current(roundValue(valueRef.current + direction * STEP))
			end
		end)
		return function()
			stepped:Disconnect()
		end
	end, { selected })

	local value = math.clamp(props.Value, 0, 1)

	return React.createElement("Frame", {
		Size = props.Size or DEFAULT_SIZE,
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
	}, {
		Label = React.createElement("TextLabel", {
			Text = `{props.Label}: {math.round(value * 100)}%`,
			Size = UDim2.fromScale(1, 0.45),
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

		Track = React.createElement("TextButton", {
			ref = trackRef,
			Text = "",
			AutoButtonColor = false,
			Position = UDim2.fromScale(0, 0.65),
			Size = UDim2.fromScale(1, 0.2),
			BackgroundColor3 = if selected then Theme.Colors.SurfaceHover else Theme.Colors.Off,
			[React.Event.InputBegan] = function(_: TextButton, input: InputObject)
				if isPointerDown(input) then
					setDragging(true)
					updateFromX(input.Position.X)
				end
			end,
			[React.Event.SelectionGained] = function()
				setSelected(true)
			end,
			[React.Event.SelectionLost] = function()
				setSelected(false)
			end,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			Fill = React.createElement("Frame", {
				Size = UDim2.fromScale(value, 1),
				BackgroundColor3 = Theme.Colors.Accent,
			}, {
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			}),
			Knob = React.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(value, 0.5),
				Size = UDim2.fromScale(1, 1.8),
				BackgroundColor3 = Theme.Colors.Text,
				ZIndex = 2,
			}, {
				-- Square knob sized from the track height (the width scale is ignored)
				AspectRatio = React.createElement("UIAspectRatioConstraint", {
					AspectRatio = 1,
					DominantAxis = Enum.DominantAxis.Height,
				}),
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			}),
		}),
	})
end

return Slider
