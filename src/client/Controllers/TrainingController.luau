--!strict

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Packets = require(ReplicatedStorage.Packets)
local TrainingConfig = require(ReplicatedStorage.Config.TrainingConfig)
local TrainingMinigameConfig = require(ReplicatedStorage.Config.TrainingMinigameConfig)
local Trove = require(ReplicatedStorage.Packages.Trove)

type TroveInstance = typeof(Trove.new())

local STOP_ACTION = "TrainingStop"
local HINT_SCREEN = "TrainingHint"
local MINIGAME_SCREEN = "TrainingMinigame"
local ROCK_BREAK_SCREEN = "RockBreak"

local uiController: any = nil
local isTraining = false
local hasChopped = false
local lastChopClock = 0
local moveWatch: RBXScriptConnection? = nil
local controls: any = nil

local function getControls(): any
	if controls then
		return controls
	end
	local playerScripts = Players.LocalPlayer:FindFirstChild("PlayerScripts")
	local playerModule = playerScripts and playerScripts:FindFirstChild("PlayerModule")
	if playerModule and playerModule:IsA("ModuleScript") then
		local ok, module = pcall(require, playerModule)
		if ok and module then
			controls = module:GetControls()
		end
	end
	return controls
end

local function moveInput(): number
	local playerControls = getControls()
	if playerControls then
		return playerControls:GetMoveVector().Magnitude
	end
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return if humanoid then humanoid.MoveDirection.Magnitude else 0
end

-- Pushing the stick or WASD stops training, but only once the move input has been let go after
-- training started, so walking into the board while holding forward doesn't stop it at once.
local function watchMovement()
	if moveWatch then
		moveWatch:Disconnect()
	end
	local released = false
	local stopSent = false
	moveWatch = RunService.Heartbeat:Connect(function()
		local amount = moveInput()
		if amount < 0.1 then
			released = true
		elseif released and not stopSent and amount >= TrainingConfig.StopMoveThreshold then
			stopSent = true
			Packets.TrainingStopRequest:Fire()
		end
	end)
end

local function beginTraining()
	isTraining = true
	hasChopped = false
	lastChopClock = os.clock()
	uiController:Open(HINT_SCREEN)
	if TrainingMinigameConfig.Enabled then
		uiController:Open(MINIGAME_SCREEN)
	end
	uiController:Open(ROCK_BREAK_SCREEN)
	ContextActionService:BindAction(STOP_ACTION, function(_actionName, inputState, input)
		if input.KeyCode == Enum.KeyCode.ButtonA and GuiService.SelectedObject ~= nil then
			return Enum.ContextActionResult.Pass
		end
		if inputState == Enum.UserInputState.Begin then
			Packets.TrainingStopRequest:Fire()
			return Enum.ContextActionResult.Sink
		end
		return Enum.ContextActionResult.Pass
	end, true, Enum.KeyCode.Space, Enum.KeyCode.ButtonA, Enum.KeyCode.ButtonB)
	ContextActionService:SetTitle(STOP_ACTION, "Stop")
	watchMovement()
end

local function endTraining()
	isTraining = false
	if moveWatch then
		moveWatch:Disconnect()
		moveWatch = nil
	end
	ContextActionService:UnbindAction(STOP_ACTION)
	uiController:Close(HINT_SCREEN)
	uiController:Close(ROCK_BREAK_SCREEN)
	uiController:Close(MINIGAME_SCREEN)
end

local TrainingController = {
	Name = "TrainingController",
	_trove = nil :: TroveInstance?,
}

function TrainingController.IsTraining(_self: any): boolean
	return isTraining
end

function TrainingController.HasChopped(_self: any): boolean
	return hasChopped
end

function TrainingController.GetSecondsSinceChop(_self: any): number
	return os.clock() - lastChopClock
end

function TrainingController.Init(self: any, controllers: { [string]: any })
	self._trove = Trove.new()
	uiController = controllers.UIController
end

function TrainingController.Start(self: any)
	local trove = self._trove :: TroveInstance
	trove:Add(Packets.TrainingStarted.OnClientEvent:Connect(beginTraining))
	trove:Add(Packets.TrainingStopped.OnClientEvent:Connect(endTraining))
	trove:Add(Packets.TrainingChop.OnClientEvent:Connect(function()
		hasChopped = true
		lastChopClock = os.clock()
	end))
end

function TrainingController.Destroy(self: any)
	endTraining()
	if self._trove then
		self._trove:Destroy()
		self._trove = nil
	end
end

return TrainingController
