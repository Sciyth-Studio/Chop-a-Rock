--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local AssetRegistry = require(ReplicatedStorage.AssetRegistry)
local BossChestConfig = require(ReplicatedStorage.Config.BossChestConfig)
local FallEffects = require(ReplicatedStorage.Utils.FallEffects)
local GeodeConfig = require(ReplicatedStorage.Config.GeodeConfig)
local GeodeFallConfig = require(ReplicatedStorage.Config.GeodeFallConfig)
local LocalSound = require(ReplicatedStorage.Utils.LocalSound)
local Packets = require(ReplicatedStorage.Packets)
local PetConfig = require(ReplicatedStorage.Config.PetConfig)
local Silhouette = require(ReplicatedStorage.Utils.Silhouette)
local ToolbarConfig = require(ReplicatedStorage.Config.ToolbarConfig)
local Trove = require(ReplicatedStorage.Packages.Trove)

type TroveInstance = typeof(Trove.new())
type Item = {
	Model: Model,
	ToPivot: CFrame,
	BaseScale: number,
	Offset: Vector3,
}
type OpenInfo = { Kind: number, Key: string, Count: number }
type State = {
	Trove: TroveInstance,
	Chest: Model,
	Ground: CFrame,
	Landed: boolean,
	Open: OpenInfo?,
	Started: boolean,
}

local Config = BossChestConfig

local BossChestController = {
	Name = "BossChestController",
	_trove = nil :: TroveInstance?,
}

local folder: Folder? = nil
local state: State? = nil
local uiController: any = nil
local confettiController: any = nil
local pendingTrove: TroveInstance? = nil

local function clearPending()
	local trove = pendingTrove
	if trove then
		pendingTrove = nil
		trove:Destroy()
	end
end

local function landReward(info: OpenInfo)
	if confettiController then
		confettiController:Celebrate("BossChest")
	end
	if not uiController then
		return
	end
	if info.Kind == Config.Kinds.Pet then
		return
	elseif info.Kind == Config.Kinds.Egg then
		uiController.ItemPopup:Fire(ToolbarConfig.PopupKinds.Egg, info.Key, info.Count)
	elseif info.Key == Config.EachKey then
		for _, entry in Config.Pool do
			if entry.IsEach then
				for _, key in entry.Keys do
					uiController.ItemPopup:Fire(ToolbarConfig.PopupKinds.Potion, key, info.Count)
				end
			end
		end
	else
		uiController.ItemPopup:Fire(ToolbarConfig.PopupKinds.Potion, info.Key, info.Count)
	end
end

local function prepare(model: Model)
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		end
	end
end

local function loadModel(key: string): Model?
	local asset = AssetRegistry.get(key)
	if not asset:IsA("Model") or not asset.PrimaryPart then
		asset:Destroy()
		return nil
	end
	prepare(asset)
	return asset
end

local function playTick(pitch: number)
	local asset = AssetRegistry.get(Config.TickSoundKey)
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

local function addOutline(model: Model)
	local highlight = Instance.new("Highlight")
	highlight.FillTransparency = 1
	highlight.OutlineColor = Config.OutlineColor
	highlight.OutlineTransparency = 0
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Parent = model
end

local function itemModelKey(kind: number, key: string): string?
	if kind == Config.Kinds.Pet then
		local pet = PetConfig.Pets[key]
		return if pet then pet.ModelKey else nil
	end
	if kind == Config.Kinds.Egg then
		local geode = GeodeConfig.Geodes[key]
		return if geode then geode.ModelKey else nil
	end
	return Config.PotionModelKeys[key]
end

local function makeItem(modelKey: string, offset: Vector3): Item?
	local model = loadModel(modelKey)
	if not model then
		return nil
	end
	local glass = model:FindFirstChild(Config.GlassName, true)
	if glass and glass:IsA("BasePart") then
		glass.Transparency = Config.GlassTransparency
	end
	model:PivotTo(CFrame.new(model:GetPivot().Position))
	local _, size = model:GetBoundingBox()
	local longest = math.max(size.X, size.Y, size.Z)
	if longest > 0 then
		model:ScaleTo(model:GetScale() * Config.ItemStuds / longest)
	end
	local box = model:GetBoundingBox()
	addOutline(model)
	return {
		Model = model,
		ToPivot = CFrame.new(box.Position):ToObjectSpace(model:GetPivot()),
		BaseScale = model:GetScale(),
		Offset = offset,
	}
