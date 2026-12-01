--!strict

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Input = require(ReplicatedStorage.Packages.Input)
local LocalSound = require(ReplicatedStorage.Utils.LocalSound)
local NumberFormat = require(ReplicatedStorage.Utils.NumberFormat)
local Packets = require(ReplicatedStorage.Packets)
local RockBreakConfig = require(ReplicatedStorage.Config.RockBreakConfig)
local Trove = require(ReplicatedStorage.Packages.Trove)
local Typography = require(ReplicatedStorage.Utils.Typography)
local Types = require(script.Parent.Parent.Types)

type LiveRock = {
	Button: ImageButton,
	Scale: UIScale,
	IsBroken: boolean,
	Trove: typeof(Trove.new()),
}

local RockBreak = {}

local FIVE_STYLE = "Gold"
local BASE_STYLE = "Chrome"
local BASE_STROKE_PIXELS = 3
local REFERENCE_SHORT_SIDE = 1080

local function tween(
	instance: Instance,
	seconds: number,
	style: Enum.EasingStyle,
	direction: Enum.EasingDirection,
	goal: { [string]: any }
): Tween
	local created = TweenService:Create(instance, TweenInfo.new(seconds, style, direction), goal)
	created:Play()
	return created
end

function RockBreak.new(_context: Types.Context, gui: ScreenGui): Types.Screen
	local trove = Trove.new()
	local field = gui:FindFirstChild("Field") :: Frame?
	local templates = gui:FindFirstChild("Templates")
	local rockTemplate = templates and templates:FindFirstChild("Rock") :: ImageButton?
	local shardTemplate = templates and templates:FindFirstChild("Shard") :: Frame?
	local gainTemplate = templates and templates:FindFirstChild("Gain") :: TextLabel?
	if not field or not rockTemplate or not shardTemplate or not gainTemplate then
		warn("[RockBreak] needs Field, Templates.Rock, Templates.Shard and Templates.Gain")
	end

	local isOpen = false
	local isGamepad = false
	local rocks: { [number]: LiveRock } = {}
	local positions: { [number]: UDim2 } = {}

	local function shortSide(): number
		local size = gui.AbsoluteSize
		return math.max(math.min(size.X, size.Y), 1)
	end

	local function oldestLive(): ImageButton?
		local bestId: number? = nil
		for id, rock in rocks do
			if not rock.IsBroken and (bestId == nil or id < bestId) then
				bestId = id
			end
		end
		return if bestId then rocks[bestId].Button else nil
	end

	local function isOurs(object: GuiObject?): boolean
		return object ~= nil and field ~= nil and object:IsDescendantOf(field)
	end

	local function refreshSelection()
		if not isGamepad or not isOpen then
			return
		end
		local selected = GuiService.SelectedObject
		if selected and not isOurs(selected) then
			return
		end
		if selected then
			for _, rock in rocks do
				if rock.Button == selected and not rock.IsBroken then
					return
				end
			end
		end
		GuiService.SelectedObject = oldestLive()
	end

	local function removeRock(id: number)
		local rock = rocks[id]
		if not rock then
			return
		end
		rocks[id] = nil
		rock.Trove:Destroy()
		refreshSelection()
	end

	local function burst(position: UDim2, color: Color3)
		if not field or not shardTemplate then
			return
		end
		local side = shortSide()
		local shardSize = RockBreakConfig.ShardSizeShortSide * side
		local travel = RockBreakConfig.ShardSpeedShortSide * side * RockBreakConfig.ShardSeconds
		for index = 1, RockBreakConfig.ShardCount do
			local shard = shardTemplate:Clone()
			shard.BackgroundColor3 = color
			shard.Size = UDim2.fromOffset(shardSize, shardSize)
			shard.Position = position
			shard.Rotation = math.random(0, 90)
			shard.Visible = true
			shard.Parent = field
			local angle = (index / RockBreakConfig.ShardCount + math.random() * 0.15) * math.pi * 2
			local goal = position + UDim2.fromOffset(math.cos(angle) * travel, math.sin(angle) * travel)
			tween(shard, RockBreakConfig.ShardSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
				Position = goal,
				Rotation = shard.Rotation + 180,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(shardSize * 0.4, shardSize * 0.4),
			})
			task.delay(RockBreakConfig.ShardSeconds, shard.Destroy, shard)
		end
	end

	local function showGain(id: number, gain: number)
		local position = positions[id]
		positions[id] = nil
		if not position or gain <= 0 or not field or not gainTemplate or not isOpen then
			return
		end
		local label = gainTemplate:Clone()
		label.Text = `+{NumberFormat.Compact(gain)}`
		label.Position = position
		label.Visible = true
		label.Parent = field
		local rise = RockBreakConfig.GainRiseShortSide * shortSide()
		tween(label, RockBreakConfig.GainSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
			Position = position - UDim2.fromOffset(0, rise),
			TextTransparency = 1,
		})
		local stroke = label:FindFirstChildOfClass("UIStroke")
		if stroke then
			tween(
				stroke,
				RockBreakConfig.GainSeconds,
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.In,
				{ Transparency = 1 }
			)
		end
		task.delay(RockBreakConfig.GainSeconds, label.Destroy, label)
	end

	local function breakRock(id: number)
		local rock = rocks[id]
		if not rock or rock.IsBroken then
			return
		end
		rock.IsBroken = true
		local kind = RockBreakConfig.Kinds[rock.Button:GetAttribute("Kind") :: number]
		Packets.TrainingRockTap:Fire(id)
		positions[id] = rock.Button.Position
		LocalSound.Play(RockBreakConfig.BreakSound)
		rock.Button.Active = false
		rock.Button.Selectable = false
		refreshSelection()
		local squash = tween(
			rock.Scale,
			RockBreakConfig.SquashSeconds,
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.Out,
			{ Scale = 0.8 }
		)
		rock.Trove:Connect(squash.Completed, function()
			burst(rock.Button.Position, if kind then kind.ShardColor else Color3.new(0.6, 0.6, 0.6))
			tween(
				rock.Scale,
				RockBreakConfig.PopSeconds,
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.Out,
				{ Scale = RockBreakConfig.PopScale }
			)
			tween(
				rock.Button,
				RockBreakConfig.PopSeconds,
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.Out,
				{ ImageTransparency = 1 }
			)
			local label = rock.Button:FindFirstChild("Multiplier")
			if label and label:IsA("TextLabel") then
				label.Visible = false
			end
			task.delay(RockBreakConfig.PopSeconds, removeRock, id)
		end)
	end

	local function spawnRock(id: number, kindIndex: number, x: number, y: number)
		local kind = RockBreakConfig.Kinds[kindIndex]
		if not isOpen or not kind or not field or not rockTemplate then
			return
		end
		removeRock(id)
		local side = shortSide()
		local button = rockTemplate:Clone()
		button.Image = kind.Image
		button.ImageColor3 = kind.Tint
		button.Size = UDim2.fromOffset(kind.SizeShortSide * side, kind.SizeShortSide * side)
		button.Position = UDim2.fromScale(x, y)
		button:SetAttribute("Kind", kindIndex)
		local scale = button:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
		scale.Scale = 0
		scale.Parent = button
		local label = button:FindFirstChild("Multiplier")
		if label and label:IsA("TextLabel") then
			label.Text = string.format(RockBreakConfig.MultiplierFormat, kind.Multiplier)
			Typography.ApplyTextStyle(label, if kind.Multiplier >= 5 then FIVE_STYLE else BASE_STYLE)
			local stroke = label:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Thickness = math.max(1, BASE_STROKE_PIXELS * side / REFERENCE_SHORT_SIDE)
			end
		end
		local sparkle = button:FindFirstChild("Sparkle")
		if sparkle and sparkle:IsA("GuiObject") then
			sparkle.Visible = kind.Sparkles
		end
		local rockTrove = Trove.new()
		rockTrove:Add(button)
		local rock: LiveRock = { Button = button, Scale = scale, IsBroken = false, Trove = rockTrove }
		rocks[id] = rock
		rockTrove:Connect(button.Activated, function()
			breakRock(id)
		end)
		if kind.Sparkles and sparkle and sparkle:IsA("GuiObject") then
			rockTrove:Connect(RunService.RenderStepped, function(deltaTime: number)
				sparkle.Rotation += RockBreakConfig.SparkleSpinDegreesPerSecond * deltaTime
			end)
		end
		button.Visible = true
		button.Parent = field
		LocalSound.Play(RockBreakConfig.AppearSound)
		tween(
			scale,
			RockBreakConfig.AppearSeconds,
			Enum.EasingStyle.Back,
			Enum.EasingDirection.Out,
			{ Scale = 1 }
		)
		task.delay(kind.LifetimeSeconds, function()
			local current = rocks[id]
			if current ~= rock or rock.IsBroken then
				return
			end
			rock.IsBroken = true
			button.Active = false
			button.Selectable = false
			refreshSelection()
			tween(
				scale,
				RockBreakConfig.VanishSeconds,
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.In,
				{ Scale = 0 }
			)
			task.delay(RockBreakConfig.VanishSeconds, removeRock, id)
		end)
		refreshSelection()
	end

	local function clearAll()
		for id in rocks do
			removeRock(id)
		end
		table.clear(positions)
		if isOurs(GuiService.SelectedObject) then
			GuiService.SelectedObject = nil
		end
	end

	trove:Add(Input.PreferredInput.observe(function(preferred: Enum.PreferredInput)
		isGamepad = preferred == Enum.PreferredInput.Gamepad
		if isGamepad then
			refreshSelection()
		elseif isOurs(GuiService.SelectedObject) then
			GuiService.SelectedObject = nil
		end
		return nil
	end))
	trove:Add(
		Packets.TrainingRockSpawn.OnClientEvent:Connect(
			function(id: number, kind: number, x: number, y: number)
				spawnRock(id, kind, x, y)
			end
		)
	)
	trove:Add(Packets.TrainingRockGain.OnClientEvent:Connect(function(id: number, gain: number)
		showGain(id, gain)
	end))

	gui.Enabled = false

	return {
		Modal = false,
		StartsOpen = false,
		Open = function(_self: Types.Screen)
			isOpen = true
			gui.Enabled = true
		end,
		Close = function(_self: Types.Screen)
			isOpen = false
			gui.Enabled = false
			clearAll()
		end,
		Destroy = function(_self: Types.Screen)
			clearAll()
			trove:Destroy()
		end,
	}
end

return RockBreak
