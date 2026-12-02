--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local AnimalDropConfig = require(ReplicatedStorage.Config.AnimalDropConfig)
local AssetRegistry = require(ReplicatedStorage.AssetRegistry)
local EggDropConfig = require(ReplicatedStorage.Config.EggDropConfig)
local LocalSound = require(ReplicatedStorage.Utils.LocalSound)
local PetConfig = require(ReplicatedStorage.Config.PetConfig)
local PetModifier = require(ReplicatedStorage.PetModifier)
local PetSize = require(ReplicatedStorage.PetSize)
local PetSizeConfig = require(ReplicatedStorage.Config.PetSizeConfig)
local RarityConfig = require(ReplicatedStorage.Config.RarityConfig)
local Silhouette = require(ReplicatedStorage.Utils.Silhouette)
local Trove = require(ReplicatedStorage.Packages.Trove)
local Typography = require(ReplicatedStorage.Utils.Typography)
local Scene = require(script.Parent.Scene)
local Spectacle = require(script.Parent.Spectacle)

export type Drop = {
	Id: number,
	Zone: string,
	PetKey: string,
	Rarity: string,
	Position: Vector3,
	Origin: Vector3,
	Luck: number,
	IsNew: boolean,
	Modifier: string?,
	Size: string?,
	IsGround: boolean,
}

export type Context = {
	Folder: Instance,
	IsOwn: () -> boolean,
	Flash: () -> (),
	Celebrate: (rarity: string, size: string?, petKey: string) -> (),
	Notify: (message: string) -> (),
	Take: (id: number) -> (),
	Root: () -> BasePart?,
	CanTake: () -> boolean,
}

export type Shown = {
	Trove: any,
	Model: Model,
	IsRevealed: boolean,
	Prompt: ProximityPrompt?,
	IsGone: boolean,
	Stage: Spectacle.Stage?,
}

local AnimalReveal = {}

local function buildPet(petKey: string, modifier: string?, size: string?): Model?
	local pet = PetConfig.Pets[petKey]
	if not pet then
		return nil
	end
	local asset = AssetRegistry.get(pet.ModelKey)
	if not asset:IsA("Model") then
		asset:Destroy()
		return nil
	end
	local model = asset :: Model
	PetModifier.Tint(model, modifier)
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		end
	end
	model:ScaleTo(PetSize.Fit(model, PetConfig.ToolScale, size, PetSizeConfig.Caps.Reveal))
	return model
end

local function groundedPivot(model: Model, position: Vector3): CFrame
	local camera = workspace.CurrentCamera
	local toward = if camera then camera.CFrame.Position - position else Vector3.zAxis
	local flat = Vector3.new(toward.X, 0, toward.Z)
	local facing = if flat.Magnitude > 0.1
		then CFrame.lookAt(position, position + flat)
		else CFrame.new(position)
	model:PivotTo(facing)
	local box, boxSize = model:GetBoundingBox()
	return facing + Vector3.new(0, position.Y - (box.Position.Y - boxSize.Y / 2), 0)
end

local function playTick(pitch: number)
	local asset = AssetRegistry.get(EggDropConfig.TickSoundKey)
	if not asset:IsA("Sound") then
		asset:Destroy()
		return
	end
	asset.PlaybackSpeed = pitch
	SoundService:PlayLocalSound(asset)
	task.delay(2, function()
		asset:Destroy()
	end)
end

local function zonePosition(drop: Drop): number
	local zone = AnimalDropConfig.Zones[drop.Zone]
	if zone then
		for index, animal in zone.Animals do
			if animal.PetKey == drop.PetKey then
				return index
			end
		end
	end
	return 1
end

local function lookAlikes(drop: Drop): { Model }
	local others: { Model } = {}
	local zone = AnimalDropConfig.Zones[drop.Zone]
	if not zone then
		return others
	end
	for _, animal in zone.Animals do
		if animal.PetKey ~= drop.PetKey then
			local other = buildPet(animal.PetKey, nil, nil)
			if other then
				Silhouette.Apply(other)
				table.insert(others, other)
			end
		end
	end
	return others
end

local function heartbeat(seconds: number, shown: Shown, step: (alpha: number) -> ()): boolean
	local start = os.clock()
	while not shown.IsGone do
		local alpha = if seconds > 0 then math.min(1, (os.clock() - start) / seconds) else 1
		step(alpha)
		if alpha >= 1 then
			return true
		end
		RunService.Heartbeat:Wait()
	end
	return false
end

