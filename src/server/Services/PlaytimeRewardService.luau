--!strict

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local IconConfig = require(ReplicatedStorage.Config.IconConfig)
local PlaytimeRewardConfig = require(ReplicatedStorage.Config.PlaytimeRewardConfig)
local CashPack = require(ReplicatedStorage.Utils.CashPack)
local Packets = require(ReplicatedStorage.Packets)
local Trove = require(ReplicatedStorage.Packages.Trove)
local Analytics = require(ServerScriptService.Utils.Analytics)

local PlaytimeRewardService = { Name = "PlaytimeRewardService" }

type Session = {
	FunnelId: string,
	Notified: { [number]: boolean },
	Claiming: boolean,
}

local services: { [string]: any } = {}
local trove = Trove.new()
local sessions: { [Player]: Session } = {}
local rewards = PlaytimeRewardConfig.Rewards
local results = PlaytimeRewardConfig.Results

local function now(): number
	return os.time()
end

local function getState(player: Player): any
	local data = services.DataService:GetData(player)
	return if data then data.PlaytimeRewards else nil
end

local function elapsedFor(state: any): number
	return math.max(0, now() - state.StartedAt)
end

local function cashFor(player: Player, data: any, item: PlaytimeRewardConfig.Item): number
	local rate = services.PedestalService:GetIncomeRate(player)
	local fromPets = if type(rate) == "number"
			and rate == rate
			and rate > 0
		then math.floor(rate * (item.PetMinutes or 0) * 60)
		else 0
	local floor = CashPack.GeodeValue(item.MinGeodes or 0, data.PeakStrength)
	return math.max(fromPets, floor)
end

local function rewardCash(player: Player, data: any, reward: PlaytimeRewardConfig.Reward): number
	local total = 0
	for _, item in reward.Items do
		if item.Kind == "Cash" then
			total += cashFor(player, data, item)
		end
	end
	return total
end

local function refreshCash(player: Player)
	local data = services.DataService:GetData(player)
	if not data then
		return
	end
	for index, reward in rewards do
		local cash = rewardCash(player, data, reward)
		local attribute = PlaytimeRewardConfig.CashAttributePrefix .. index
		local value = if cash > 0 then cash else nil
		if player:GetAttribute(attribute) ~= value then
			player:SetAttribute(attribute, value)
		end
	end
end

local function startSession(player: Player, data: any)
	local state = data.PlaytimeRewards
	local time = now()
	local isResumed = state.StartedAt > 0
		and state.LastAt > 0
		and time - state.LastAt <= PlaytimeRewardConfig.RejoinGraceSeconds
	local session: Session = { FunnelId = HttpService:GenerateGUID(false), Notified = {}, Claiming = false }
	if isResumed then
		local carried = math.max(0, state.LastAt - state.StartedAt)
		services.DataService:Set(player, { "PlaytimeRewards", "StartedAt" }, time - carried)
		for index in rewards do
			if state.Claimed[tostring(index)] then
				session.Notified[index] = true
			end
		end
	else
		services.DataService:Set(player, { "PlaytimeRewards", "StartedAt" }, time)
		services.DataService:Set(player, { "PlaytimeRewards", "Claimed" }, {})
	end
	sessions[player] = session
	refreshCash(player)
end

local function grant(player: Player, data: any, index: number, reward: PlaytimeRewardConfig.Reward)
	for _, item in reward.Items do
		if item.Kind == "Cash" then
			local cash = cashFor(player, data, item)
			if cash > 0 then
				services.DataService:AdjustCash(player, cash, PlaytimeRewardConfig.CashFlow, `Reward{index}`)
			end
		elseif item.Kind == "Potion" and item.Potion then
			services.PotionService:Grant(player, item.Potion, item.Amount or 1)
		elseif item.Kind == "Boost" and item.Boost then
			services.BoostService:AddPersonal(player, item.Boost, item.Seconds or 0)
		end
	end
end

local function claim(player: Player, index: number): string
	local reward = rewards[index]
	local data = services.DataService:GetData(player)
	local session = sessions[player]
	if not reward or not data or not session then
		return results.Failed
	end
	local state = data.PlaytimeRewards
	local key = tostring(index)
	if state.Claimed[key] then
		return results.AlreadyClaimed
	end
	if elapsedFor(state) < reward.Minutes * 60 - PlaytimeRewardConfig.ClaimToleranceSeconds then
		return results.NotReady
	end
	services.DataService:Set(player, { "PlaytimeRewards", "Claimed", key }, true)
	session.Notified[index] = true
	grant(player, data, index, reward)
	Analytics.LogFunnelStep(player, PlaytimeRewardConfig.Funnel, session.FunnelId, index)
	return results.Claimed
end

local function step()
	for player, session in sessions do
		local state = getState(player)
		if not state then
			continue
		end
		local elapsed = elapsedFor(state)
		for index, reward in rewards do
			if not session.Notified[index] and elapsed >= reward.Minutes * 60 then
				session.Notified[index] = true
				if not state.Claimed[tostring(index)] then
					services.NotificationService:Notify(
						player,
						PlaytimeRewardConfig.NoticeKind,
						PlaytimeRewardConfig.Texts.ReadyNotice,
						IconConfig.Gift
					)
				end
			end
		end
		refreshCash(player)
	end
end

function PlaytimeRewardService.AddMinutes(_self: any, player: Player, minutes: number): boolean
	local state = getState(player)
	local session = sessions[player]
	if not state or not session then
		return false
	end
	if minutes <= 0 then
		session.Notified = {}
		services.DataService:Set(player, { "PlaytimeRewards", "Claimed" }, {})
		services.DataService:Set(player, { "PlaytimeRewards", "StartedAt" }, now())
		return true
	end
	local started = math.max(0, state.StartedAt - math.floor(minutes * 60))
	services.DataService:Set(player, { "PlaytimeRewards", "StartedAt" }, started)
	return true
end

function PlaytimeRewardService.GetElapsed(_self: any, player: Player): number
	local state = getState(player)
	return if state then elapsedFor(state) else 0
end

function PlaytimeRewardService.Init(_self: any, registry: { [string]: any })
	services = registry
end

function PlaytimeRewardService.Start(_self: any)
	Packets.ClaimPlaytimeReward.OnServerInvoke = function(player: Player, index: number): string
		local session = sessions[player]
		if not session or session.Claiming or type(index) ~= "number" or index % 1 ~= 0 then
			return results.Failed
		end
		session.Claiming = true
		local ok, result = pcall(claim, player, index)
		session.Claiming = false
		if not ok then
			warn(`[PlaytimeRewardService] Claim failed: {result}`)
			return results.Failed
		end
		return result
	end

	services.DataService.PlayerLoaded:Connect(function(player: Player, data: any)
		startSession(player, data)
	end)
	services.DataService.PlayerReleasing:Connect(function(player: Player, data: any)
		local state = data.PlaytimeRewards
		if type(state) == "table" and type(state.StartedAt) == "number" and state.StartedAt > 0 then
			state.LastAt = now()
		end
		sessions[player] = nil
	end)

	trove:Add(task.spawn(function()
		while true do
			task.wait(PlaytimeRewardConfig.TickSeconds)
			local ok, err = pcall(function()
				step()
			end)
			if not ok then
				warn(`[PlaytimeRewardService] Tick failed: {err}`)
			end
		end
	end))
end

function PlaytimeRewardService.Destroy(_self: any)
	Packets.ClaimPlaytimeReward.OnServerInvoke = nil
	trove:Destroy()
end

return PlaytimeRewardService
