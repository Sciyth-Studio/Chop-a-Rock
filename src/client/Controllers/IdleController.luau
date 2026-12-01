--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local IdleConfig = require(ReplicatedStorage.Config.IdleConfig)
local Packets = require(ReplicatedStorage.Packets)
local Trove = require(ReplicatedStorage.Packages.Trove)

local IdleController = { Name = "IdleController" }

local trove = Trove.new()
local pending: thread? = nil
local hasRequested = false

local function cancel()
	local thread = pending
	if thread then
		pending = nil
		task.cancel(thread)
	end
end

local function onIdled(idleSeconds: number)
	if hasRequested or pending then
		return
	end
	pending = task.delay(math.max(0, IdleConfig.RejoinAfterSeconds - idleSeconds), function()
		pending = nil
		hasRequested = true
		Packets.IdleRejoin:Fire()
	end)
end

function IdleController.Init(_self: any, _registry: { [string]: any }) end

function IdleController.Start(_self: any)
	trove:Add(Players.LocalPlayer.Idled:Connect(onIdled))
	trove:Add(UserInputService.InputBegan:Connect(cancel))
	trove:Add(UserInputService.InputChanged:Connect(cancel))
	trove:Add(cancel)
end

function IdleController.Destroy(_self: any)
	trove:Clean()
end

return IdleController
