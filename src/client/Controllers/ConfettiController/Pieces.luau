--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ConfettiConfig = require(ReplicatedStorage.Config.ConfettiConfig)

export type Piece = {
	Frame: Frame,
	Position: Vector2,
	Velocity: Vector2,
	Width: number,
	Height: number,
	Color: Color3,
	BackColor: Color3,
	Rotation: number,
	Spin: number,
	FlipSpeed: number,
	SwaySpeed: number,
	Phase: number,
	Age: number,
	Life: number,
	Delay: number,
}

local Pieces = {}

local random = Random.new()

local function between(range: NumberRange): number
	return random:NextNumber(range.Min, range.Max)
end

function Pieces.Make(
	frame: Frame,
	kind: ConfettiConfig.Kind,
	cannon: ConfettiConfig.Cannon,
	aspect: number,
	pixelScale: number
): Piece
	local angle = math.rad(cannon.AngleDegrees + random:NextNumber(-0.5, 0.5) * cannon.SpreadDegrees)
	local speed = if cannon.Speed
		then between(cannon.Speed)
		else random:NextNumber(kind.SpeedMin, kind.SpeedMax)
	local span = cannon.Span or Vector2.zero
	local start = cannon.Anchor
		+ Vector2.new(random:NextNumber(-0.5, 0.5) * span.X, random:NextNumber(-0.5, 0.5) * span.Y)
	local color = ConfettiConfig.Colors[random:NextInteger(1, #ConfettiConfig.Colors)]
	return {
		Frame = frame,
		Position = Vector2.new(start.X * aspect, start.Y),
		Velocity = Vector2.new(math.cos(angle), -math.sin(angle)) * speed,
		Width = between(ConfettiConfig.WidthPixels) * pixelScale,
		Height = between(ConfettiConfig.HeightPixels) * pixelScale,
		Color = color,
		BackColor = color:Lerp(Color3.new(0, 0, 0), 0.25),
		Rotation = random:NextNumber(0, 360),
		Spin = between(ConfettiConfig.SpinDegreesPerSecond),
		FlipSpeed = between(ConfettiConfig.FlipSpeed),
		SwaySpeed = between(ConfettiConfig.SwaySpeed),
		Phase = random:NextNumber(0, math.pi * 2),
		Age = 0,
		Life = kind.Seconds * random:NextNumber(0.75, 1),
		Delay = random:NextNumber(0, cannon.DelaySeconds or ConfettiConfig.LaunchJitterSeconds),
	}
end

function Pieces.Step(piece: Piece, dt: number, screenHeight: number): boolean
	if piece.Delay > 0 then
		piece.Delay -= dt
		piece.Frame.Visible = false
		return true
	end
	piece.Age += dt
	if piece.Age >= piece.Life then
		return false
	end
	local velocity = piece.Velocity
	local vx = velocity.X * math.max(0, 1 - ConfettiConfig.Drag * dt)
	local vy = velocity.Y + ConfettiConfig.Gravity * dt
	if vy > ConfettiConfig.FallSpeed then
		vy = ConfettiConfig.FallSpeed
			+ (vy - ConfettiConfig.FallSpeed) * math.max(0, 1 - ConfettiConfig.Drag * 2 * dt)
	end
	piece.Velocity = Vector2.new(vx, vy)
	local sway = 0
	if vy > 0 then
		sway = math.cos(piece.Age * piece.SwaySpeed + piece.Phase)
			* ConfettiConfig.SwayStrength
			* piece.SwaySpeed
	end
	piece.Position += Vector2.new(vx + sway, vy) * dt
	if piece.Position.Y > 1.1 then
		return false
	end
	piece.Rotation += piece.Spin * dt
	local flip = math.cos(piece.Age * piece.FlipSpeed + piece.Phase)
	local frame = piece.Frame
	frame.Visible = true
	frame.Position = UDim2.fromOffset(piece.Position.X * screenHeight, piece.Position.Y * screenHeight)
	frame.Size = UDim2.fromOffset(piece.Width * math.max(0.15, math.abs(flip)), piece.Height)
	frame.Rotation = piece.Rotation
	frame.BackgroundColor3 = if flip >= 0 then piece.Color else piece.BackColor
	local fadeStart = piece.Life * (1 - ConfettiConfig.FadeFraction)
	frame.BackgroundTransparency = if piece.Age > fadeStart
		then (piece.Age - fadeStart) / (piece.Life - fadeStart)
		else 0
	return true
end

return Pieces
