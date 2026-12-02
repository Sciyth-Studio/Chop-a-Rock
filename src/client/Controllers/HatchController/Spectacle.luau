--!strict

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local AssetRegistry = require(ReplicatedStorage.AssetRegistry)
local FallEffects = require(ReplicatedStorage.Utils.FallEffects)
local LocalSound = require(ReplicatedStorage.Utils.LocalSound)
local LowGraphics = require(ReplicatedStorage.Utils.LowGraphics)
local RarityConfig = require(ReplicatedStorage.Config.RarityConfig)
local RarityRibbon = require(ReplicatedStorage.Utils.RarityRibbon)
local RevealTierConfig = require(ReplicatedStorage.Config.RevealTierConfig)
local Trove = require(ReplicatedStorage.Packages.Trove)
local Typography = require(ReplicatedStorage.Utils.Typography)
local VFXEmit = require(ReplicatedStorage.VFX.Emit) :: any

export type Stage = {
	Tier: RevealTierConfig.Tier,
	Rarity: string,
	Trove: any,
	IsLead: boolean,
	Light: PointLight?,
	Dim: ColorCorrectionEffect?,
	Duck: EqualizerSoundEffect?,
	PushedFov: number?,
	BaseFov: number?,
	FovTween: Tween?,
}

local Spectacle = {}

local leadStage: Stage? = nil
local styledCards: { [Instance]: boolean } = {}

local function tween(
	instance: Instance,
	seconds: number,
	goal: { [string]: any },
	style: Enum.EasingStyle?
): Tween
	local created = TweenService:Create(
		instance,
		TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		goal
	)
	created:Play()
	return created
end

local function playSound(key: string)
	local asset = AssetRegistry.get(key)
	if not asset:IsA("Sound") or asset.SoundId == "" then
		asset:Destroy()
		return
	end
	LocalSound.PlayInstance(asset)
	task.delay(5, function()
		if asset.Parent then
			asset:Destroy()
		end
	end)
end

local function colorOf(stage: Stage): ColorSequence
	if stage.Tier.IsRainbow then
		return RarityConfig.Rainbow
	end
	local rarity = RarityConfig.Rarities[stage.Rarity]
	return ColorSequence.new(if rarity then rarity.Color else Color3.new(1, 1, 1))
end

local function scaleSequence(sequence: NumberSequence, scale: number): NumberSequence
	local points = {}
	for _, point in sequence.Keypoints do
		table.insert(
			points,
			NumberSequenceKeypoint.new(point.Time, point.Value * scale, point.Envelope * scale)
		)
	end
	return NumberSequence.new(points)
end

local function prepare(key: string, stage: Stage, sizeScale: number): Instance?
	local asset = AssetRegistry.get(key)
	if not asset:IsA("Model") then
		asset:Destroy()
		return nil
	end
	local color = colorOf(stage)
	local emitScale = LowGraphics.EmitScale()
	for _, descendant in asset:GetDescendants() do
		if descendant:IsA("ParticleEmitter") then
			if descendant:GetAttribute(RevealTierConfig.TintAttribute) ~= true then
				descendant.Color = color
			end
			if sizeScale ~= 1 then
				descendant.Size = scaleSequence(descendant.Size, sizeScale)
			end
			local count = descendant:GetAttribute("EmitCount")
			if type(count) == "number" and emitScale < 1 then
				descendant:SetAttribute("EmitCount", math.max(1, math.round(count * emitScale)))
			end
		end
	end
	return asset
end

local function playEffect(key: string, stage: Stage, cframe: CFrame, sizeScale: number)
	local asset = prepare(key, stage, sizeScale)
	if not asset then
		return
	end
	VFXEmit.play(asset, cframe)
	asset:Destroy()
end

