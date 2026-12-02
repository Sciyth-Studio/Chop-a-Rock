--!strict

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packets = require(ReplicatedStorage.Packets)
local TeleportConfig = require(ReplicatedStorage.Config.TeleportConfig)
local Trove = require(ReplicatedStorage.Packages.Trove)

local TeleportService = { Name = "TeleportService" }

local trove = Trove.new()
local services: { [string]: any } = {}
local destinations: { [string]: TeleportConfig.Destination } = {}
local lastTeleport: { [Player]: number } = {}
local baseDestination: TeleportConfig.Destination? = nil

local function findTarget(player: Player, destination: TeleportConfig.Destination): BasePart?
	if destination.IsBase then
		local plot = services.BaseService:GetPlot(player)
		local arrival = if plot then plot:FindFirstChild(TeleportConfig.BaseArrivalName, true) else nil
		if arrival and arrival:IsA("BasePart") then
			return arrival
		end
		return services.BaseService:GetSpawn(player)
	end
	local folder = workspace:FindFirstChild(TeleportConfig.PointsFolderName)
	local marker = if folder then folder:FindFirstChild(destination.Marker) else nil
	return if marker and marker:IsA("BasePart") then marker else nil
end

local function groundHeight(position: Vector3, character: Model): number?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local origin = position + Vector3.yAxis * TeleportConfig.SignRayHeight
	local hit = workspace:Raycast(origin, Vector3.yAxis * -TeleportConfig.SignRayHeight * 2, params)
	return if hit then hit.Position.Y else nil
end

local function signLanding(player: Player, tag: string, character: Model, standHeight: number): CFrame?
	local plot = services.BaseService:GetPlot(player)
	if not plot then
		return nil
	end
	for _, sign in CollectionService:GetTagged(tag) do
		if not sign:IsDescendantOf(plot) then
			continue
		end
		local board = sign:FindFirstChild(TeleportConfig.SignBoardName)
		local boardCFrame = if board and board:IsA("BasePart")
			then board.CFrame
			elseif sign:IsA("Model") then sign:GetPivot()
			elseif sign:IsA("BasePart") then sign.CFrame
			else nil
		if not boardCFrame then
			continue
		end
		local front = boardCFrame.LookVector * Vector3.new(1, 0, 1)
		if front.Magnitude < 1e-3 then
			continue
		end
		front = front.Unit
		local spot = boardCFrame.Position + front * TeleportConfig.SignStandStuds
		local ground = groundHeight(spot, character)
		if not ground then
			continue
		end
		local position = Vector3.new(spot.X, ground + standHeight, spot.Z)
		return CFrame.lookAt(position, position - front)
	end
	return nil
end

local function endActivities(player: Player)
	services.RockService:EndSession(player)
	services.DiamondRockService:EndSession(player)
	services.BossService:EndSession(player)
	services.TrainingService:Stop(player)
	Packets.ChopEnded:FireClient(player)
end

local function onTeleport(player: Player, destinationId: string)
	local destination = destinations[destinationId]
	local signTag = TeleportConfig.SignLandings[destinationId]
	if (not destination and not signTag) or not services.DataService:GetData(player) then
		return
	end
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not character or not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return
	end
	if services.CannonService:IsLaunching(player) then
		return
	end
	local now = os.clock()
	local last = lastTeleport[player]
	if last and now - last < TeleportConfig.CooldownSeconds then
		return
	end
	if
		destination
		and destination.Id == TeleportConfig.LaunchId
		and services.CannonService:LaunchEquipped(player)
	then
		lastTeleport[player] = now
		return
	end
	local standHeight = humanoid.HipHeight + root.Size.Y / 2
	local destinationCFrame: CFrame? = nil
	if signTag then
		destinationCFrame = signLanding(player, signTag, character, standHeight)
	end
	if not destinationCFrame then
		local fallback = destination or baseDestination
		local target = if fallback then findTarget(player, fallback) else nil
		if target then
			destinationCFrame = target.CFrame * CFrame.new(0, target.Size.Y / 2 + standHeight, 0)
		end
	end
	if not destinationCFrame then
		warn(`[TeleportService] No target for destination {destinationId}`)
		return
	end
	lastTeleport[player] = now
	endActivities(player)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	task.spawn(function()
		local streamed, streamError = pcall(function()
			player:RequestStreamAroundAsync(destinationCFrame.Position, TeleportConfig.StreamTimeoutSeconds)
		end)
		if not streamed then
			warn(`[TeleportService] Stream request failed: {streamError}`)
		end
	end)
	services.GeodeFallService:AllowMove(player)
	character:PivotTo(destinationCFrame)
end

function TeleportService.EndActivities(_self: any, player: Player)
	endActivities(player)
end

function TeleportService.Init(_self: any, registry: { [string]: any })
	services = registry
	for _, destination in TeleportConfig.Destinations do
		destinations[destination.Id] = destination
		if destination.IsBase then
			baseDestination = destination
		end
	end
end

function TeleportService.Start(_self: any)
	trove:Add(Packets.Teleport.OnServerEvent:Connect(onTeleport))
	trove:Add(Players.PlayerRemoving:Connect(function(player: Player)
		lastTeleport[player] = nil
	end))
end

function TeleportService.Destroy(_self: any)
	trove:Clean()
	table.clear(lastTeleport)
	table.clear(destinations)
	baseDestination = nil
end

return TeleportService
