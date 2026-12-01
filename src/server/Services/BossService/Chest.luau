--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AnimalDropConfig = require(ReplicatedStorage.Config.AnimalDropConfig)
local BossChestConfig = require(ReplicatedStorage.Config.BossChestConfig)
local GeodeConfig = require(ReplicatedStorage.Config.GeodeConfig)

export type Reward = {
	Kind: number,
	Key: string,
	Count: number,
}

local Chest = {}

function Chest.Roll(random: Random, eggKey: string): Reward
	local hasEgg = GeodeConfig.Geodes[eggKey] ~= nil
	local total = 0
	for _, entry in BossChestConfig.Pool do
		if entry.Kind ~= BossChestConfig.Kinds.Egg or hasEgg then
			total += entry.Weight
		end
	end
	local roll = random:NextNumber() * total
	for _, entry in BossChestConfig.Pool do
		if entry.Kind == BossChestConfig.Kinds.Egg and not hasEgg then
			continue
		end
		roll -= entry.Weight
		if roll <= 0 then
			if entry.Kind == BossChestConfig.Kinds.Egg and AnimalDropConfig.DropMode == "Animal" then
				return {
					Kind = BossChestConfig.Kinds.Pet,
					Key = GeodeConfig.Geodes[eggKey].Pets[1].PetKey,
					Count = 1,
				}
			elseif entry.Kind == BossChestConfig.Kinds.Egg then
				return { Kind = entry.Kind, Key = eggKey, Count = entry.Count }
			elseif entry.IsEach then
				return { Kind = entry.Kind, Key = BossChestConfig.EachKey, Count = entry.Count }
			end
			return {
				Kind = entry.Kind,
				Key = entry.Keys[random:NextInteger(1, #entry.Keys)],
				Count = entry.Count,
			}
		end
	end
	return { Kind = BossChestConfig.Kinds.Potion, Key = "Luck", Count = 3 }
end

function Chest.Grant(services: { [string]: any }, player: Player, reward: Reward): boolean
	if reward.Kind == BossChestConfig.Kinds.Pet then
		return services.PetService:GrantOrQueue(player, reward.Key)
	end
	if reward.Kind == BossChestConfig.Kinds.Egg then
		return services.GeodeService:GrantGeodes(player, reward.Key, reward.Count)
	elseif reward.Key == BossChestConfig.EachKey then
		local granted = false
		for _, entry in BossChestConfig.Pool do
			if entry.IsEach then
				for _, key in entry.Keys do
					granted = services.PotionService:Grant(player, key, reward.Count) or granted
				end
			end
		end
		return granted
	end
	return services.PotionService:Grant(player, reward.Key, reward.Count)
end

return Chest
