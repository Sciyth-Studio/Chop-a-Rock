--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AnimalDropConfig = require(ReplicatedStorage.Config.AnimalDropConfig)
local EggMigrationConfig = require(ReplicatedStorage.Config.EggMigrationConfig)
local GeodeConfig = require(ReplicatedStorage.Config.GeodeConfig)
local HatchOdds = require(ReplicatedStorage.HatchOdds)
local ItemIcons = require(ReplicatedStorage.Utils.ItemIcons)
local LuckConfig = require(ReplicatedStorage.Config.LuckConfig)
local PetConfig = require(ReplicatedStorage.Config.PetConfig)
local RarityConfig = require(ReplicatedStorage.Config.RarityConfig)
local PetRarity = require(ReplicatedStorage.PetRarity)
local Tutorial = require(ReplicatedStorage.Tutorial)
local TutorialConfig = require(ReplicatedStorage.Config.TutorialConfig)
local EggLuckEffect = require(ReplicatedStorage.Utils.EggLuck)
local Trove = require(ReplicatedStorage.Packages.Trove)

type Egg = {
	Key: string,
	EggLuck: number?,
}

local EggMigrationService = { Name = "EggMigrationService" }

local services: { [string]: any } = {}
local trove = Trove.new()
local random = Random.new()
local queued: { [Player]: boolean } = {}

local function collectEggs(data: any): { Egg }
	local eggs: { Egg } = {}
	for _, record in data.HatchPads do
		if type(record) == "table" and type(record.GeodeKey) == "string" then
			table.insert(eggs, { Key = record.GeodeKey, EggLuck = record.Luck })
		end
	end
	for key, count in data.Geodes do
		local lucks = data.EggLuck[key] or {}
		for index = 1, count do
			table.insert(eggs, { Key = key, EggLuck = lucks[index] })
		end
	end
	return eggs
end

local function playerLuck(player: Player): number
	local pass = if services.PassService:Owns(player, "Luck") then LuckConfig.GamepassMultiplier else 1
	return pass + services.BoostService:GetBonus(player, "Luck")
end

local function rarityIndex(petKey: string): number
	return table.find(RarityConfig.Order, PetRarity.Get(petKey) or "") or 0
end

local function hatchAll(player: Player, data: any): (number, number, string?)
	local eggs = collectEggs(data)
	if #eggs == 0 then
		return 0, 0, nil
	end
	local isTutorialFox = Tutorial.IsActive(Tutorial.StepOf(data.Tutorial)) and next(data.Pets) == nil
	local baseLuck = playerLuck(player)
	local hatched, queued = 0, 0
	local best: string? = nil
	for _, egg in eggs do
		if not GeodeConfig.Geodes[egg.Key] then
			continue
		end
		local luck = baseLuck * EggLuckEffect.Effect(egg.EggLuck)
		local petKey: string?
		local size: string?
		if isTutorialFox then
			petKey, size = TutorialConfig.FirstPetKey, TutorialConfig.FirstPetSize
			isTutorialFox = false
		else
			petKey = HatchOdds.Roll(random, egg.Key, luck)
		end
		if not petKey or not PetConfig.Pets[petKey] then
			continue
		end
		local pets = services.PetService
		if pets:CanAdd(player, 1) and pets:Grant(player, petKey, nil, nil, luck, size) then
			hatched += 1
		else
			services.DataService:Set(player, { "PendingPets", petKey }, (data.PendingPets[petKey] or 0) + 1)
			queued += 1
		end
		if not best or rarityIndex(petKey) > rarityIndex(best) then
			best = petKey
		end
	end
	return hatched, queued, best
end

local function migrate(player: Player)
	local dataService = services.DataService
	local data = dataService:GetData(player)
	if not data then
		return
	end
	local hatched, queued, best = hatchAll(player, data)
	local credits = data.RetryCredits or 0
	if next(data.HatchPads) ~= nil then
		dataService:Set(player, { "HatchPads" }, {})
	end
	if next(data.Geodes) ~= nil then
		dataService:Set(player, { "Geodes" }, {})
	end
	if next(data.EggLuck) ~= nil then
		dataService:Set(player, { "EggLuck" }, {})
	end
	if credits > 0 then
		local added = false
		for _ = 1, EggMigrationConfig.BoostTries do
			added = services.BoostService:AddPersonal(
				player,
				EggMigrationConfig.RetryBoostKey,
				credits * EggMigrationConfig.RetryBoostSeconds
			)
			if added or player.Parent == nil then
				break
			end
			task.wait(1)
		end
		if added then
			dataService:Set(player, { "RetryCredits" }, 0)
		else
			credits = 0
		end
	end
	if data.FreeRetryAt ~= 0 then
		dataService:Set(player, { "FreeRetryAt" }, 0)
	end
	local total = hatched + queued
	if total == 0 and credits == 0 then
		return
	end
	print(`[EggMigrationService] {player.Name}: hatched {hatched}, queued {queued}, retry credits {credits}`)
	services.GeodeService:Refresh(player)
	dataService:RequestSave(player)
	task.delay(EggMigrationConfig.NoticeDelaySeconds, function()
		if player.Parent == nil then
			return
		end
		if total > 0 then
			local text = if total == 1
				then EggMigrationConfig.HatchedOneText
				else string.format(EggMigrationConfig.HatchedManyFormat, total)
			services.NotificationService:Notify(
				player,
				EggMigrationConfig.NoticeKind,
				text,
				if best then ItemIcons.Get("Pet", best) else nil
			)
		end
		if credits > 0 then
			services.NotificationService:Notify(
				player,
				EggMigrationConfig.NoticeKind,
				string.format(
					EggMigrationConfig.RetryBoostFormat,
					credits * EggMigrationConfig.RetryBoostSeconds // 60
				),
				nil
			)
		end
	end)
end

function EggMigrationService.Migrate(_self: any, player: Player)
	migrate(player)
end

function EggMigrationService.Queue(_self: any, player: Player)
	if queued[player] then
		return
	end
	queued[player] = true
	task.defer(function()
		queued[player] = nil
		migrate(player)
	end)
end

function EggMigrationService.Init(_self: any, registry: { [string]: any })
	services = registry
end

function EggMigrationService.Start(_self: any)
	if AnimalDropConfig.DropMode ~= "Animal" then
		return
	end
	trove:Add(services.DataService.PlayerLoaded:Connect(function(player: Player)
		task.spawn(migrate, player)
	end))
	for _, player in game:GetService("Players"):GetPlayers() do
		task.spawn(migrate, player)
	end
end

function EggMigrationService.Destroy(_self: any)
	trove:Destroy()
end

return EggMigrationService
