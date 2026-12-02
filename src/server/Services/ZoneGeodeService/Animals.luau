--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AnalyticsConfig = require(ReplicatedStorage.Config.AnalyticsConfig)
local AnimalDropConfig = require(ReplicatedStorage.Config.AnimalDropConfig)
local AutoSell = require(ReplicatedStorage.AutoSell)
local ChopQuality = require(ReplicatedStorage.ChopQuality)
local EggDropConfig = require(ReplicatedStorage.Config.EggDropConfig)
local EggLuck = require(ReplicatedStorage.Utils.EggLuck)
local GeodeConfig = require(ReplicatedStorage.Config.GeodeConfig)
local HatchOdds = require(ReplicatedStorage.HatchOdds)
local IconConfig = require(ReplicatedStorage.Config.IconConfig)
local MonetizationConfig = require(ReplicatedStorage.Config.MonetizationConfig)
local ItemIcons = require(ReplicatedStorage.Utils.ItemIcons)
local NumberFormat = require(ReplicatedStorage.Utils.NumberFormat)
local Packets = require(ReplicatedStorage.Packets)
local PetConfig = require(ReplicatedStorage.Config.PetConfig)
local PetRarity = require(ReplicatedStorage.PetRarity)
local PetSize = require(ReplicatedStorage.PetSize)
local PetValue = require(ReplicatedStorage.PetValue)
local RarityConfig = require(ReplicatedStorage.Config.RarityConfig)
local RevealTierConfig = require(ReplicatedStorage.Config.RevealTierConfig)
local Tutorial = require(ReplicatedStorage.Tutorial)
local TutorialConfig = require(ReplicatedStorage.Config.TutorialConfig)
local Roll = require(script.Parent.Roll)

export type GroundAnimal = {
	Id: number,
	Zone: string,
	PetKey: string,
	Modifier: string?,
	Size: string?,
	Luck: number,
	Position: Vector3,
	State: "Ground" | "Fighting",
	Generation: number,
}

export type Context = {
	Services: { [string]: any },
	Random: Random,
	Ground: { [Player]: { [number]: GroundAnimal } },
	NextId: () -> number,
}

local Animals = {}

local function groundOf(context: Context, player: Player): { [number]: GroundAnimal }
	local ground = context.Ground[player]
	if not ground then
		ground = {}
		context.Ground[player] = ground
	end
	return ground
end

local function rarityIndex(petKey: string): number
	return table.find(RarityConfig.Order, PetRarity.Get(petKey) or "") or 1
end

local function announce(context: Context, player: Player, petKey: string)
	local rarityKey = PetRarity.Get(petKey) or ""
	local isBig = (table.find(RarityConfig.Order, rarityKey) or 0)
		>= (table.find(RarityConfig.Order, RevealTierConfig.AnnounceFrom) or math.huge)
	if not isBig and not PetRarity.IsAnnounced(petKey) then
		return
	end
	local pet = PetConfig.Pets[petKey]
	local rarity = RarityConfig.Rarities[rarityKey]
	if not pet or not rarity then
		return
	end
	local tier = RevealTierConfig.Tiers[rarityKey]
	local freeze = if tier then tier.FreezeSeconds else 0
	local kind = if isBig then RevealTierConfig.AnnouncementKind else AnimalDropConfig.AnnouncementKind
	local message = if isBig
		then string.format(
			RevealTierConfig.AnnouncementFormat,
			player.DisplayName,
			rarity.DisplayName,
			pet.DisplayName
		)
		else `{player.DisplayName} found {rarity.DisplayName} {pet.DisplayName}!`
	task.delay(AnimalDropConfig.LaunchSeconds + AnimalDropConfig.ShuffleSeconds + freeze, function()
		for _, other in Players:GetPlayers() do
			context.Services.NotificationService:Notify(other, kind, message, ItemIcons.Get("Pet", petKey))
		end
	end)
end

local function forcedAnimal(zoneKey: string, rarityKey: string): string?
	local home = AnimalDropConfig.Zones[zoneKey]
	if home then
		for _, animal in home.Animals do
			if animal.Rarity == rarityKey then
				return animal.PetKey
			end
		end
	end
	for _, zone in AnimalDropConfig.Zones do
		for _, animal in zone.Animals do
			if animal.Rarity == rarityKey then
				return animal.PetKey
			end
		end
	end
	return nil
end

