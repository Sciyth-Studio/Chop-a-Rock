--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local IconConfig = require(ReplicatedStorage.Config.IconConfig)
local AnalyticsConfig = require(ReplicatedStorage.Config.AnalyticsConfig)
local PetConfig = require(ReplicatedStorage.Config.PetConfig)
local PedestalSlots = require(ReplicatedStorage.PedestalSlots)
local Types = require(script.Parent.Types)

local Placement = {}

local function setSlot(context: Types.Context, player: Player, petId: string, slot: number?)
	local replica = context.Services.DataService:GetReplica(player)
	if replica then
		replica:Set({ "Pets", petId, "Slot" }, slot)
	end
end

local function isBossPet(petKey: string): boolean
	local config = PetConfig.Pets[petKey]
	return config ~= nil and config.BossPet == true
end

local function bossPetPlaced(data: any): boolean
	for _, pet in data.Pets do
		if pet.Slot ~= nil and isBossPet(pet.Key) then
			return true
		end
	end
	return false
end

function Placement.Sanitize(context: Types.Context, player: Player)
	local data = context.Services.DataService:GetData(player)
	if not data then
		return
	end
	local bossSeen = false
	local taken: { [number]: boolean } = {}
	local ids: { string } = {}
	for id in data.Pets do
		table.insert(ids, id)
	end
	table.sort(ids, function(a: string, b: string)
		return (tonumber(a) or 0) < (tonumber(b) or 0)
	end)
	for _, id in ids do
		local slot = data.Pets[id].Slot
		if slot == nil then
			continue
		end
		local boss = isBossPet(data.Pets[id].Key)
		if taken[slot] or not PedestalSlots.IsUnlocked(data.PedestalSlots, slot) or (boss and bossSeen) then
			setSlot(context, player, id, nil)
		else
			taken[slot] = true
			bossSeen = bossSeen or boss
		end
	end
end

function Placement.FreeSlot(data: any): number?
	local placed = PedestalSlots.Placed(data.Pets)
	for _, slot in PedestalSlots.Unlocked(data.PedestalSlots) do
		if not placed[slot] then
			return slot
		end
	end
	return nil
end

function Placement.Place(context: Types.Context, player: Player, petId: string?): boolean
	local data = context.Services.DataService:GetData(player)
	local pet = if data and petId then data.Pets[petId] else nil
	if not data or not petId or not pet or pet.Slot ~= nil or not PetConfig.Pets[pet.Key] then
		return false
	end
	if isBossPet(pet.Key) and bossPetPlaced(data) then
		context.Services.NotificationService:Notify(player, "Error", "Only one Boss Pet can be placed!")
		return false
	end
	local slot = Placement.FreeSlot(data)
	if not slot then
		return false
	end
	setSlot(context, player, petId, slot)
	return true
end

function Placement.PickUp(context: Types.Context, player: Player, slot: number): boolean
	local data = context.Services.DataService:GetData(player)
	local petId = if data then PedestalSlots.Placed(data.Pets)[slot] else nil
	if not petId then
		return false
	end
	setSlot(context, player, petId, nil)
	return true
end

function Placement.EquipBest(context: Types.Context, player: Player): boolean
	local services = context.Services
	local data = services.DataService:GetData(player)
	if not data then
		return false
	end
	local unlocked = PedestalSlots.Unlocked(data.PedestalSlots)
	local ids: { string } = {}
	for id, pet in data.Pets do
		if PetConfig.Pets[pet.Key] then
			table.insert(ids, id)
		end
	end
	table.sort(ids, function(a: string, b: string)
		local petA, petB = data.Pets[a], data.Pets[b]
		local rateA, rateB = services.PetService:GetRate(petA), services.PetService:GetRate(petB)
		if rateA ~= rateB then
			return rateA > rateB
		end
		if (petA.Slot ~= nil) ~= (petB.Slot ~= nil) then
			return petA.Slot ~= nil
		end
		return (tonumber(a) or 0) < (tonumber(b) or 0)
	end)
	local chosen: { [string]: boolean } = {}
	local picked: { string } = {}
	local bossChosen = false
	for _, id in ids do
		if #picked >= #unlocked then
			break
		end
		local boss = isBossPet(data.Pets[id].Key)
		if not (boss and bossChosen) then
			chosen[id] = true
			table.insert(picked, id)
			bossChosen = bossChosen or boss
		end
	end
	local occupied: { [number]: boolean } = {}
	for id, pet in data.Pets do
		if pet.Slot ~= nil then
			if chosen[id] and table.find(unlocked, pet.Slot) then
				occupied[pet.Slot] = true
			else
				setSlot(context, player, id, nil)
			end
		end
	end
	for _, id in picked do
		if data.Pets[id].Slot == nil then
			for _, slot in unlocked do
				if not occupied[slot] then
					occupied[slot] = true
					setSlot(context, player, id, slot)
					break
				end
			end
		end
	end
	return true
end

function Placement.BuySlot(context: Types.Context, player: Player): boolean
	local services = context.Services
	local data = services.DataService:GetData(player)
	if not data then
		return false
	end
	local slot, price = PedestalSlots.Next(data.PedestalSlots)
	if not slot or not price then
		return false
	end
	if data.Cash < price then
		services.NotificationService:Notify(player, "Error", "Not enough money!", IconConfig.Money)
		return false
	end
	if
		not services.DataService:AdjustCash(
			player,
			-price,
			AnalyticsConfig.Sinks.PedestalSlot,
			tostring(slot)
		)
	then
		return false
	end
	services.DataService:Set(player, { "PedestalSlots" }, data.PedestalSlots + 1)
	services.NotificationService:Notify(player, "Purchase", "New pedestal!")
	return true
end

return Placement