local function luckLabel(context: Context, trove: any, top: Vector3): (BasePart?, (number) -> ())
	local asset = AssetRegistry.get(EggDropConfig.LabelTemplateKey)
	if not asset:IsA("BillboardGui") then
		asset:Destroy()
		return nil, function(_value: number) end
	end
	local anchor = Instance.new("Part")
	anchor.Name = "LuckAnchor"
	anchor.Size = Vector3.one * 0.2
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.CastShadow = false
	anchor.Position = top + Vector3.new(0, EggDropConfig.LabelHeightStuds, 0)
	anchor.Parent = context.Folder
	trove:Add(anchor)
	local billboard: BillboardGui = asset
	Typography.Apply(billboard)
	billboard.Adornee = anchor
	local label = billboard:FindFirstChild("Luck", true)
	local clover = billboard:FindFirstChild("Clover", true)
	if clover and clover:IsA("ImageLabel") then
		clover.Image = EggDropConfig.LuckIcon
	end
	billboard.Parent = anchor
	trove:Add(billboard)
	return anchor,
		function(value: number)
			if label and label:IsA("TextLabel") then
				label.Text = string.format(AnimalDropConfig.LuckLabelFormat, value)
			end
		end
end

local function addPrompt(context: Context, shown: Shown, drop: Drop)
	local part = shown.Model.PrimaryPart or shown.Model:FindFirstChildWhichIsA("BasePart", true)
	if not part then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = AnimalDropConfig.PromptText
	local pet = PetConfig.Pets[drop.PetKey]
	prompt.ObjectText = if pet then pet.DisplayName else ""
	prompt.Enabled = context.CanTake()
	local _, boxSize = shown.Model:GetBoundingBox()
	prompt.MaxActivationDistance = AnimalDropConfig.PromptRangeStuds + math.max(boxSize.X, boxSize.Z) / 2
	prompt.RequiresLineOfSight = false
	prompt.HoldDuration = 0
	prompt.Parent = part
	shown.Trove:Add(prompt)
	shown.Prompt = prompt
	shown.Trove:Connect(prompt.Triggered, function()
		context.Take(drop.Id)
	end)
end

local function reveal(context: Context, shown: Shown, drop: Drop, finalSave: Silhouette.Saved, target: CFrame)
	Silhouette.Restore(finalSave)
	shown.IsRevealed = true
	local rarity = RarityConfig.Rarities[drop.Rarity]
	local isCelebrated = zonePosition(drop) >= AnimalDropConfig.CelebrateFrom
	local _, boxSize = shown.Model:GetBoundingBox()
	if context.IsOwn() then
		if rarity then
			LocalSound.Play(rarity.SoundKey)
		end
		if isCelebrated then
			local anchor = Instance.new("Part")
			anchor.Name = "BurstAnchor"
			anchor.Anchored = true
			anchor.CanCollide = false
			anchor.CanQuery = false
			anchor.CanTouch = false
			anchor.Transparency = 1
			anchor.Size = Vector3.one
			anchor.CFrame = target + Vector3.new(0, boxSize.Y / 2, 0)
			anchor.Parent = context.Folder
			shown.Trove:Add(anchor)
			Scene.Burst(anchor, if rarity then rarity.Color else Color3.new(1, 1, 1))
			context.Flash()
			context.Celebrate(drop.Rarity, drop.Size, drop.PetKey)
		end
	end
	local labelFolder = Instance.new("Folder")
	labelFolder.Name = "Label"
	labelFolder.Parent = context.Folder
	shown.Trove:Add(labelFolder)
	Scene.AddLabel(labelFolder, CFrame.new(drop.Position), {
		Owner = nil,
		GeodeKey = drop.Zone,
		PetKey = drop.PetKey,
		Rarity = drop.Rarity,
		IsNew = drop.IsNew,
		Trait = nil,
		Modifier = drop.Modifier,
		Size = drop.Size,
	}, boxSize.Y)
	if shown.Stage then
		local pet = PetConfig.Pets[drop.PetKey]
		Spectacle.Pop(
			shown.Stage,
			CFrame.new(drop.Position),
			CFrame.new(drop.Position + Vector3.new(0, boxSize.Y / 2, 0)),
			boxSize,
			if pet then pet.DisplayName else drop.PetKey
		)
	end
end

function AnimalReveal.Hop(context: Context, shown: Shown)
	if shown.IsGone then
		return
	end
	local model = shown.Model
	local from = model:GetPivot()
	local scale = model:GetScale()
	local root = context.Root()
	local to = if root then root.Position else from.Position
	task.spawn(function()
		heartbeat(AnimalDropConfig.HopSeconds, shown, function(alpha: number)
			local arc = 4 * alpha * (1 - alpha) * AnimalDropConfig.HopHeightStuds
			model:ScaleTo(scale * math.max(1 - alpha, 0.05))
			model:PivotTo(from.Rotation + from.Position:Lerp(to, alpha) + Vector3.new(0, arc, 0))
		end)
		shown.Trove:Destroy()
	end)
end