local function remove(context: Context, player: Player, animal: GroundAnimal, isTaken: boolean)
	local ground = context.Ground[player]
	if not ground or ground[animal.Id] ~= animal then
		return
	end
	ground[animal.Id] = nil
	animal.Generation += 1
	if player.Parent then
		Packets.AnimalRemoved:FireClient(player, animal.Id, isTaken)
	end
end

local function ranAway(context: Context, player: Player, animal: GroundAnimal)
	remove(context, player, animal, false)
	local pet = PetConfig.Pets[animal.PetKey]
	context.Services.NotificationService:Notify(
		player,
		"Error",
		string.format(AnimalDropConfig.RanAwayFormat, if pet then pet.DisplayName else animal.PetKey),
		ItemIcons.Get("Pet", animal.PetKey)
	)
end

local function scheduleExpiry(context: Context, player: Player, animal: GroundAnimal, seconds: number?)
	animal.Generation += 1
	local generation = animal.Generation
	task.delay(seconds or AnimalDropConfig.GroundSeconds, function()
		if animal.Generation ~= generation then
			return
		end
		local services = context.Services
		local data = services.DataService:GetData(player)
		if data and Tutorial.IsActive(Tutorial.StepOf(data.Tutorial)) then
			scheduleExpiry(context, player, animal)
		elseif services.EnemyService:HasFight(player) then
			scheduleExpiry(context, player, animal, EggDropConfig.FightGraceSeconds)
		elseif animal.State == "Ground" then
			ranAway(context, player, animal)
		end
	end)
end

local function place(
	context: Context,
	player: Player,
	zone: string,
	petKey: string,
	modifier: string?,
	size: string?,
	luck: number,
	position: Vector3,
	origin: Vector3
)
	local data = context.Services.DataService:GetData(player)
	local index = if data then data.Index.Pets[petKey] else nil
	local isNew = (index or 0) == 0
	local rolledSize = size or PetSize.Roll(context.Random, luck)
	local ground = groundOf(context, player)
	local oldest: GroundAnimal? = nil
	local count = 0
	for _, animal in ground do
		if animal.State == "Ground" then
			count += 1
			if not oldest or animal.Id < oldest.Id then
				oldest = animal
			end
		end
	end
	if oldest and count >= AnimalDropConfig.MaxOnGround then
		ranAway(context, player, oldest)
	end
	local animal: GroundAnimal = {
		Id = context.NextId(),
		Zone = zone,
		PetKey = petKey,
		Modifier = modifier,
		Size = rolledSize,
		Luck = luck,
		Position = position,
		State = "Ground",
		Generation = 0,
	}
	ground[animal.Id] = animal
	scheduleExpiry(context, player, animal)
	Packets.AnimalDropped:FireClient(
		player,
		animal.Id,
		zone,
		petKey,
		rarityIndex(petKey),
		position,
		origin,
		luck,
		isNew,
		modifier or "",
		rolledSize or "",
		true
	)
	print(`[ZoneGeodeService] {player.Name} found {petKey} in {zone}: luck={string.format("%.2f", luck)}`)
	announce(context, player, petKey)
end

local function grant(context: Context, player: Player, animal: GroundAnimal)
	local services = context.Services
	if not services.GeodeService:HasBagRoom(player) then
		animal.State = "Ground"
		scheduleExpiry(context, player, animal)
		services.NotificationService:Notify(
			player,
			"Error",
			AnimalDropConfig.BagFullText,
			IconConfig.Backpack
		)
		return
	end
	local granted =
		services.PetService:Grant(player, animal.PetKey, animal.Modifier, 0, animal.Luck, animal.Size)
	if granted then
		remove(context, player, animal, true)
	else
		animal.State = "Ground"
		scheduleExpiry(context, player, animal)
	end
end

local function fight(context: Context, player: Player, animal: GroundAnimal)
	animal.State = "Fighting"
	animal.Generation += 1
	local isStarted = context.Services.EnemyService:RequestFight(player, animal.Zone, function(result: string)
		local ground = context.Ground[player]
		if not ground or ground[animal.Id] ~= animal then
			return
		end
		if result == "Won" or result == "Fled" then
			grant(context, player, animal)
		else
			animal.State = "Ground"
			scheduleExpiry(context, player, animal)
		end
	end)
	if not isStarted then
		animal.State = "Ground"
		scheduleExpiry(context, player, animal)
	end
end

