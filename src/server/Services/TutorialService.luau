--!strict

local AnalyticsService = game:GetService("AnalyticsService")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CannonHint = require(ReplicatedStorage.CannonHint)
local FreeGiftConfig = require(ReplicatedStorage.Config.FreeGiftConfig)
local PedestalSlots = require(ReplicatedStorage.PedestalSlots)
local Signal = require(ReplicatedStorage.Packages.Signal)
local Trove = require(ReplicatedStorage.Packages.Trove)
local Tutorial = require(ReplicatedStorage.Tutorial)
local TutorialConfig = require(ReplicatedStorage.Config.TutorialConfig)

local TutorialService = {
	Name = "TutorialService",
	Finished = Signal.new() :: Signal.Signal<Player>,
}

local trove = Trove.new()
local services: { [string]: any } = {}
local maxSkips = Tutorial.Done

local function logFunnel(player: Player, step: number)
	local name = Tutorial.FunnelName(step)
	if not name then
		return
	end
	local ok, err = pcall(function()
		AnalyticsService:LogOnboardingFunnelStepEvent(player, step, name)
	end)
	if not ok then
		warn(`[TutorialService] Funnel step {step} failed: {err}`)
	end
end

local function logFurthest(player: Player, data: any, upTo: number)
	local furthest = data.Tutorial.Furthest or 0
	if upTo <= furthest then
		return
	end
	for step = furthest + 1, upTo do
		logFunnel(player, step)
	end
	services.DataService:Set(player, { "Tutorial", "Furthest" }, upTo)
end

local function isTrainingStep(step: number): boolean
	return step == Tutorial.Train or step == Tutorial.TrainAura
end

local function setStep(player: Player, step: number)
	local data = services.DataService:GetData(player)
	if not data or data.Tutorial.Step == step then
		return
	end
	local previous = data.Tutorial.Step
	services.DataService:Set(player, { "Tutorial", "Step" }, step)
	services.DataService:Set(player, { "Tutorial", "Taps" }, 0)
	if step > previous then
		logFurthest(player, data, math.min(step, Tutorial.Done))
	end
	if isTrainingStep(previous) and not isTrainingStep(step) then
		services.TrainingService:Stop(player)
	end
	print(`[TutorialService] {player.Name} step {previous} -> {step}`)
	services.DataService:RequestSave(player)
	if step == Tutorial.Done and previous ~= Tutorial.Done then
		TutorialService.Finished:Fire(player)
	end
end

local function hasClaimedGift(data: any): boolean
	return type(data.Offers) == "table" and data.Offers[FreeGiftConfig.OfferKey] == true
end

local function giftPad(): BasePart?
	for _, pad in CollectionService:GetTagged("ShopPad") do
		if pad:IsA("BasePart") and pad:GetAttribute("Screen") == TutorialConfig.FreeGiftScreen then
			return pad
		end
	end
	return nil
end

local function isOnGiftPad(player: Player): boolean
	local pad = giftPad()
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not pad or not root or not root:IsA("BasePart") then
		return false
	end
	local offset = pad.CFrame:PointToObjectSpace(root.Position)
	local padding = TutorialConfig.FreeGiftPadPaddingStuds
	return offset.Y >= 0
		and offset.Y <= TutorialConfig.FreeGiftPadHeightStuds
		and math.abs(offset.X) <= pad.Size.X / 2 + padding
		and math.abs(offset.Z) <= pad.Size.Z / 2 + padding
end

local function strength(data: any): number
	return if type(data.Strength) == "number" then data.Strength else 0
end

