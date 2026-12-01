--!strict

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HudConfig = require(ReplicatedStorage.Config.HudConfig)
local ItemIconConfig = require(ReplicatedStorage.Config.ItemIconConfig)
local LoadingCoverConfig = require(ReplicatedStorage.Config.LoadingCoverConfig)
local PetConfig = require(ReplicatedStorage.Config.PetConfig)
local RarityConfig = require(ReplicatedStorage.Config.RarityConfig)
local LocalSound = require(ReplicatedStorage.Utils.LocalSound)
local ViewportScale = require(ReplicatedStorage.Utils.ViewportScale)
local Trove = require(ReplicatedStorage.Packages.Trove)
local Types = require(script.Parent.Parent.Types)

local LoadingCover = {}

local function find(root: Instance, name: string, className: string): any
	local found = root:FindFirstChild(name, true)
	if found and found:IsA(className) then
		return found
	end
	warn(`[LoadingCover] Missing {className} "{name}" in {root:GetFullName()}`)
	return nil
end

local function pair(root: Instance, name: string): { TextLabel }
	local labels: { TextLabel } = {}
	for _, labelName in { name, name .. HudConfig.ShadowSuffix } do
		local found = root:FindFirstChild(labelName, true)
		if found and found:IsA("TextLabel") then
			table.insert(labels, found)
		end
	end
	return labels
end

local function setText(labels: { TextLabel }, text: string)
	for _, label in labels do
		label.Text = text
	end
end

local function setVisible(labels: { TextLabel }, isVisible: boolean)
	for _, label in labels do
		label.Visible = isVisible
	end
end

local function tween(
	instance: Instance,
	seconds: number,
	goal: { [string]: any },
	style: Enum.EasingStyle?,
	direction: Enum.EasingDirection?
): Tween
	local created = TweenService:Create(
		instance,
		TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out),
		goal
	)
	created:Play()
	return created
end