end

local function place(item: Item, center: Vector3, spin: number, scale: number)
	local relative = scale / item.BaseScale
	if math.abs(item.Model:GetScale() - scale) > 1e-4 then
		item.Model:ScaleTo(scale)
	end
	local toPivot = CFrame.new(item.ToPivot.Position * relative) * item.ToPivot.Rotation
	item.Model:PivotTo(CFrame.new(center + item.Offset * relative) * CFrame.Angles(0, spin, 0) * toPivot)
end

local function headPosition(): Vector3?
	local character = Players.LocalPlayer.Character
	local head = if character then character:FindFirstChild("Head") else nil
	if head and head:IsA("BasePart") then
		return head.Position + Vector3.new(0, Config.HeadOffsetStuds, 0)
	end
	return nil
end

local function fadeChest(current: State)
	local chest = current.Chest
	local start = os.clock()
	local parts: { [BasePart]: number } = {}
	for _, descendant in chest:GetDescendants() do
		if descendant:IsA("BasePart") then
			parts[descendant] = descendant.Transparency
		end
	end
	local connection: any
	connection = current.Trove:Connect(RunService.Heartbeat, function()
		local alpha = math.clamp((os.clock() - start) / Config.ChestFadeSeconds, 0, 1)
		for part, base in parts do
			part.Transparency = base + (1 - base) * alpha
		end
		if alpha >= 1 then
			current.Trove:Remove(connection)
			if state == current then
				state = nil
			end
			current.Trove:Destroy()
		end
	end)
end

local function openLid(current: State)
	local lid = current.Chest:FindFirstChild(Config.LidName, true)
	if not lid or not lid:IsA("BasePart") then
		return
	end
	local frame = current.Chest:GetPivot()
	local half = lid.Size / 2
	local lowY, backZ = math.huge, -math.huge
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local localPoint =
					frame:PointToObjectSpace(lid.CFrame:PointToWorldSpace(half * Vector3.new(sx, sy, sz)))
				lowY = math.min(lowY, localPoint.Y)
				backZ = math.max(backZ, localPoint.Z)
			end
		end
	end
	local hinge = frame * CFrame.new(0, lowY, backZ)
	local closed = hinge:ToObjectSpace(lid.CFrame)
	local start = os.clock()
	local connection: any
	connection = current.Trove:Connect(RunService.Heartbeat, function()
		local alpha = math.clamp((os.clock() - start) / Config.LidOpenSeconds, 0, 1)
		local eased = 1 - (1 - alpha) ^ 3
		local overshoot = eased + math.sin(alpha * math.pi) * 0.12
		lid.CFrame = hinge * CFrame.Angles(math.rad(Config.LidOpenDegrees) * overshoot, 0, 0) * closed
		if alpha >= 1 then
			current.Trove:Remove(connection)
		end
	end)
end