local function decideOnce(player: Player, data: any, step: number): number
	local taps = data.Tutorial.Taps or 0
	if step == Tutorial.Train then
		return if strength(data) >= TutorialConfig.TrainGoal and taps > 0 then Tutorial.Chop else step
	elseif step == Tutorial.Chop then
		return if Tutorial.RocksBroken(data) >= TutorialConfig.FirstChopRocks or Tutorial.HasPet(data)
			then Tutorial.GetGeode
			else step
	elseif step == Tutorial.GetGeode then
		if not Tutorial.HasPet(data) or services.GeodeService:IsRevealing(player) then
			return step
		end
		return Tutorial.Place
	elseif step == Tutorial.Place then
		if not Tutorial.HasPet(data) then
			return Tutorial.GetGeode
		end
		return if next(PedestalSlots.Placed(data.Pets)) ~= nil then Tutorial.Earn else step
	elseif step == Tutorial.Earn then
		return if Tutorial.HasAura(data) or (data.Cash or 0) >= Tutorial.AuraPrice
			then Tutorial.BuyAura
			else step
	elseif step == Tutorial.BuyAura then
		return if Tutorial.HasAura(data) then Tutorial.Gift else step
	elseif step == Tutorial.Gift then
		return if hasClaimedGift(data) or isOnGiftPad(player) then Tutorial.TrainAura else step
	elseif step == Tutorial.TrainAura then
		return if strength(data) >= Tutorial.BoulderStrength then Tutorial.Boulder else step
	elseif step == Tutorial.Boulder then
		return if Tutorial.RocksBroken(data, TutorialConfig.BoulderRockKey) > 0 then Tutorial.Done else step
	end
	return step
end

local function decide(player: Player, data: any, step: number): number
	local current = step
	for _ = 1, maxSkips do
		local nextStep = decideOnce(player, data, current)
		if nextStep == current or nextStep == Tutorial.Done then
			return nextStep
		end
		if nextStep < current then
			return nextStep
		end
		current = nextStep
	end
	return current
end

local function milestone(data: any): number
	local playtime = data.Playtime or 0
	if playtime >= TutorialConfig.Played60MinSeconds then
		return Tutorial.Played60Min
	elseif playtime >= TutorialConfig.Played30MinSeconds then
		return Tutorial.Played30Min
	elseif (data.BaseLevel or 1) >= TutorialConfig.FirstBaseUpgradeLevel then
		return Tutorial.FirstBaseUpgrade
	elseif CannonHint.StageOf(data) == CannonHint.Done then
		return Tutorial.DesertReached
	elseif (data.TrainingTier or 1) >= TutorialConfig.SecondStandTier then
		return Tutorial.SecondStand
	end
	return Tutorial.Done
end

local function check(player: Player)
	local data = services.DataService:GetData(player)
	if not data then
		return
	end
	local step = Tutorial.StepOf(data.Tutorial)
	if not Tutorial.IsActive(step) then
		logFurthest(player, data, milestone(data))
		return
	end
	logFurthest(player, data, step)
	local nextStep = decide(player, data, step)
	if nextStep ~= step then
		setStep(player, nextStep)
	end
end

local function onTrained(player: Player)
	local data = services.DataService:GetData(player)
	if not data or not Tutorial.IsTraining(Tutorial.StepOf(data.Tutorial)) then
		return
	end
	services.DataService:Set(player, { "Tutorial", "Taps" }, (data.Tutorial.Taps or 0) + 1)
	check(player)
end

function TutorialService.Reset(_self: any, player: Player)
	if not services.DataService:GetData(player) then
		return
	end
	setStep(player, Tutorial.Train)
	services.DataService:Set(player, { "Tutorial", "Taps" }, 0)
	check(player)
end

function TutorialService.Init(_self: any, registry: { [string]: any })
	services = registry
end

function TutorialService.Start(_self: any)
	trove:Add(services.TrainingService.Trained:Connect(onTrained))
	trove:Add(services.DataService.PlayerLoaded:Connect(function(player: Player)
		check(player)
	end))
	trove:Add(task.spawn(function()
		while true do
			task.wait(TutorialConfig.CheckSeconds)
			for _, player in Players:GetPlayers() do
				check(player)
			end
		end
	end))
end

function TutorialService.Destroy(_self: any)
	trove:Destroy()
end

return TutorialService