local function pickPet(): (string?, PetConfig.Pet?)
	local choices: { string } = {}
	for _, key in LoadingCoverConfig.RevealPets do
		if PetConfig.Pets[key] and ItemIconConfig.Pet[key] then
			table.insert(choices, key)
		end
	end
	if #choices == 0 then
		return nil, nil
	end
	local key = choices[math.random(1, #choices)]
	return key, PetConfig.Pets[key]
end

function LoadingCover.new(context: Types.Context, gui: ScreenGui): Types.Screen
	local trove = Trove.new()
	ViewportScale.Bind(gui, trove)

	local cover = find(gui, "Cover", "CanvasGroup") :: CanvasGroup?
	local rockRoot = find(gui, "RockRoot", "Frame") :: Frame?
	local rock = find(gui, "Rock", "ImageLabel") :: ImageLabel?
	local rockShadow = find(gui, "RockShadow", "ImageLabel") :: ImageLabel?
	local crack = find(gui, "Crack", "ImageLabel") :: ImageLabel?
	local halfLeft = find(gui, "HalfLeft", "ImageLabel") :: ImageLabel?
	local halfRight = find(gui, "HalfRight", "ImageLabel") :: ImageLabel?
	local ground = find(gui, "GroundShadow", "Frame") :: Frame?
	local slash = find(gui, "Slash", "Frame") :: Frame?
	local dustTemplate = find(gui, "DustTemplate", "Frame") :: Frame?
	local punch = find(gui, "Punch", "UIScale") :: UIScale?
	local rays = find(gui, "Rays", "ImageLabel") :: ImageLabel?
	local animal = find(gui, "Animal", "ImageLabel") :: ImageLabel?
	local fill = find(gui, "Fill", "Frame") :: Frame?
	local ribs = if fill then fill:FindFirstChild("Ribs") else nil
	local statusLabels = pair(gui, "Status")
	local tipLabels = pair(gui, "Tip")
	local foundLabels = pair(gui, "Found")

	local rootPosition = if rockRoot then rockRoot.Position else UDim2.new()
	local animalSize = if animal then animal.Size else UDim2.new()
	local raysTransparency = if rays then rays.ImageTransparency else 0
	local halfLeftPosition = if halfLeft then halfLeft.Position else UDim2.new()
	local halfRightPosition = if halfRight then halfRight.Position else UDim2.new()

	local runTrove = trove:Extend()
	local openedAt = os.clock()
	local closeThread: thread? = nil
	local target = 0
	local displayed = 0
	local ribOffset = 0
	local raysSpeed = LoadingCoverConfig.RaysDegreesPerSecond
	local crackStage = 0
	local lastChopAt = os.clock()
	local shakeUntil = 0
	local tipIndex = 1
	local tipAt = os.clock()
	local isFinishing = false
	local revealKey: string? = nil
	local revealPet: PetConfig.Pet? = nil

	local function cancelClose()
		local thread = closeThread
		if thread then
			closeThread = nil
			task.cancel(thread)
		end
	end

	local function setFill(value: number)
		if fill then
			fill.Size = UDim2.fromScale(value, 1)
		end
	end

	local function burstDust()
		if not (dustTemplate and rockRoot) then
			return
		end
		for _ = 1, LoadingCoverConfig.DustCount do
			local dust = dustTemplate:Clone()
			dust.Name = "Dust"
			dust.Visible = true
			dust.Position = UDim2.fromScale(0.5, 0.55)
			dust.Rotation = math.random(0, 90)
			dust.Parent = rockRoot
			local angle = math.rad(math.random(200, 340))
			local distance =
				math.random(LoadingCoverConfig.DustDistanceMin, LoadingCoverConfig.DustDistanceMax)
			local goal = UDim2.new(0.5, math.cos(angle) * distance, 0.55, math.sin(angle) * distance)
			tween(dust, LoadingCoverConfig.DustSeconds, {
				Position = goal,
				Rotation = dust.Rotation + math.random(-180, 180),
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(8, 8),
			})
			local stroke = dust:FindFirstChildOfClass("UIStroke")
			if stroke then
				tween(stroke, LoadingCoverConfig.DustSeconds, { Transparency = 1 })
			end
			task.delay(LoadingCoverConfig.DustSeconds, function()
				dust:Destroy()
			end)
		end
	end

	local function flashSlash()
		if not slash then
			return
		end
		local side = if math.random() < 0.5 then -1 else 1
		slash.Rotation = side
			* math.random(LoadingCoverConfig.SlashAngleMin, LoadingCoverConfig.SlashAngleMax)
		slash.Size = UDim2.fromOffset(0, 18)
		slash.BackgroundTransparency = 0
		slash.Visible = true
		tween(
			slash,
			LoadingCoverConfig.SlashSeconds,
			{ Size = UDim2.fromOffset(560, 4), BackgroundTransparency = 1 }
		)
	end

	local function chop()
		if crackStage >= #LoadingCoverConfig.CrackImages then
			return
		end
		crackStage += 1
		lastChopAt = os.clock()
		if crack then
			crack.Image = LoadingCoverConfig.CrackImages[crackStage]
		end
		flashSlash()
		burstDust()
		if punch then
			punch.Scale = LoadingCoverConfig.PunchScale
			tween(punch, LoadingCoverConfig.PunchSeconds, { Scale = 1 }, Enum.EasingStyle.Back)
		end
		shakeUntil = os.clock() + LoadingCoverConfig.ShakeSeconds
		LocalSound.Play(LoadingCoverConfig.ChopSoundKey)
	end

	local function reach(stage: string)
		local value = LoadingCoverConfig.Milestones[stage]
		if value and value > target then
			target = value
		end
		local text = LoadingCoverConfig.StatusTexts[stage]
		if text then
			setText(statusLabels, text)
		end
		if LoadingCoverConfig.ChopMilestones[stage] and not isFinishing then
			chop()
		end
	end

	local function step(dt: number)
		local now = os.clock()
		if not isFinishing then
			if displayed < target - 0.001 then
				displayed += (target - displayed) * (1 - math.exp(-LoadingCoverConfig.CatchUpRate * dt))
			else
				local cap = target + (1 - target) * LoadingCoverConfig.CreepShare
				displayed += math.max(cap - displayed, 0) * (1 - math.exp(-LoadingCoverConfig.CreepRate * dt))
			end
			setFill(displayed)
			if
				crackStage < #LoadingCoverConfig.CrackImages - 1
				and now - lastChopAt >= LoadingCoverConfig.ChopEverySeconds
			then
				chop()
			end
		end
		if ribs and ribs:IsA("ImageLabel") then
			local speed = LoadingCoverConfig.RibSpeedMin
				+ (LoadingCoverConfig.RibSpeedMax - LoadingCoverConfig.RibSpeedMin) * displayed
			ribOffset = (ribOffset + speed * dt) % LoadingCoverConfig.RibTilePixels
			ribs.Position = UDim2.fromOffset(-ribOffset, 0)
		end
		if rays then
			rays.Rotation = (rays.Rotation + raysSpeed * dt) % 360
		end
		if rockRoot then
			local phase = (now % LoadingCoverConfig.RockWobbleSeconds) / LoadingCoverConfig.RockWobbleSeconds
			rockRoot.Rotation = math.sin(phase * math.pi * 2) * LoadingCoverConfig.RockWobbleDegrees
			local shake = if now < shakeUntil then LoadingCoverConfig.ShakePixels else 0
			rockRoot.Position = UDim2.new(
				rootPosition.X.Scale,
				rootPosition.X.Offset + math.random(-shake, shake),
				rootPosition.Y.Scale,
				rootPosition.Y.Offset + math.random(-shake, shake)
			)
		end
		if #LoadingCoverConfig.Tips > 0 and now - tipAt >= LoadingCoverConfig.TipSeconds then
			tipAt = now
			tipIndex = tipIndex % #LoadingCoverConfig.Tips + 1
			setText(tipLabels, LoadingCoverConfig.Tips[tipIndex])
		end
	end

	local function split()
		LocalSound.Play(LoadingCoverConfig.SplitSoundKey)
		flashSlash()
		burstDust()
		for _, image in { rock, rockShadow, crack } do
			if image then
				image.Visible = false
			end
		end
		if ground then
			tween(ground, LoadingCoverConfig.SplitSeconds, { BackgroundTransparency = 1 })
		end
		for index, half in { halfLeft, halfRight } do
			if half then
				local side = if index == 1 then -1 else 1
				half.Visible = true
				tween(half, LoadingCoverConfig.SplitSeconds, {
					Position = UDim2.new(0.5, side * LoadingCoverConfig.SplitDistancePixels, 0.5, 30),
					Rotation = side * LoadingCoverConfig.SplitDegrees,
					ImageTransparency = 1,
				})
			end
		end
	end

	local function reveal()
		local key, pet = revealKey, revealPet
		if not (key and pet and animal) then
			return
		end
		local rarity = RarityConfig.Rarities[pet.Rarity]
		animal.Image = ItemIconConfig.Pet[key]
		animal.Size = UDim2.fromOffset(0, 0)
		animal.Visible = true
		tween(animal, LoadingCoverConfig.RevealPopSeconds, { Size = animalSize }, Enum.EasingStyle.Back)
		if rays then
			raysSpeed = LoadingCoverConfig.RaysRevealDegreesPerSecond
			if rarity then
				rays.ImageColor3 = rarity.Color
			end
			tween(
				rays,
				LoadingCoverConfig.RevealPopSeconds,
				{ ImageTransparency = LoadingCoverConfig.RaysRevealTransparency }
			)
		end
		local article = if string.find(string.lower(string.sub(pet.DisplayName, 1, 1)), "[aeiou]")
			then "an"
			else "a"
		setText(foundLabels, string.format(LoadingCoverConfig.FoundText, `{article} {pet.DisplayName}`))
		setVisible(foundLabels, true)
		setVisible(statusLabels, false)
		if rarity then
			LocalSound.Play(rarity.SoundKey)
		end
	end

	local function reset()
		crackStage = 0
		lastChopAt = os.clock()
		raysSpeed = LoadingCoverConfig.RaysDegreesPerSecond
		gui:SetAttribute(LoadingCoverConfig.FadingAttribute, false)
		for _, image in { rock, rockShadow, crack } do
			if image then
				image.Visible = true
			end
		end
		if crack then
			crack.Image = ""
		end
		for index, half in { halfLeft, halfRight } do
			if half then
				half.Visible = false
				half.Rotation = 0
				half.ImageTransparency = 0
				half.Position = if index == 1 then halfLeftPosition else halfRightPosition
			end
		end
		if ground then
			ground.BackgroundTransparency = 0.7
		end
		if animal then
			animal.Visible = false
		end
		if rays then
			rays.ImageColor3 = Color3.new(1, 1, 1)
			rays.ImageTransparency = raysTransparency
		end
		if slash then
			slash.Visible = false
		end
		setVisible(foundLabels, false)
		setVisible(statusLabels, true)
		revealKey, revealPet = pickPet()
		local preload: { string } = { LoadingCoverConfig.HalfLeftImage, LoadingCoverConfig.HalfRightImage }
		for _, image in LoadingCoverConfig.CrackImages do
			table.insert(preload, image)
		end
		if revealKey then
			table.insert(preload, ItemIconConfig.Pet[revealKey])
		end
		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync(preload)
			end)
		end)
		if #LoadingCoverConfig.Tips > 0 then
			tipIndex = math.random(1, #LoadingCoverConfig.Tips)
			tipAt = os.clock()
			setText(tipLabels, LoadingCoverConfig.Tips[tipIndex])
		end
	end

	local dataController = context.Controllers.DataController
	if dataController and dataController.Loaded then
		trove:Connect(dataController.Loaded, function()
			reach("DataLoaded")
		end)
	end
	local intro = context.Controllers.IntroController
	if intro and intro.LoadProgressed then
		trove:Connect(intro.LoadProgressed, reach)
	end

	return {
		Modal = false,
		StartsOpen = true,
		Open = function(_self: Types.Screen)
			cancelClose()
			runTrove:Clean()
			isFinishing = false
			target = 0
			reset()
			reach("Joined")
			displayed = math.max(target, if fill then fill.Size.X.Scale else 0)
			if dataController and dataController:IsLoaded() then
				reach("DataLoaded")
			end
			setFill(displayed)
			gui.Enabled = true
			if cover then
				cover.GroupTransparency = 0
			end
			runTrove:Connect(RunService.RenderStepped, step)
			runTrove:Add(task.delay(LoadingCoverConfig.MaxSeconds, function()
				context.Close(LoadingCoverConfig.ScreenName)
			end))
		end,
		Close = function(_self: Types.Screen)
			cancelClose()
			local holdSeconds = math.max(LoadingCoverConfig.MinSeconds - (os.clock() - openedAt), 0)
			closeThread = task.delay(holdSeconds, function()
				if gui.Enabled then
					isFinishing = true
					if fill then
						tween(
							fill,
							LoadingCoverConfig.FinishSeconds,
							{ Size = UDim2.fromScale(1, 1) },
							Enum.EasingStyle.Quad,
							Enum.EasingDirection.In
						)
					end
					while crackStage < #LoadingCoverConfig.CrackImages do
						chop()
						task.wait(LoadingCoverConfig.ChopGapSeconds)
					end
					displayed = 1
					setFill(1)
					split()
					reveal()
					task.wait(LoadingCoverConfig.RevealHoldSeconds)
					gui:SetAttribute(LoadingCoverConfig.FadingAttribute, true)
					if cover then
						tween(cover, LoadingCoverConfig.FadeSeconds, { GroupTransparency = 1 }).Completed:Wait()
					end
				end
				closeThread = nil
				runTrove:Clean()
				gui.Enabled = false
			end)
		end,
		Destroy = function(_self: Types.Screen)
			cancelClose()
			trove:Destroy()
		end,
	}
end

return LoadingCover
