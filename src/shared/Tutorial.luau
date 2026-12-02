--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AnimalDropConfig = require(ReplicatedStorage.Config.AnimalDropConfig)
local AuraConfig = require(ReplicatedStorage.Config.AuraConfig)
local RockConfig = require(ReplicatedStorage.Config.RockConfig)
local TutorialConfig = require(ReplicatedStorage.Config.TutorialConfig)

export type State = {
	Step: number,
	Taps: number,
	Furthest: number,
	FunnelVersion: number?,
}

local Tutorial = {
	Train = 1,
	Chop = 2,
	GetGeode = 3,
	Place = 4,
	Earn = 5,
	BuyAura = 6,
	Gift = 7,
	TrainAura = 8,
	Boulder = 9,
	Done = 10,
	SecondStand = 11,
	DesertReached = 12,
	FirstBaseUpgrade = 13,
	Played30Min = 14,
	Played60Min = 15,
}

Tutorial.Open = Tutorial.Place
Tutorial.LastMilestone = Tutorial.Played60Min

Tutorial.Funnel = {
	"Train",
	"Chop",
	"GrabAnimal",
	"PlaceAnimal",
	"EarnCash",
	"BuyAura",
	"FreeGift",
	"TrainWithAura",
	"ChopBoulder",
	"Done",
	"SecondStand",
	"DesertReached",
	"FirstBaseUpgrade",
	"Played30Min",
	"Played60Min",
}

local auraTier = AuraConfig.Tiers[TutorialConfig.AuraTier]
local boulder = (RockConfig.Rocks :: any)[TutorialConfig.BoulderRockKey]

Tutorial.AuraPrice = if auraTier then auraTier.Price else 0
Tutorial.BoulderStrength = if boulder then boulder.StrengthRequired else TutorialConfig.TrainGoal

Tutorial.Titles = {
	[Tutorial.Train] = "Break the boards!",
	[Tutorial.Chop] = "Chop a rock!",
	[Tutorial.GetGeode] = "Grab your Pet!",
	[Tutorial.Place] = "Place your Pet!",
	[Tutorial.Earn] = "Chop for cash!",
	[Tutorial.BuyAura] = `Buy the {if auraTier then auraTier.DisplayName else "aura"}!`,
	[Tutorial.Gift] = "Claim your free gift!",
	[Tutorial.TrainAura] = "Train with your aura!",
	[Tutorial.Boulder] = `Chop a {if boulder then boulder.DisplayName else "Boulder"}!`,
}

Tutorial.PlacePetTitle = Tutorial.Titles[Tutorial.Place]

local oldSteps = { 1, 2, 3, 4, 4, 5 }

function Tutorial.IsAnimalMode(): boolean
	return AnimalDropConfig.DropMode == "Animal"
end

function Tutorial.TitleOf(step: number): string?
	return Tutorial.Titles[step]
end

function Tutorial.FunnelName(step: number): string?
	return Tutorial.Funnel[step]
end

function Tutorial.NewState(): State
	return { Step = Tutorial.Train, Taps = 0, Furthest = 0, FunnelVersion = TutorialConfig.FunnelVersion }
end

function Tutorial.Migrate(state: any)
	if type(state) ~= "table" then
		return
	end
	local version = if type(state.FunnelVersion) == "number" then state.FunnelVersion else 1
	if version >= TutorialConfig.FunnelVersion then
		return
	end
	local oldDone = 7
	local step = if type(state.Step) == "number" then state.Step else oldDone
	local furthest = if type(state.Furthest) == "number" then state.Furthest else 0
	state.Step = if step >= oldDone then Tutorial.Done else oldSteps[step] or Tutorial.Train
	state.Furthest = if furthest >= oldDone
		then Tutorial.LastMilestone
		elseif furthest > 0 then oldSteps[furthest] or 0
		else 0
	state.FunnelVersion = TutorialConfig.FunnelVersion
end

function Tutorial.StepOf(state: any): number
	if type(state) == "table" and type(state.Step) == "number" then
		return state.Step
	end
	return Tutorial.Done
end

function Tutorial.IsActive(step: number): boolean
	return step < Tutorial.Done
end

function Tutorial.IsTraining(step: number): boolean
	return step == Tutorial.Train
end

function Tutorial.IsChopping(step: number): boolean
	return step == Tutorial.Chop
end

function Tutorial.IsCoachedFight(step: number): boolean
	return step == Tutorial.GetGeode
end

function Tutorial.CanChop(step: number): boolean
	return step ~= Tutorial.Train
end

function Tutorial.IsPadOpen(step: number, screen: string): boolean
	if not Tutorial.IsActive(step) then
		return true
	end
	return step >= Tutorial.Earn and table.find(TutorialConfig.TutorialPads, screen) ~= nil
end

function Tutorial.CanTakeGeode(step: number): boolean
	return not Tutorial.IsActive(step) or step >= Tutorial.GetGeode
end

function Tutorial.RocksBroken(data: any, key: string?): number
	local index = if type(data) == "table" then data.Index else nil
	local rocks = if type(index) == "table" then index.Rocks else nil
	local count = if type(rocks) == "table" then rocks[key or TutorialConfig.FirstChopRockKey] else nil
	return if type(count) == "number" then count else 0
end

function Tutorial.HasPet(data: any): boolean
	return type(data) == "table" and type(data.Pets) == "table" and next(data.Pets) ~= nil
end

function Tutorial.CanBuyAura(step: number): boolean
	return not Tutorial.IsActive(step) or step >= Tutorial.Earn
end

function Tutorial.HasAura(data: any): boolean
	return type(data) == "table"
		and type(data.AuraTier) == "number"
		and data.AuraTier >= TutorialConfig.AuraTier
end

function Tutorial.StrengthGoal(step: number): number?
	if step == Tutorial.Train then
		return TutorialConfig.TrainGoal
	elseif step == Tutorial.TrainAura then
		return Tutorial.BoulderStrength
	end
	return nil
end

function Tutorial.ForcesPerfect(step: number, data: any): boolean
	if step ~= Tutorial.Chop or type(data) ~= "table" then
		return false
	end
	local index = data.Index
	local rocks = if type(index) == "table" then index.Rocks else nil
	return type(rocks) ~= "table" or rocks[TutorialConfig.FirstChopRockKey] == nil
end

function Tutorial.IsValid(state: any): boolean
	if type(state) ~= "table" then
		return false
	end
	for _, key in { "Step", "Taps", "Furthest", "FunnelVersion" } do
		local value = state[key]
		if value ~= nil and (type(value) ~= "number" or value ~= value or value < 0 or value % 1 ~= 0) then
			return false
		end
	end
	return true
end

return table.freeze(Tutorial)