function AnimalReveal.RunAway(shown: Shown)
	if shown.IsGone then
		return
	end
	local model = shown.Model
	local scale = model:GetScale()
	task.spawn(function()
		heartbeat(AnimalDropConfig.HopSeconds, shown, function(alpha: number)
			model:ScaleTo(scale * math.max(1 - alpha, 0.05))
		end)
		shown.Trove:Destroy()
	end)
end

function AnimalReveal.Play(context: Context, drop: Drop): Shown?
	local model = buildPet(drop.PetKey, drop.Modifier, drop.Size)
	if not model then
		return nil
	end
	local trove = Trove.new()
	trove:Add(model)
	local stage = if context.IsOwn() then Spectacle.New(drop.Rarity) else nil
	local shown: Shown =
		{ Trove = trove, Model = model, IsRevealed = false, IsGone = false, Prompt = nil, Stage = stage }
	trove:Add(function()
		shown.IsGone = true
		if stage then
			Spectacle.Finish(stage)
		end
	end)
	local target = groundedPivot(model, drop.Position)
	local finalSave = Silhouette.Apply(model)
	local others = lookAlikes(drop)
	for _, other in others do
		trove:Add(other)
		other:PivotTo(groundedPivot(other, drop.Position))
	end
	model:PivotTo(target.Rotation + drop.Origin)
	model.Parent = context.Folder
	task.spawn(function()
		local fromCFrame = target.Rotation + drop.Origin
		heartbeat(AnimalDropConfig.LaunchSeconds, shown, function(alpha: number)
			local arc = 4 * alpha * (1 - alpha) * AnimalDropConfig.LaunchHeightStuds
			model:PivotTo(
				fromCFrame:Lerp(target, alpha) * CFrame.Angles(0, alpha * math.pi * 4, 0)
					+ Vector3.new(0, arc, 0)
			)
		end)
		model:PivotTo(target)
		local all = table.clone(others)
		table.insert(all, model)
		local shownIndex = #all
		local tier = if stage then stage.Tier else nil
		if stage and tier then
			local _, boxSize = model:GetBoundingBox()
			local glow = Instance.new("Part")
			glow.Name = "RevealGlow"
			glow.Anchored = true
			glow.CanCollide = false
			glow.CanQuery = false
			glow.CanTouch = false
			glow.Transparency = 1
			glow.Size = Vector3.one
			glow.CFrame = CFrame.new(drop.Position + Vector3.new(0, boxSize.Y / 2, 0))
			glow.Parent = context.Folder
			trove:Add(glow)
			Spectacle.ScheduleRiser(stage, AnimalDropConfig.ShuffleSeconds)
			task.delay(math.max(0, AnimalDropConfig.ShuffleSeconds - tier.TeaseSeconds), function()
				if not shown.IsGone then
					Spectacle.Tease(stage, glow)
				end
			end)
		end
		local _, modelSize = model:GetBoundingBox()
		local luckAnchor, setLuck = luckLabel(context, trove, drop.Position + Vector3.new(0, modelSize.Y, 0))
		local finalLuck = math.max(drop.Luck, 1)
		local shownLuck = -1
		heartbeat(AnimalDropConfig.ShuffleSeconds, shown, function(alpha: number)
			local eased = 1 - (1 - alpha) ^ 3
			local luckValue = math.floor((1 + (finalLuck - 1) * eased) * 100 + 0.5) / 100
			if luckValue ~= shownLuck then
				shownLuck = luckValue
				setLuck(luckValue)
			end
			local swap = math.floor(eased * AnimalDropConfig.ShuffleSwaps)
				+ Spectacle.ExtraSwaps(tier, alpha, AnimalDropConfig.ShuffleSeconds)
			local index = if alpha >= 1 then #all else (swap % #all) + 1
			if index ~= shownIndex then
				shownIndex = index
				for position, candidate in all do
					candidate.Parent = if position == index then context.Folder else nil
				end
				if context.IsOwn() then
					playTick(
						EggDropConfig.TickPitchStart
							+ (EggDropConfig.TickPitchEnd - EggDropConfig.TickPitchStart) * eased
					)
				end
			end
		end)
		if shown.IsGone then
			return
		end
		for _, other in others do
			other:Destroy()
		end
		model.Parent = context.Folder
		if stage and stage.IsLead then
			Spectacle.Freeze(stage)
			heartbeat(stage.Tier.FreezeSeconds, shown, function() end)
			if shown.IsGone then
				return
			end
		end
		setLuck(finalLuck)
		if luckAnchor then
			luckAnchor.Position += Vector3.new(0, AnimalDropConfig.LuckLabelRevealLiftStuds, 0)
		end
		reveal(context, shown, drop, finalSave, target)
		if drop.IsGround then
			addPrompt(context, shown, drop)
			return
		end
		heartbeat(
			AnimalDropConfig.ShowSeconds + (if tier then tier.ExtraShowSeconds else 0),
			shown,
			function() end
		)
		AnimalReveal.Hop(context, shown)
	end)
	return shown
end

return AnimalReveal