local function autoSell(
	context: Context,
	player: Player,
	zone: string,
	petKey: string,
	modifier: string?,
	luck: number,
	position: Vector3,
	origin: Vector3
): boolean
	local services = context.Services
	local data = services.DataService:GetData(player)
	if not data or Tutorial.IsActive(Tutorial.StepOf(data.Tutorial)) then
		return false
	end
	local isNew = (data.Index.Pets[petKey] or 0) == 0
	if not AutoSell.Sells(AutoSell.LevelOf(data.Settings.AutoSellUpTo), petKey, isNew) then
		return false
	end
	local cash = PetValue.Sell(petKey, modifier)
	if cash > 0 then
		services.DataService:AdjustCash(player, cash, AnalyticsConfig.Sources.SellPets)
	end
	Packets.AnimalDropped:FireClient(
		player,
		context.NextId(),
		zone,
		petKey,
		rarityIndex(petKey),
		position,
		origin,
		luck,
		false,
		modifier or "",
		"",
		false
	)
	local pet = PetConfig.Pets[petKey]
	services.NotificationService:Notify(
		player,
		AnimalDropConfig.AutoSellKind,
		string.format(
			AnimalDropConfig.AutoSoldFormat,
			if pet then pet.DisplayName else petKey,
			NumberFormat.Compact(cash)
		),
		IconConfig.Money
	)
	print(`[ZoneGeodeService] {player.Name} auto-sold {petKey} in {zone} for {cash}`)
	return true
end

function Animals.Roll(context: Context, player: Player, broken: any): (string?, number, string?)
	local services = context.Services
	local data = services.DataService:GetData(player)
	if not data or not AnimalDropConfig.Zones[broken.Zone] then
		return nil, 1, nil
	end
	local isFirstWaiting = false
	for _, animal in groundOf(context, player) do
		isFirstWaiting = isFirstWaiting or animal.PetKey == TutorialConfig.FirstPetKey
	end
	if
		Tutorial.IsActive(Tutorial.StepOf(data.Tutorial))
		and next(data.Pets) == nil
		and not isFirstWaiting
	then
		return TutorialConfig.FirstPetKey, 1, TutorialConfig.FirstPetSize
	end
	local forcedRarity = services.GeodeService:TakeForcedRarity(player)
	local forced = if forcedRarity then forcedAnimal(broken.Zone, forcedRarity) else nil
	if forced then
		return forced, services.GeodeService:GetLuck(player), nil
	end
	local skillLuck =
		EggLuck.Effect(Roll.Luck(context.Random, broken.Skill, broken.HadMaster, broken.IsGolden))
	local isGoodChop = broken.HadMaster
		or broken.Quality == ChopQuality.Perfect
		or broken.Quality == ChopQuality.Master
	local chopLuck = if isGoodChop and services.PassService:Owns(player, "LuckyChop")
		then MonetizationConfig.LuckyChopMultiplier
		else 1
	local luck = services.GeodeService:GetLuck(player) * skillLuck * chopLuck
	return HatchOdds.RollAnimal(context.Random, broken.Zone, luck), luck, nil
end

function Animals.Drop(context: Context, player: Player, broken: any, position: Vector3)
	local petKey, luck, size = Animals.Roll(context, player, broken)
	if not petKey or not PetConfig.Pets[petKey] then
		return
	end
	local modifier = context.Services.WeatherService:RollHatchModifier(player)
	if autoSell(context, player, broken.Zone, petKey, modifier, luck, position, broken.Origin) then
		return
	end
	place(context, player, broken.Zone, petKey, modifier, size, luck, position, broken.Origin)
end

function Animals.Take(context: Context, player: Player, id: number, root: BasePart?)
	local ground = context.Ground[player]
	local animal = if ground then ground[id] else nil
	local services = context.Services
	local data = services.DataService:GetData(player)
	if not animal or animal.State ~= "Ground" or not root or not data then
		return
	end
	if not Tutorial.CanTakeGeode(Tutorial.StepOf(data.Tutorial)) then
		return
	end
	local reach = AnimalDropConfig.PromptRangeStuds + AnimalDropConfig.PromptRangeSlackStuds
	if (root.Position - animal.Position).Magnitude > reach then
		return
	end
	local zone = GeodeConfig.Geodes[animal.Zone]
	if zone and services.StatsService:GetStrength(player) < zone.StrengthRequired then
		services.NotificationService:Notify(player, "Error", EggDropConfig.TooWeakText)
		return
	end
	if not services.GeodeService:HasBagRoom(player) then
		services.NotificationService:Notify(
			player,
			"Error",
			AnimalDropConfig.BagFullText,
			IconConfig.Backpack
		)
		return
	end
	if services.EnemyService:IsKnockedOut(player, animal.Zone) then
		grant(context, player, animal)
	else
		fight(context, player, animal)
	end
end

return Animals
