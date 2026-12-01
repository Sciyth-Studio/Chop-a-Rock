--!strict

local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")

local template = ReplicatedFirst:FindFirstChild("LoadingCover")
if template and template:IsA("ScreenGui") then
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local gui = template:Clone()
	gui.ResetOnSpawn = false
	local designWidth = gui:GetAttribute("DesignWidth")
	local designHeight = gui:GetAttribute("DesignHeight")
	local camera = workspace.CurrentCamera
	if type(designWidth) == "number" and type(designHeight) == "number" and camera then
		local viewport = camera.ViewportSize
		if viewport.X > 1 and viewport.Y > 1 then
			for _, descendant in gui:GetDescendants() do
				if descendant:IsA("UIScale") and descendant.Name == "ScreenScale" then
					descendant.Scale = math.min(viewport.X / designWidth, viewport.Y / designHeight)
				end
			end
		end
	end
	local headStart = gui:GetAttribute("HeadStart")
	local fill = gui:FindFirstChild("Fill", true)
	if type(headStart) == "number" and fill and fill:IsA("Frame") then
		fill.Size = UDim2.fromScale(headStart, 1)
	end
	gui.Enabled = true
	gui.Parent = playerGui
	ReplicatedFirst:RemoveDefaultLoadingScreen()
end
