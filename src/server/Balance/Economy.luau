--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Assumptions = require(script.Parent.Assumptions)
local AuraConfig = require(ReplicatedStorage.Config.AuraConfig)
local BaseUpgradeConfig = require(ReplicatedStorage.Config.BaseUpgradeConfig)
local CannonConfig = require(ReplicatedStorage.Config.CannonConfig)
local ChopConfig = require(ReplicatedStorage.Config.ChopConfig)
local ChopZones = require(ReplicatedStorage.ChopZones)
local HatchOdds = require(ReplicatedStorage.HatchOdds)
local PetConfig = require(ReplicatedStorage.Config.PetConfig)
local RockConfig = require(ReplicatedStorage.Config.RockConfig)
local RockSpawnConfig = require(ReplicatedStorage.Config.RockSpawnConfig)
local TrainingConfig = require(ReplicatedStorage.Config.TrainingConfig)

export type Rock = {
	Key: string,
	Name: string,
	Zone: string,
	ZoneIndex: number,
	StrengthRequired: number,
	BasePayout: number,
}

export type Purchase = {
	Kind: string,
	Label: string,
	Price: number,
}

local Economy = {}

local function zoneUnlockStrength(zone: string): number
	for _, cannon in CannonConfig.Cannons do
		if cannon.Key == zone then
			return cannon.StrengthRequired
		end
	end
	return 0
end

local function buildRocks(): { Rock }
	local rocks: { Rock } = {}
	for zoneIndex, zone in Assumptions.Zones do
		local spawn = RockSpawnConfig.Zones[zone]
		if not spawn then
			error(`[Balance] RockSpawnConfig has no zone {zone}`)
		end
		for key in spawn.Weights do
			local config = (RockConfig.Rocks :: any)[key]
			if not config then
				error(`[Balance] RockConfig has no rock {key}`)
			end
			table.insert(rocks, {
				Key = key,
				Name = config.DisplayName,
				Zone = zone,
				ZoneIndex = zoneIndex,
				StrengthRequired = config.StrengthRequired,
				BasePayout = config.BasePayout,
			})
		end
	end
	table.sort(rocks, function(a, b)
		return a.StrengthRequired < b.StrengthRequired
	end)
	return rocks
end

Economy.Rocks = buildRocks()

function Economy.ZoneUnlockStrength(zoneIndex: number): number
	return zoneUnlockStrength(Assumptions.Zones[zoneIndex])
end

function Economy.ZoneCount(): number
	return #Assumptions.Zones
end

local function qualityAverage(field: string): number
	local share = Assumptions.QualityShare
	local config = ChopConfig :: any
	return share.Perfect * config[`Perfect{field}`]
		+ share.Great * config[`Great{field}`]
		+ share.Good * config[`Good{field}`]
		+ share.Mid * config[`Mid{field}`]
		+ share.Bad * config[`Bad{field}`]
end

local mixDamage = qualityAverage("DamageMultiplier")
local mixPayout = qualityAverage("PayoutMultiplier")

local function blended(mix: number, perfect: number, strengthRatio: number): number
	local progress = ChopZones.StrengthProgress(strengthRatio)
	return mix + (perfect - mix) * progress
end

function Economy.RockSeconds(rock: Rock, strength: number): number
	local ratio = strength / math.max(rock.StrengthRequired, 1)
	local damage = strength * blended(mixDamage, ChopConfig.PerfectDamageMultiplier, ratio)
	local health = rock.StrengthRequired * ChopConfig.HitsAtMinStrength
	local rounds = math.max(1, math.ceil(health / math.max(damage, 1e-9)))
	local roundSeconds = ChopConfig.RoundPauseSeconds
		+ ChopConfig.CycleSeconds * Assumptions.CycleFractionPerRound
	return rounds * roundSeconds + ChopConfig.CameraTransitionSeconds * 2 + Assumptions.WalkSecondsPerRock
end

function Economy.RockPayout(rock: Rock, strength: number): number
	local ratio = strength / math.max(rock.StrengthRequired, 1)
	return rock.BasePayout * blended(mixPayout, ChopConfig.PerfectPayoutMultiplier, ratio)
end

function Economy.BestRock(strength: number, zoneReached: number): (Rock?, number, number)
	local best: Rock? = nil
	local bestRate, bestSeconds = 0, math.huge
	for _, rock in Economy.Rocks do
		if rock.ZoneIndex <= zoneReached and strength >= rock.StrengthRequired then
			local seconds = Economy.RockSeconds(rock, strength)
			local rate = Economy.RockPayout(rock, strength) / seconds
			if rate > bestRate then
				best, bestRate, bestSeconds = rock, rate, seconds
			end
		end
	end
	return best, bestRate, bestSeconds
end

function Economy.StrengthPerSecond(standTier: number, auraTier: number): number
	local stand = TrainingConfig.Stands[standTier]
	local aura = AuraConfig.Tiers[auraTier]
	return stand.StrengthPerRep
		* aura.TrainingGainMultiplier
		* Assumptions.RockBreakMultiplier
		/ TrainingConfig.ChopIntervalSeconds
end

function Economy.NextPurchases(standTier: number, auraTier: number, baseLevel: number): { Purchase }
	local options: { Purchase } = {}
	local stand = TrainingConfig.Stands[standTier + 1]
	if stand then
		table.insert(options, { Kind = "Stand", Label = `{stand.DisplayName} stand`, Price = stand.Price })
	end
	local aura = AuraConfig.Tiers[auraTier + 1]
	if aura then
		table.insert(options, { Kind = "Aura", Label = `{aura.Key} aura`, Price = aura.Price })
	end
	local level = BaseUpgradeConfig.Levels[baseLevel + 1]
	if level then
		table.insert(options, { Kind = "Base", Label = `Base level {baseLevel + 1}`, Price = level.Price })
	end
	table.sort(options, function(a, b)
		return a.Price < b.Price
	end)
	return options
end

function Economy.StandName(tier: number): string
	return TrainingConfig.Stands[tier].DisplayName
end

function Economy.AuraName(tier: number): string
	return AuraConfig.Tiers[tier].Key
end

function Economy.PenSlots(baseLevel: number): number
	return BaseUpgradeConfig.Levels[baseLevel].PenSlots
end

function Economy.AnimalChances(zone: string): { HatchOdds.Chance }
	return HatchOdds.AnimalChances(zone, Assumptions.ChopLuck)
end

function Economy.PetIncome(owned: { [string]: number }, slots: number): number
	local keys: { string } = {}
	for key in owned do
		table.insert(keys, key)
	end
	table.sort(keys, function(a, b)
		return PetConfig.Pets[a].MoneyPerSecond > PetConfig.Pets[b].MoneyPerSecond
	end)
	local income, left = 0, slots
	for _, key in keys do
		if left <= 0 then
			break
		end
		local placed = math.min(left, owned[key])
		income += placed * PetConfig.Pets[key].MoneyPerSecond
		left -= placed
	end
	return income
end

return Economy
