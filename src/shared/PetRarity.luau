--!strict

local AnimalDropConfig = require(script.Parent.Config.AnimalDropConfig)
local PetConfig = require(script.Parent.Config.PetConfig)

local PetRarity = {}

local ladder: { [string]: string } = {}
local zones: { [string]: string } = {}
for zoneKey, zone in AnimalDropConfig.Zones do
	for _, animal in zone.Animals do
		ladder[animal.PetKey] = animal.Rarity
		zones[animal.PetKey] = zoneKey
	end
end

function PetRarity.IsAnimalMode(): boolean
	return AnimalDropConfig.DropMode == "Animal"
end

function PetRarity.Get(petKey: string): string?
	if PetRarity.IsAnimalMode() and ladder[petKey] then
		return ladder[petKey]
	end
	local pet = PetConfig.Pets[petKey]
	return if pet then pet.Rarity else nil
end

function PetRarity.LadderOf(petKey: string): string?
	return ladder[petKey]
end

function PetRarity.ZoneOf(petKey: string): string?
	return zones[petKey]
end

function PetRarity.IsAnnounced(petKey: string): boolean
	local zoneKey = zones[petKey]
	local zone = if zoneKey then AnimalDropConfig.Zones[zoneKey] else nil
	if not zone then
		return false
	end
	for index, animal in zone.Animals do
		if animal.PetKey == petKey then
			return index > #zone.Animals - AnimalDropConfig.AnnounceTopCount
		end
	end
	return false
end

return table.freeze(PetRarity)
