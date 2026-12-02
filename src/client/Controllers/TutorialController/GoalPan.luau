--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TutorialConfig = require(ReplicatedStorage.Config.TutorialConfig)

local GoalPan = {}

local settings = TutorialConfig.GoalPan

local function findEntrance(): BasePart?
	local node: Instance? = workspace
	for _, name in settings.EntrancePath do
		node = if node then node:FindFirstChild(name) else nil
	end
	return if node and node:IsA("BasePart") then node else nil
end

local function waitForEntrance(): BasePart?
	local deadline = os.clock() + settings.StreamTimeoutSeconds
	local part = findEntrance()
	while not part and os.clock() < deadline do
		task.wait(0.1)
		part = findEntrance()
	end
	return part
end

local function viewOf(part: BasePart): CFrame
	local inward = -Vector3.new(part.CFrame.LookVector.X, 0, part.CFrame.LookVector.Z).Unit
	local ground = part.Position - Vector3.new(0, part.Size.Y / 2, 0)
	local from = ground - inward * settings.CameraBackStuds + Vector3.yAxis * settings.CameraUpStuds
	local focus = ground
		+ inward * settings.LookAheadStuds
		+ Vector3.yAxis * (settings.CameraUpStuds - settings.LookDownStuds)
	return CFrame.lookAt(from, focus)
end

local function tweenTo(camera: Camera, cframe: CFrame, seconds: number)
	local tween = TweenService:Create(
		camera,
		TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
		{ CFrame = cframe }
	)
	tween:Play()
	tween.Completed:Wait()
end

function GoalPan.Play(controllers: { [string]: any })
	local camera = workspace.CurrentCamera
	local part = waitForEntrance()
	if not camera or not part then
		warn(
			`[TutorialController] Goal pan target missing: Workspace.{table.concat(settings.EntrancePath, ".")}`
		)
		return
	end
	local uiController = controllers.UIController
	local notifications = controllers.NotificationController
	local start = camera.CFrame
	local previousType = camera.CameraType
	uiController:Open("Letterbox")
	camera.CameraType = Enum.CameraType.Scriptable
	local ok, err = pcall(function()
		tweenTo(camera, viewOf(part), settings.InSeconds)
		notifications:Pin(settings.PinId, TutorialConfig.NotificationKind, settings.Text, 0)
		task.wait(settings.HoldSeconds)
		notifications:Unpin(settings.PinId)
		tweenTo(camera, start, settings.OutSeconds)
	end)
	if not ok then
		warn(`[TutorialController] Goal pan failed: {err}`)
	end
	pcall(function()
		notifications:Unpin(settings.PinId)
	end)
	camera.CameraType = if previousType == Enum.CameraType.Scriptable
		then Enum.CameraType.Custom
		else previousType
	uiController:Close("Letterbox")
end

return GoalPan
