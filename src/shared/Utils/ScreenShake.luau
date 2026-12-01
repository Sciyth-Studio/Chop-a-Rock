--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SettingsConfig = require(ReplicatedStorage.Config.SettingsConfig)

-- Camera shake is on unless the player turned the Screen Shake setting off.
local ScreenShake = {}

function ScreenShake.IsOn(): boolean
	local player = Players.LocalPlayer
	return player == nil or player:GetAttribute(SettingsConfig.ScreenShakeAttribute) ~= false
end

return ScreenShake
