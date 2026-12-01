--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AnimalDropConfig = require(ReplicatedStorage.Config.AnimalDropConfig)
local MonetizationConfig = require(ReplicatedStorage.Config.MonetizationConfig)

export type Flags = {
	HasLuck: boolean?,
	AnimalOnly: boolean?,
	EggOnly: boolean?,
	RestrictedOnly: boolean?,
}

local ShopRules = {}

local EGG_ONLY: Flags = { HasLuck = true, EggOnly = true }
local NONE: Flags = {}

function ShopRules.IsAnimalMode(): boolean
	return AnimalDropConfig.DropMode == "Animal"
end

function ShopRules.IsRestricted(player: Player): boolean
	return player:GetAttribute(MonetizationConfig.RandomItemsRestrictedAttribute) == true
end

function ShopRules.Shows(flags: Flags, isRestricted: boolean): boolean
	local isAnimal = ShopRules.IsAnimalMode()
	if flags.AnimalOnly and not isAnimal then
		return false
	elseif flags.EggOnly and isAnimal then
		return false
	elseif flags.HasLuck and isRestricted then
		return false
	elseif flags.RestrictedOnly and not isRestricted then
		return false
	end
	return true
end

function ShopRules.PassFor(key: string): MonetizationConfig.Pass?
	for _, pass in MonetizationConfig.Passes do
		if pass.Key == key then
			return pass
		end
	end
	return nil
end

function ShopRules.VipFor(isRestricted: boolean): MonetizationConfig.Pass?
	local plain = ShopRules.PassFor(MonetizationConfig.Vip.PassKey)
	local luckFree = ShopRules.PassFor(MonetizationConfig.Vip.LuckFreePassKey)
	if isRestricted and luckFree and luckFree.GamepassId then
		return luckFree
	end
	return plain
end

function ShopRules.GiftFlags(gift: MonetizationConfig.Gift): Flags
	if gift.Kind == "Lucky" then
		return EGG_ONLY
	elseif gift.Kind == "Pass" then
		local pass = ShopRules.PassFor(gift.Target)
		return if pass then pass else NONE
	elseif gift.Kind == "Boost" then
		for _, boost in MonetizationConfig.Boosts do
			if boost.Key == gift.Target then
				return boost
			end
		end
	end
	return NONE
end

function ShopRules.GiftShows(gift: MonetizationConfig.Gift, isRestricted: boolean): boolean
	return gift.ProductId ~= nil and ShopRules.Shows(ShopRules.GiftFlags(gift), isRestricted)
end

return table.freeze(ShopRules)
