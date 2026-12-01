--!strict

local Assumptions = require(script.Parent.Assumptions)
local Economy = require(script.Parent.Economy)

export type Event = {
	Time: number,
	Kind: string,
	Label: string,
	Price: number?,
}

export type ZoneStats = {
	Name: string,
	EnterTime: number?,
	EnterStrength: number?,
	Seconds: number,
	TrainSeconds: number,
	ChopCash: number,
	PetCash: number,
	EndChopRate: number,
	EndPetRate: number,
	BestRock: string,
}

export type Result = {
	Events: { Event },
	Zones: { ZoneStats },
	TotalSeconds: number,
	IsFinished: boolean,
	FinalStrength: number,
	FinalCash: number,
	StandTier: number,
	AuraTier: number,
	BaseLevel: number,
}

local Simulator = {}

function Simulator.Run(): Result
	local events: { Event } = {}
	local zones: { ZoneStats } = {}
	for _, name in Assumptions.Zones do
		table.insert(zones, {
			Name = name,
			Seconds = 0,
			TrainSeconds = 0,
			ChopCash = 0,
			PetCash = 0,
			EndChopRate = 0,
			EndPetRate = 0,
			BestRock = "-",
		})
	end
	zones[1].EnterTime = 0
	zones[1].EnterStrength = 0

	local chanceCache: { [string]: { any } } = {}
	local owned: { [string]: number } = {}
	local time, cash, strength = 0, 0, 0
	local standTier, auraTier, baseLevel, zoneReached = 1, 1, 1, 1
	local rocksUnlocked = 0
	local topRock = Economy.Rocks[#Economy.Rocks]
	local isFinished = false
	local dt = Assumptions.StepSeconds

	while time < Assumptions.MaxSeconds do
		local options = Economy.NextPurchases(standTier, auraTier, baseLevel)
		while options[1] and cash >= options[1].Price do
			local buy = options[1]
			cash -= buy.Price
			if buy.Kind == "Stand" then
				standTier += 1
			elseif buy.Kind == "Aura" then
				auraTier += 1
			else
				baseLevel += 1
			end
			table.insert(events, { Time = time, Kind = buy.Kind, Label = buy.Label, Price = buy.Price })
			options = Economy.NextPurchases(standTier, auraTier, baseLevel)
		end

		while zoneReached < Economy.ZoneCount() and strength >= Economy.ZoneUnlockStrength(zoneReached + 1) do
			zoneReached += 1
			zones[zoneReached].EnterTime = time
			zones[zoneReached].EnterStrength = strength
			table.insert(events, { Time = time, Kind = "Zone", Label = `Enter {zones[zoneReached].Name}` })
		end

		local unlocked = 0
		for _, rock in Economy.Rocks do
			if rock.ZoneIndex <= zoneReached and strength >= rock.StrengthRequired then
				unlocked += 1
				if unlocked > rocksUnlocked then
					table.insert(events, { Time = time, Kind = "Rock", Label = `Can break {rock.Name}` })
				end
			end
		end
		rocksUnlocked = math.max(rocksUnlocked, unlocked)

		local rock, chopRate, rockSeconds = Economy.BestRock(strength, zoneReached)
		local petRate = Economy.PetIncome(owned, Economy.PenSlots(baseLevel))
		local stats = zones[zoneReached]
		stats.EndChopRate = chopRate
		stats.EndPetRate = petRate
		stats.BestRock = if rock then rock.Name else "-"

		if zoneReached == Economy.ZoneCount() and strength >= topRock.StrengthRequired then
			isFinished = true
			break
		end

		local nextStrength = math.huge
		for _, candidate in Economy.Rocks do
			if candidate.StrengthRequired > strength then
				nextStrength = candidate.StrengthRequired
				break
			end
		end
		local trainRate = Economy.StrengthPerSecond(standTier, auraTier)
		local trainWait = (nextStrength - strength) / trainRate
		local chopWait = if options[1] and chopRate + petRate > 0
			then (options[1].Price - cash) / (chopRate + petRate)
			else math.huge

		if rock == nil or trainWait <= chopWait then
			strength += trainRate * dt
			cash += petRate * dt
			stats.TrainSeconds += dt
		else
			cash += (chopRate + petRate) * dt
			stats.ChopCash += chopRate * dt
			local chances = chanceCache[rock.Zone]
			if not chances then
				chances = Economy.AnimalChances(rock.Zone)
				chanceCache[rock.Zone] = chances
			end
			local breaks = dt / rockSeconds
			for _, chance in chances do
				owned[chance.PetKey] = (owned[chance.PetKey] or 0) + breaks * chance.Chance
			end
		end
		stats.PetCash += petRate * dt
		stats.Seconds += dt
		time += dt
	end

	return {
		Events = events,
		Zones = zones,
		TotalSeconds = time,
		IsFinished = isFinished,
		FinalStrength = strength,
		FinalCash = cash,
		StandTier = standTier,
		AuraTier = auraTier,
		BaseLevel = baseLevel,
	}
end

return Simulator
