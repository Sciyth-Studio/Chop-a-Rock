--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ConfettiConfig = require(ReplicatedStorage.Config.ConfettiConfig)

type Watch = {
	Path: { string },
	Trigger: string,
	IsNested: boolean?,
}

local Triggers = {}

local watches: { Watch } = {
	{ Path = { "Cannons" }, Trigger = "CannonUnlocked" },
	{ Path = { "TrainingTier" }, Trigger = "StandUpgraded" },
	{ Path = { "BaseLevel" }, Trigger = "BaseUpgraded" },
	{ Path = { "Index", "Claimed" }, Trigger = "IndexClaimed", IsNested = true },
	{ Path = { "Receipts" }, Trigger = "RobuxPurchase" },
	{ Path = { "Passes" }, Trigger = "RobuxPurchase" },
}

local function collect(value: any, prefix: string, isNested: boolean, into: { [string]: boolean })
	if type(value) ~= "table" then
		return
	end
	for key, entry in value do
		local name = prefix .. tostring(key)
		if isNested then
			collect(entry, name .. "/", false, into)
		elseif entry then
			into[name] = true
		end
	end
end

local function hasNewKey(previous: { [string]: boolean }, current: { [string]: boolean }): boolean
	for key in current do
		if not previous[key] then
			return true
		end
	end
	return false
end

function Triggers.Bind(controllers: { [string]: any }, burst: (kind: string) -> (), trove: any)
	local dataController = controllers.DataController
	if not dataController then
		return
	end
	for _, watch in watches do
		local kind = ConfettiConfig.Triggers[watch.Trigger]
		if not kind then
			continue
		end
		local lastNumber: number? = nil
		local lastKeys: { [string]: boolean }? = nil
		local connection = dataController:Observe(watch.Path, function(value: any)
			if type(value) == "number" then
				local previous = lastNumber
				lastNumber = value
				if previous and value > previous then
					burst(kind)
				end
				return
			end
			local keys: { [string]: boolean } = {}
			collect(value, "", watch.IsNested == true, keys)
			local previous = lastKeys
			lastKeys = keys
			if previous and hasNewKey(previous, keys) then
				burst(kind)
			end
		end)
		trove:Add(function()
			connection:Disconnect()
		end)
	end
end

return Triggers
