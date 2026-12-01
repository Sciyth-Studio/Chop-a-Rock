--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packets = require(ReplicatedStorage.Packets)
local RockBreakConfig = require(ReplicatedStorage.Config.RockBreakConfig)

export type Rock = {
	Kind: number,
	SpawnClock: number,
	X: number,
	Y: number,
}

export type Session = {
	Rocks: { [number]: Rock },
	NextId: number,
	NextSpawnClock: number,
	LastTapClock: number,
	Random: Random,
}

local RockBreak = {}

local totalWeight = 0
for _, kind in RockBreakConfig.Kinds do
	totalWeight += kind.Weight
end

function RockBreak.new(now: number): Session
	return {
		Rocks = {},
		NextId = 0,
		NextSpawnClock = now + RockBreakConfig.FirstSpawnSeconds,
		LastTapClock = 0,
		Random = Random.new(),
	}
end

local function pickKind(rng: Random): number
	local roll = rng:NextNumber(0, totalWeight)
	for index, kind in RockBreakConfig.Kinds do
		roll -= kind.Weight
		if roll <= 0 then
			return index
		end
	end
	return #RockBreakConfig.Kinds
end

local function pickSpot(session: Session): (number, number)
	local rng = session.Random
	local x, y = 0.5, 0.5
	for _ = 1, RockBreakConfig.SpawnTries do
		x = rng:NextNumber(RockBreakConfig.MinX, RockBreakConfig.MaxX)
		y = rng:NextNumber(RockBreakConfig.MinY, RockBreakConfig.MaxY)
		local isClear = true
		for _, rock in session.Rocks do
			if
				math.abs(rock.X - x) < RockBreakConfig.MinSpacing
				and math.abs(rock.Y - y) < RockBreakConfig.MinSpacing
			then
				isClear = false
				break
			end
		end
		if isClear then
			break
		end
	end
	return x, y
end

local function lifetime(rock: Rock): number
	return RockBreakConfig.Kinds[rock.Kind].LifetimeSeconds + RockBreakConfig.LatencySlackSeconds
end

function RockBreak.Step(player: Player, session: Session, now: number)
	local alive = 0
	for id, rock in session.Rocks do
		if now - rock.SpawnClock > lifetime(rock) then
			session.Rocks[id] = nil
		else
			alive += 1
		end
	end
	if now < session.NextSpawnClock then
		return
	end
	local jitter = RockBreakConfig.SpawnJitterSeconds
	session.NextSpawnClock = now
		+ RockBreakConfig.SpawnIntervalSeconds
		+ session.Random:NextNumber(-jitter, jitter)
	if alive >= RockBreakConfig.MaxAliveRocks then
		return
	end
	session.NextId = session.NextId % RockBreakConfig.MaxIds + 1
	local id = session.NextId
	local kind = pickKind(session.Random)
	local x, y = pickSpot(session)
	session.Rocks[id] = { Kind = kind, SpawnClock = now, X = x, Y = y }
	Packets.TrainingRockSpawn:FireClient(player, id, kind, x, y)
end

function RockBreak.Tap(session: Session, id: number, now: number): number?
	local rock = session.Rocks[id]
	if not rock then
		return nil
	end
	local age = now - rock.SpawnClock
	if age < RockBreakConfig.MinTapSeconds or age > lifetime(rock) then
		return nil
	end
	if now - session.LastTapClock < RockBreakConfig.MinTapGapSeconds then
		return nil
	end
	session.LastTapClock = now
	session.Rocks[id] = nil
	return RockBreakConfig.Kinds[rock.Kind].Multiplier
end

return RockBreak
