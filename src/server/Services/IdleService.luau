--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RobloxTeleportService = game:GetService("TeleportService")
local RunService = game:GetService("RunService")
local IdleConfig = require(ReplicatedStorage.Config.IdleConfig)
local Packets = require(ReplicatedStorage.Packets)
local Trove = require(ReplicatedStorage.Packages.Trove)

local IdleService = { Name = "IdleService" }

local trove = Trove.new()
local services: { [string]: any } = {}
local triedSameServer: { [Player]: boolean } = {}
local triedAnyServer: { [Player]: boolean } = {}

local function isPrivateServer(): boolean
	return game.PrivateServerId ~= "" or game.PrivateServerOwnerId ~= 0
end

local function teleport(player: Player, sameServer: boolean)
	local options = Instance.new("TeleportOptions")
	if sameServer then
		options.ServerInstanceId = game.JobId
		triedSameServer[player] = true
	else
		triedAnyServer[player] = true
	end
	options:SetTeleportData({ [IdleConfig.TeleportDataKey] = true })
	local ok, teleportError = pcall(function()
		RobloxTeleportService:TeleportAsync(game.PlaceId, { player }, options)
	end)
	options:Destroy()
	if not ok then
		warn(`[IdleService] Rejoin failed for {player.Name}: {teleportError}`)
		if sameServer and player.Parent then
			teleport(player, false)
		end
	end
end

local function onRejoinRequested(player: Player)
	if triedSameServer[player] or triedAnyServer[player] then
		return
	end
	if not services.DataService:GetData(player) then
		return
	end
	if RunService:IsStudio() then
		warn(`[IdleService] Idle rejoin requested by {player.Name}; teleports don't run in Studio`)
		return
	end
	services.TeleportService:EndActivities(player)
	services.DataService:RequestSave(player)
	task.spawn(teleport, player, not isPrivateServer())
end

local function onTeleportFailed(player: Player, result: Enum.TeleportResult, message: string)
	if not triedSameServer[player] or triedAnyServer[player] or not player.Parent then
		return
	end
	warn(`[IdleService] Same-server rejoin failed for {player.Name} ({result.Name}): {message}`)
	task.spawn(teleport, player, false)
end

local function arrivedFromIdle(player: Player): boolean
	local joinData = player:GetJoinData()
	if joinData.SourcePlaceId ~= game.PlaceId then
		return false
	end
	local teleportData: any = joinData.TeleportData
	return type(teleportData) == "table" and teleportData[IdleConfig.TeleportDataKey] == true
end

local function onPlayerLoaded(player: Player)
	if not arrivedFromIdle(player) then
		return
	end
	task.delay(IdleConfig.ArrivalNoticeDelaySeconds, function()
		if player.Parent then
			services.NotificationService:Notify(
				player,
				IdleConfig.ArrivalNoticeKind,
				IdleConfig.ArrivalNoticeText
			)
		end
	end)
end

function IdleService.Init(_self: any, registry: { [string]: any })
	services = registry
end

function IdleService.Start(_self: any)
	trove:Add(Packets.IdleRejoin.OnServerEvent:Connect(onRejoinRequested))
	trove:Add(RobloxTeleportService.TeleportInitFailed:Connect(onTeleportFailed))
	trove:Add(services.DataService.PlayerLoaded:Connect(onPlayerLoaded))
	trove:Add(Players.PlayerRemoving:Connect(function(player: Player)
		triedSameServer[player] = nil
		triedAnyServer[player] = nil
	end))
end

function IdleService.Destroy(_self: any)
	trove:Clean()
	table.clear(triedSameServer)
	table.clear(triedAnyServer)
end

return IdleService
