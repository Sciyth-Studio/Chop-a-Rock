--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Trove = require(ReplicatedStorage.Packages.Trove)

type TroveInstance = typeof(Trove.new())

local CharacterStateController = {
	Name = "CharacterStateController",
	_trove = nil :: TroveInstance?,
}

local disabledStates = {
	Enum.HumanoidStateType.FallingDown,
	Enum.HumanoidStateType.Ragdoll,
}

local function apply(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid or not humanoid:IsA("Humanoid") then
		return
	end
	for _, state in disabledStates do
		humanoid:SetStateEnabled(state, false)
	end
end

function CharacterStateController.Init(self: any, _controllers: { [string]: any })
	self._trove = Trove.new()
end

function CharacterStateController.Start(self: any)
	local trove = self._trove :: TroveInstance
	local player = Players.LocalPlayer
	trove:Connect(player.CharacterAdded, apply)
	if player.Character then
		task.spawn(apply, player.Character)
	end
end

function CharacterStateController.Destroy(self: any)
	if self._trove then
		self._trove:Destroy()
		self._trove = nil
	end
end

return CharacterStateController