local function showCard(stage: Stage, petName: string)
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gui = if playerGui then playerGui:FindFirstChild(RevealTierConfig.CardGuiName) else nil
	if not gui or not gui:IsA("ScreenGui") then
		return
	end
	local card = gui:FindFirstChild("Card")
	local scale = if card then card:FindFirstChildWhichIsA("UIScale") else nil
	local rarityLabel = if card then card:FindFirstChild("Rarity", true) else nil
	local nameLabel = if card then card:FindFirstChild("PetName", true) else nil
	local rarity = RarityConfig.Rarities[stage.Rarity]
	if not card or not scale or not rarity then
		return
	end
	if not styledCards[gui] then
		styledCards[gui] = true
		Typography.Apply(gui)
	end
	if rarityLabel and rarityLabel:IsA("TextLabel") then
		rarityLabel.Text = string.format(RevealTierConfig.CardFormat, rarity.DisplayName)
		local gradient = rarityLabel:FindFirstChildWhichIsA("UIGradient")
		if gradient then
			gradient.Color = RarityRibbon.Colors(stage.Rarity)
			gradient.Rotation = if rarity.RainbowLabel then 0 else 90
		end
		local stroke = rarityLabel:FindFirstChildWhichIsA("UIStroke")
		if stroke then
			stroke.Color = rarity.Color:Lerp(Color3.new(0, 0, 0), RarityConfig.RibbonDarken)
		end
	end
	if nameLabel and nameLabel:IsA("TextLabel") then
		nameLabel.Text = petName
	end
	scale.Scale = 0
	gui.Enabled = true
	tween(scale, RevealTierConfig.CardPopSeconds, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(RevealTierConfig.CardPopSeconds + RevealTierConfig.CardHoldSeconds, function()
		local hide = tween(scale, RevealTierConfig.CardHideSeconds, { Scale = 0 })
		hide.Completed:Once(function()
			if scale.Scale <= 0.01 then
				gui.Enabled = false
			end
		end)
	end)
end

function Spectacle.TierOf(rarity: string): RevealTierConfig.Tier?
	return RevealTierConfig.Tiers[rarity]
end

function Spectacle.ExtraSwaps(tier: RevealTierConfig.Tier?, alpha: number, shuffleSeconds: number): number
	if not tier or tier.TeaseSeconds <= 0 or shuffleSeconds <= 0 then
		return 0
	end
	local teaseFrom = 1 - math.min(1, tier.TeaseSeconds / shuffleSeconds)
	if alpha <= teaseFrom then
		return 0
	end
	local teaseAlpha = (alpha - teaseFrom) / (1 - teaseFrom)
	return math.floor(tier.TeaseExtraSwaps * teaseAlpha * teaseAlpha)
end

function Spectacle.New(rarity: string): Stage?
	local tier = RevealTierConfig.Tiers[rarity]
	if not tier then
		return nil
	end
	local stage: Stage = {
		Tier = tier,
		Rarity = rarity,
		Trove = Trove.new(),
		IsLead = false,
		Light = nil,
		Dim = nil,
		Duck = nil,
		PushedFov = nil,
		BaseFov = nil,
		FovTween = nil,
	}
	if tier.FreezeSeconds > 0 and leadStage == nil then
		stage.IsLead = true
		leadStage = stage
	end
	return stage
end

function Spectacle.ScheduleRiser(stage: Stage, shuffleSeconds: number)
	if not stage.Tier.HasRiser or not stage.IsLead then
		return
	end
	local delaySeconds =
		math.max(0, shuffleSeconds + stage.Tier.FreezeSeconds - RevealTierConfig.RiserSeconds)
	task.delay(delaySeconds, function()
		playSound(RevealTierConfig.RiserKey)
	end)
end

function Spectacle.Tease(stage: Stage, anchor: BasePart)
	local tier = stage.Tier
	if tier.TeaseSeconds <= 0 then
		return
	end
	local rarity = RarityConfig.Rarities[stage.Rarity]
	local light = Instance.new("PointLight")
	light.Color = if rarity then rarity.Color else Color3.new(1, 1, 1)
	light.Range = 0
	light.Brightness = 0
	light.Shadows = false
	light.Parent = anchor
	stage.Trove:Add(light)
	stage.Light = light
	tween(
		light,
		tier.TeaseSeconds,
		{ Range = tier.TeaseLightRange, Brightness = tier.TeaseLightBrightness },
		Enum.EasingStyle.Quad
	)
end

function Spectacle.Freeze(stage: Stage)
	local tier = stage.Tier
	if not stage.IsLead or tier.FreezeSeconds <= 0 then
		return
	end
	local dim = Instance.new("ColorCorrectionEffect")
	dim.Name = "RevealDim"
	dim.Parent = Lighting
	stage.Trove:Add(dim)
	stage.Dim = dim
	tween(dim, tier.FreezeSeconds, { Brightness = tier.DimBrightness, Saturation = tier.DimSaturation })
	local music = SoundService:FindFirstChild("Music")
	if music and music:IsA("SoundGroup") and tier.MusicDuckDecibels < 0 then
		local duck = Instance.new("EqualizerSoundEffect")
		duck.Name = "RevealDuck"
		duck.LowGain = 0
		duck.MidGain = 0
		duck.HighGain = 0
		duck.Parent = music
		stage.Trove:Add(duck)
		stage.Duck = duck
		local gain = tier.MusicDuckDecibels
		tween(duck, tier.FreezeSeconds, { LowGain = gain, MidGain = gain, HighGain = gain })
	end
	local camera = workspace.CurrentCamera
	if camera and tier.FovPushDegrees > 0 then
		local base = camera.FieldOfView
		local pushed = base - tier.FovPushDegrees
		stage.BaseFov = base
		stage.PushedFov = pushed
		stage.FovTween = tween(camera, tier.FreezeSeconds, { FieldOfView = pushed }, Enum.EasingStyle.Sine)
	end
	if stage.Light then
		tween(stage.Light, tier.FreezeSeconds, { Brightness = tier.TeaseLightBrightness * 1.5 })
	end
end

function Spectacle.Pop(stage: Stage, groundCFrame: CFrame, center: CFrame, boxSize: Vector3, petName: string)
	local tier = stage.Tier
	if stage.Light then
		tween(stage.Light, RevealTierConfig.RestoreSeconds, { Range = 0, Brightness = 0 })
	end
	if stage.Dim then
		tween(stage.Dim, RevealTierConfig.RestoreSeconds, { Brightness = 0, Saturation = 0 })
	end
	if stage.Duck then
		tween(stage.Duck, RevealTierConfig.FovRestoreSeconds * 2, { LowGain = 0, MidGain = 0, HighGain = 0 })
	end
	local camera = workspace.CurrentCamera
	if camera and stage.BaseFov and stage.PushedFov then
		local pushed = stage.PushedFov
		if stage.FovTween then
			stage.FovTween:Cancel()
		end
		if math.abs(camera.FieldOfView - pushed) < 0.5 then
			stage.FovTween = tween(
				camera,
				RevealTierConfig.FovRestoreSeconds,
				{ FieldOfView = stage.BaseFov },
				Enum.EasingStyle.Back
			)
		end
	end
	if tier.HasImpact then
		playSound(RevealTierConfig.ImpactKey)
	end
	local footprint = math.max(boxSize.X, boxSize.Z, boxSize.Y)
	local sizeScale = math.clamp(footprint / RevealTierConfig.RaysBaseStuds, 1, RevealTierConfig.RaysMaxScale)
	for index = 1, tier.Shockwaves do
		task.delay((index - 1) * RevealTierConfig.ShockwaveGapSeconds, function()
			playEffect(RevealTierConfig.ShockwaveKey, stage, groundCFrame, sizeScale)
		end)
	end
	if tier.HasRays then
		playEffect(RevealTierConfig.RaysKey, stage, center, sizeScale)
	end
	if tier.ShakeStuds > 0 then
		FallEffects.ShakeCamera(groundCFrame.Position, tier.ShakeStuds, tier.ShakeSeconds)
	end
	if tier.HasCard then
		showCard(stage, petName)
	end
	task.delay(RevealTierConfig.FovRestoreSeconds * 2, function()
		Spectacle.Finish(stage)
	end)
end

function Spectacle.Finish(stage: Stage)
	if leadStage == stage then
		leadStage = nil
	end
	if stage.FovTween then
		stage.FovTween:Cancel()
		stage.FovTween = nil
	end
	local camera = workspace.CurrentCamera
	local base, pushed = stage.BaseFov, stage.PushedFov
	if
		camera
		and base
		and pushed
		and camera.FieldOfView >= pushed - 0.5
		and camera.FieldOfView <= base + 0.5
	then
		camera.FieldOfView = base
	end
	stage.BaseFov = nil
	stage.PushedFov = nil
	stage.Trove:Destroy()
end

return Spectacle
