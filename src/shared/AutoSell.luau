--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PetRarity = require(ReplicatedStorage.PetRarity)
local RarityConfig = require(ReplicatedStorage.Config.RarityConfig)

local AutoSell = {}

local choices: { string } = {}
for _, rarityKey in RarityConfig.Order do
	local rarity = RarityConfig.Rarities[rarityKey]
	if not rarity or rarity.HiddenUntilFound then
		break
	end
	table.insert(choices, rarityKey)
end

AutoSell.Choices = table.freeze(choices)
AutoSell.MaxLevel = #choices

function AutoSell.LevelOf(value: any): number
	if type(value) ~= "number" or value ~= value then
		return 0
	end
	return math.clamp(math.floor(value), 0, AutoSell.MaxLevel)
end

function AutoSell.Next(level: number): number
	return if level >= AutoSell.MaxLevel then 0 else level + 1
end

function AutoSell.Sells(level: number, petKey: string, isNew: boolean): boolean
	if level <= 0 or isNew then
		return false
	end
	local index = table.find(RarityConfig.Order, PetRarity.Get(petKey) or "")
	return index ~= nil and index <= level
end

return table.freeze(AutoSell)