local function reveal(current: State, info: OpenInfo)
	local parent = folder
	if not parent then
		return
	end
	openLid(current)
	LocalSound.Play(Config.OpenSoundKey)
	local _, openSize = current.Chest:GetBoundingBox()
	FallEffects.Play(
		GeodeFallConfig.ImpactKey,
		current.Ground + Vector3.new(0, openSize.Y * 0.55, 0),
		Config.OpenColor,
		Config.OpenBurstScale
	)
	local right = current.Ground.RightVector
	local finals: { Item } = {}
	local finalKeys: { [string]: boolean } = {}
	if info.Kind == Config.Kinds.Potion and info.Key == Config.EachKey then
		local keys = { "Luck", "Strength", "Hatch", "Speed", "Focus" }
		for index, key in keys do
			local item = makeItem(Config.PotionModelKeys[key], right * (index - 3) * Config.EachRingStuds)
			if item then
				table.insert(finals, item)
				finalKeys[key] = true
			end
		end
	else
		local modelKey = itemModelKey(info.Kind, info.Key)
		local item = if modelKey then makeItem(modelKey, Vector3.zero) else nil
		if item then
			table.insert(finals, item)
			finalKeys[info.Key] = true
		end
	end
	if #finals == 0 then
		landReward(info)
		task.delay(Config.ChestLingerSeconds, fadeChest, current)
		return
	end
	local others: { Item } = {}
	local potionModelKeys: { [string]: string } = Config.PotionModelKeys :: any
	for key, modelKey in potionModelKeys do
		if not finalKeys[key] then
			local item = makeItem(modelKey, Vector3.zero)
			if item then
				table.insert(others, item)
			end
		end
	end
	local finalSaves = {}
	for _, item in finals do
		table.insert(finalSaves, Silhouette.Apply(item.Model, Config.SilhouetteColor))
		current.Trove:Add(item.Model)
		item.Model.Parent = parent
	end
	for _, item in others do
		Silhouette.Apply(item.Model, Config.SilhouetteColor)
		current.Trove:Add(item.Model)
	end

	local _, chestSize = current.Chest:GetBoundingBox()
	local from = current.Ground.Position + Vector3.new(0, chestSize.Y * 0.6, 0)
	local hover = from + Vector3.new(0, Config.RiseStuds, 0)
	local spinRate = math.rad(Config.SpinDegreesPerSecond)
	local start = os.clock()
	local phase = "Rise"
	local shown = -1
	local lastTick = 0
	local flyFrom = hover
	local connection: any
	connection = current.Trove:Connect(RunService.Heartbeat, function()
		local now = os.clock()
		local spin = (now - start) * spinRate
		local elapsed = now - start
		if phase == "Rise" then
			local alpha = math.clamp(elapsed / Config.RiseSeconds, 0, 1)
			local eased = 1 - (1 - alpha) ^ 2
			local center = from:Lerp(hover, eased)
			for _, item in finals do
				place(item, center, spin, item.BaseScale * (0.3 + 0.7 * eased))
			end
			for _, item in others do
				place(item, center, spin, item.BaseScale * (0.3 + 0.7 * eased))
			end
			if alpha >= 1 then
				phase = "Shuffle"
				start = now
			end
			return
		elseif phase == "Shuffle" then
			local progress = math.clamp(elapsed / Config.ShuffleSeconds, 0, 1)
			local eased = 1 - (1 - progress) ^ 3
			local bob = Vector3.new(0, math.sin(now * 3) * 0.2, 0)
			for _, item in finals do
				place(item, hover + bob, spin, item.BaseScale)
			end
			for _, item in others do
				place(item, hover + bob, spin, item.BaseScale)
			end
			local swapIndex = math.floor(eased * Config.ShuffleSwaps)
			if #others > 0 and swapIndex ~= shown and progress < 1 then
				shown = swapIndex
				local showFinal = swapIndex % 2 == 0
				for _, item in finals do
					item.Model.Parent = if showFinal then parent else nil
				end
				local pick = others[(swapIndex // 2) % #others + 1]
				for _, item in others do
					item.Model.Parent = if not showFinal and item == pick then parent else nil
				end
				if now - lastTick >= Config.TickMinGapSeconds then
					lastTick = now
					playTick(Config.TickPitchStart + (Config.TickPitchEnd - Config.TickPitchStart) * eased)
				end
			end
			if progress >= 1 then
				for _, item in others do
					item.Model:Destroy()
				end
				table.clear(others)
				for _, item in finals do
					item.Model.Parent = parent
				end
				for _, saved in finalSaves do
					Silhouette.Restore(saved)
				end
				LocalSound.Play(Config.RevealSoundKey)
				phase = "Hold"
				start = now
			end
			return
		elseif phase == "Hold" then
			local bob = Vector3.new(0, math.sin(now * 3) * 0.2, 0)
			for _, item in finals do
				place(item, hover + bob, spin, item.BaseScale)
			end
			if elapsed >= Config.HoldSeconds then
				phase = "Fly"
				start = now
				flyFrom = hover + bob
			end
			return
		end
		local alpha = math.clamp(elapsed / Config.FlySeconds, 0, 1)
		local eased = alpha * alpha
		local target = headPosition() or flyFrom
		local arc = Vector3.new(0, 4 * alpha * (1 - alpha) * 3, 0)
		local center = flyFrom:Lerp(target, eased) + arc
		for _, item in finals do
			place(item, center, spin * 2, item.BaseScale * (1 + (Config.ShrinkTo - 1) * eased))
		end
		if alpha >= 1 then
			current.Trove:Remove(connection)
			for _, item in finals do
				item.Model:Destroy()
			end
			landReward(info)
			task.delay(Config.ChestLingerSeconds, fadeChest, current)
		end
	end)
end

local function tryReveal(current: State)
	local info = current.Open
	if current.Landed and info and not current.Started then
		current.Started = true
		reveal(current, info)
	end
end

local function onDrop(position: Vector3, yaw: number)
	local parent = folder
	if not parent then
		return
	end
	clearPending()
	if state then
		state.Trove:Destroy()
		state = nil
	end
	local chest = loadModel(Config.ModelKey)
	if not chest then
		return
	end
	chest:ScaleTo(chest:GetScale() * Config.ChestScale)
	local ground = CFrame.new(position) * CFrame.Angles(0, yaw, 0)
	local baseScale = chest:GetScale()
	local trove = Trove.new()
	trove:Add(chest)
	local current: State = { Trove = trove, Chest = chest, Ground = ground, Landed = false, Started = false }
	state = current
	chest:PivotTo(ground + Vector3.new(0, Config.DropHeightStuds, 0))
	chest.Parent = parent
	FallEffects.Play(GeodeFallConfig.MarkerKey, ground, Config.EffectColor)
	LocalSound.Play(Config.FallSoundKey)
	local primary = chest.PrimaryPart
	local stopTrail: () -> () = function() end
	if primary then
		stopTrail = FallEffects.AddMeteor(trove, primary)
	end
	local tilt = math.rad(Config.FallTiltDegrees)
	local start = os.clock()
	local landedAt = 0
	local connection: any
	connection = trove:Connect(RunService.Heartbeat, function()
		local now = os.clock()
		if not current.Landed then
			local alpha = math.clamp((now - start) / Config.FallSeconds, 0, 1)
			local left = 1 - alpha
			local spin = left * left * Config.FallSpins * math.pi * 2
			chest:PivotTo(
				CFrame.new(ground.Position + Vector3.new(0, Config.DropHeightStuds * (1 - alpha * alpha), 0))
					* ground.Rotation
					* CFrame.Angles(left * tilt, spin, left * tilt * 0.5)
			)
			if alpha >= 1 then
				current.Landed = true
				landedAt = now
				chest:PivotTo(ground)
				stopTrail()
				LocalSound.Play(Config.LandSoundKey)
				LocalSound.Play(Config.ImpactSoundKey)
				FallEffects.Play(GeodeFallConfig.ImpactKey, ground, Config.EffectColor, Config.ImpactScale)
				FallEffects.ShakeCamera(position, Config.ShakeStuds, Config.ShakeSeconds)
				FallEffects.AddIdle(trove, ground, Config.EffectColor, 1, false)
				tryReveal(current)
			end
			return
		end
		local alpha = math.clamp((now - landedAt) / Config.SquashSeconds, 0, 1)
		local wave = math.sin(alpha * math.pi)
		chest:ScaleTo(baseScale * (1 + wave * 0.15 * (1 - alpha)))
		chest:PivotTo(ground + Vector3.new(0, Config.HopStuds * wave * (1 - alpha), 0))
		if alpha >= 1 then
			chest:ScaleTo(baseScale)
			chest:PivotTo(ground)
			trove:Remove(connection)
		end
	end)
end

local function onPending(position: Vector3)
	if confettiController then
		confettiController:Celebrate("BossWin")
	end
	clearPending()
	local trove = Trove.new()
	pendingTrove = trove
	FallEffects.AddIdle(trove, CFrame.new(position), Config.EffectColor, 1, true)
end

local function onOpen(_cash: number, kind: number, key: string, count: number)
	local current = state
	if not current then
		clearPending()
		landReward({ Kind = kind, Key = key, Count = count })
		return
	end
	current.Open = { Kind = kind, Key = key, Count = count }
	tryReveal(current)
end

function BossChestController.Init(self: any, registry: { [string]: any })
	self._trove = Trove.new()
	uiController = registry.UIController
	confettiController = registry.ConfettiController
end

function BossChestController.Start(self: any)
	local trove = self._trove :: TroveInstance
	local created = Instance.new("Folder")
	created.Name = "BossChestReveal"
	created.Parent = workspace
	folder = created
	trove:Add(created)
	trove:Add(Packets.BossChestPending.OnClientEvent:Connect(onPending))
	trove:Add(Packets.BossChestDrop.OnClientEvent:Connect(onDrop))
	trove:Add(Packets.BossChestOpen.OnClientEvent:Connect(onOpen))
end

function BossChestController.Destroy(self: any)
	clearPending()
	if state then
		state.Trove:Destroy()
		state = nil
	end
	local trove = self._trove :: TroveInstance?
	if trove then
		trove:Destroy()
	end
end

return BossChestController
