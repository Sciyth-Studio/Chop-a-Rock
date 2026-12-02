--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CannonConfig = require(ReplicatedStorage.Config.CannonConfig)
local TeleportConfig = require(ReplicatedStorage.Config.TeleportConfig)
local Tutorial = require(ReplicatedStorage.Tutorial)
local TutorialConfig = require(ReplicatedStorage.Config.TutorialConfig)
local Targets = require(script.Parent.Targets)

export type Hint = {
	Button: GuiObject,
	Text: string,
}

local Teleports = {}

local getData: () -> any = function()
	return nil
end

local function equippedCannon(): CannonConfig.Cannon?
	local data = getData()
	local key = if type(data) == "table" then data.EquippedCannon else nil
	local owned = if type(data) == "table" then data.Cannons else nil
	if type(key) ~= "string" or type(owned) ~= "table" or not owned[key] then
		return nil
	end
	for _, cannon in CannonConfig.Cannons do
		if cannon.Key == key then
			return cannon
		end
	end
	return nil
end

local function markerCFrame(name: string): CFrame?
	local folder = workspace:FindFirstChild(TeleportConfig.PointsFolderName)
	local marker = if folder then folder:FindFirstChild(name) else nil
	return if marker and marker:IsA("BasePart") then marker.CFrame else nil
end

local function isForestGate(id: string): boolean
	return id == TutorialConfig.ZoneTeleport
		and not (id == TeleportConfig.LaunchId and equippedCannon() ~= nil)
end

local function labelFor(id: string): string
	for _, destination in TeleportConfig.Destinations do
		if destination.Id == id then
			return destination.Label
		end
	end
	return id
end

local function destinationFor(step: number): string?
	if Tutorial.IsTraining(step) or step == Tutorial.Place or step == Tutorial.TrainAura then
		return "Base"
	elseif step == Tutorial.BuyAura then
		return TutorialConfig.AuraTeleport
	end
	return nil
end

function Teleports.IsOutsideForest(): boolean
	local from = Targets.RootPosition()
	local gate = markerCFrame(TutorialConfig.ForestGateMarker)
	return from ~= nil and gate ~= nil and (from - gate.Position):Dot(gate.LookVector) < 0
end

local function landingFor(id: string): CFrame?
	if id == "Base" then
		local plot = Targets.OwnPlot()
		local spawn = if plot then plot:FindFirstChild(TeleportConfig.BaseSpawnName, true) else nil
		return if spawn and spawn:IsA("BasePart") then spawn.CFrame else nil
	end
	local cannon = if id == TeleportConfig.LaunchId then equippedCannon() else nil
	if cannon then
		return markerCFrame(cannon.Marker)
	end
	for _, destination in TeleportConfig.Destinations do
		if destination.Id == id then
			return markerCFrame(destination.Marker)
		end
	end
	return nil
end

local function isBehind(position: Vector3, landing: CFrame): boolean
	return (position - landing.Position):Dot(landing.LookVector) < 0
end

local function flatDistance(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

local function isShown(button: GuiObject): boolean
	local screen = button:FindFirstAncestorOfClass("ScreenGui")
	if not screen or not screen.Enabled then
		return false
	end
	local current: Instance? = button
	while current and current ~= screen do
		if current:IsA("GuiObject") and not current.Visible then
			return false
		end
		current = current.Parent
	end
	return button.AbsoluteSize.X > 1 and button.AbsoluteSize.Y > 1
end

local function barButton(name: string): GuiObject?
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local bar = if playerGui then playerGui:FindFirstChild(TutorialConfig.TeleportBarScreen) else nil
	local button = if bar then bar:FindFirstChild(name, true) else nil
	return if button and button:IsA("GuiObject") and isShown(button) then button else nil
end

local function shopsFanOpen(): boolean
	local fanSettings = TeleportConfig.ShopFan
	local shops = barButton(fanSettings.Button .. TeleportConfig.ButtonSuffix)
	local fan = if shops then shops:FindFirstChild(fanSettings.FanName) else nil
	return fan ~= nil and fan:IsA("GuiObject") and fan.Visible
end

function Teleports.Bind(source: () -> any)
	getData = source
end

function Teleports.For(step: number, target: Targets.Target?, verb: string, isForced: boolean?): Hint?
	local id = destinationFor(step)
	return if id then Teleports.ForDestination(id, target, verb, isForced) else nil
end

function Teleports.DestinationFor(step: number): string?
	return destinationFor(step)
end

function Teleports.IsWorthUsing(id: string?, target: Targets.Target?): boolean
	local from = Targets.RootPosition()
	local landing = if id then landingFor(id) else nil
	if not id or not target or not from or not landing then
		return false
	end
	local saved = flatDistance(from, target.Position) - flatDistance(landing.Position, target.Position)
	local isOutsideZone = isForestGate(id) and isBehind(from, landing)
	return isOutsideZone
		or saved >= TutorialConfig.TeleportSavingStuds * TutorialConfig.CameraTurnTeleportShare
end

function Teleports.ForDestination(
	id: string?,
	target: Targets.Target?,
	verb: string,
	isForced: boolean?
): Hint?
	local from = Targets.RootPosition()
	local landing = if id then landingFor(id) else nil
	if not id or not target or not from or not landing then
		return nil
	end
	local saved = flatDistance(from, target.Position) - flatDistance(landing.Position, target.Position)
	local isOutsideZone = isForestGate(id) and isBehind(from, landing)
	if saved < TutorialConfig.TeleportSavingStuds and not isOutsideZone and not (isForced and saved > 0) then
		return nil
	end
	local fanSettings = TeleportConfig.ShopFan
	if table.find(fanSettings.Options, id) then
		if shopsFanOpen() then
			local option = barButton(id .. fanSettings.OptionSuffix)
			return if option then { Button = option, Text = `{verb} {id}!` } else nil
		end
		local shops = barButton(fanSettings.Button .. TeleportConfig.ButtonSuffix)
		return if shops then { Button = shops, Text = `{verb} Shops!` } else nil
	end
	local button = barButton(id .. TeleportConfig.ButtonSuffix)
	return if button then { Button = button, Text = `{verb} {labelFor(id)}!` } else nil
end

return Teleports
