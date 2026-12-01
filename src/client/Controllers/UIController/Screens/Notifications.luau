--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local IconConfig = require(ReplicatedStorage.Config.IconConfig)
local NotificationConfig = require(ReplicatedStorage.Config.NotificationConfig)
local NumberFormat = require(ReplicatedStorage.Utils.NumberFormat)
local RockConfig = require(ReplicatedStorage.Config.RockConfig)
local ScaleConfig = require(ReplicatedStorage.Config.ScaleConfig)
local ZoneBannerConfig = require(ReplicatedStorage.Config.ZoneBannerConfig)
local LocalSound = require(ReplicatedStorage.Utils.LocalSound)
local ViewportScale = require(ReplicatedStorage.Utils.ViewportScale)
local BossBarConfig = require(ReplicatedStorage.Config.BossBarConfig)
local Trove = require(ReplicatedStorage.Packages.Trove)
local Typography = require(ReplicatedStorage.Utils.Typography)
local WeatherConfig = require(ReplicatedStorage.Config.WeatherConfig)
local Types = require(script.Parent.Parent.Types)

type Entry = {
	Kind: string,
	Message: string,
	Count: number,
	Frame: Frame,
	Label: TextLabel,
	Stroke: UIStroke?,
	Icon: ImageLabel?,
	Token: number,
}

local Notifications = {}

local function findChild(root: Instance, name: string, className: string): Instance?
	local found = root:FindFirstChild(name, true)
	if found and found:IsA(className) then
		return found
	end
	warn(`[Notifications] Missing {className} "{name}" in {root:GetFullName()}`)
	return nil
end

local function findIcon(frame: Frame, icon: string?): ImageLabel?
	local image = frame:FindFirstChild("Icon")
	if not image or not image:IsA("ImageLabel") then
		return nil
	end
	image.Visible = icon ~= nil
	if not icon then
		return nil
	end
	image.Image = icon
	return image
end

local function placeIcon(label: TextLabel, image: ImageLabel)
	local width = label.AbsoluteSize.X
	local share = if width > 0 then label.TextBounds.X / width else 0
	image.Position = UDim2.new(0.5 - share / 2, -NotificationConfig.IconGapPixels, 0.5, 0)
end

local function style(label: TextLabel, stroke: UIStroke?, kind: string)
	local textStyle = NotificationConfig.KindStyles[kind]
	if textStyle then
		if not label:FindFirstChildWhichIsA("UIGradient") then
			Instance.new("UIGradient").Parent = label
		end
		Typography.ApplyTextStyle(label, textStyle)
		return
	end
	local prefix = WeatherConfig.NoticeKindPrefix
	if string.sub(kind, 1, #prefix) ~= prefix then
		return
	end
	local modifier = WeatherConfig.Modifiers[string.sub(kind, #prefix + 1)]
	if not modifier then
		return
	end
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(modifier.LabelTop, modifier.LabelBottom)
	gradient.Parent = label
	if stroke then
		stroke.Color = modifier.LabelBottom:Lerp(Color3.new(0, 0, 0), WeatherConfig.LabelDarkAlpha)
	end
end

function Notifications.new(context: Types.Context, gui: ScreenGui): Types.Screen
	local trove = Trove.new()
	for _, descendant in gui:GetDescendants() do
		if descendant:IsA("UIScale") and descendant.Name == ScaleConfig.ScaleName then
			descendant:SetAttribute(ScaleConfig.MinScaleAttribute, NotificationConfig.MinScreenScale)
		end
	end
	ViewportScale.Bind(gui, trove)
	local container = findChild(gui, "Container", "Frame")
	local template = findChild(gui, "Template", "Frame")
	local controller = context.Controllers.NotificationController
	if not container or not template or not controller then
		warn("[Notifications] Screen disabled; missing Container, Template or NotificationController")
		return {
			Modal = false,
			StartsOpen = false,
			Open = function(_self: Types.Screen) end,
			Close = function(_self: Types.Screen) end,
			Destroy = function(_self: Types.Screen) end,
		}
	end
	local templateFrame = template :: Frame
	templateFrame.Visible = false

	local containerFrame = container :: Frame
	local basePosition = containerFrame.Position
	local function placeBelowBossBar(bossGui: Instance)
		local function refresh()
			local bottom = bossGui:GetAttribute(BossBarConfig.BottomAttribute)
			if type(bottom) ~= "number" then
				containerFrame.Position = basePosition
				return
			end
			local top = bottom + BossBarConfig.NotificationGapPixels - gui.AbsolutePosition.Y
			local baseTop = basePosition.Y.Scale * gui.AbsoluteSize.Y + basePosition.Y.Offset
			containerFrame.Position = if top > baseTop
				then UDim2.new(basePosition.X.Scale, basePosition.X.Offset, 0, top)
				else basePosition
		end
		trove:Connect(bossGui:GetAttributeChangedSignal(BossBarConfig.BottomAttribute), refresh)
		refresh()
	end
	local playerGui = gui.Parent
	if playerGui then
		local bossGui = playerGui:FindFirstChild(BossBarConfig.ScreenName)
		if bossGui then
			placeBelowBossBar(bossGui)
		else
			trove:Connect(playerGui.ChildAdded, function(child: Instance)
				if child.Name == BossBarConfig.ScreenName then
					placeBelowBossBar(child)
				end
			end)
		end
	end

	local entries: { Entry } = {}
	local nextOrder = 0

	local function fade(entry: Entry, transparency: number, seconds: number)
		local info = TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(entry.Frame, info, { BackgroundTransparency = transparency }):Play()
		TweenService:Create(entry.Label, info, { TextTransparency = transparency }):Play()
		if entry.Stroke then
			TweenService:Create(entry.Stroke, info, { Transparency = transparency }):Play()
		end
		if entry.Icon then
			TweenService:Create(entry.Icon, info, { ImageTransparency = transparency }):Play()
		end
	end

	local function remove(entry: Entry)
		local index = table.find(entries, entry)
		if not index then
			return
		end
		table.remove(entries, index)
		entry.Token += 1
		fade(entry, 1, NotificationConfig.FadeOutSeconds)
		task.delay(NotificationConfig.FadeOutSeconds, function()
			entry.Frame:Destroy()
		end)
	end

	local function schedule(entry: Entry)
		entry.Token += 1
		local token = entry.Token
		local holdSeconds = NotificationConfig.KindHoldSeconds[entry.Kind] or NotificationConfig.HoldSeconds
		task.delay(NotificationConfig.FadeInSeconds + holdSeconds, function()
			if entry.Token == token then
				remove(entry)
			end
		end)
	end

	local function render(entry: Entry)
		if entry.Count > 1 then
			entry.Label.Text = `{entry.Message}{NotificationConfig.RepeatSuffix}{entry.Count}`
		else
			entry.Label.Text = entry.Message
		end
	end

	local function show(kind: string, message: string, icon: string?)
		LocalSound.Play(NotificationConfig.SoundKey)
		for _, entry in entries do
			if entry.Kind == kind and entry.Message == message then
				entry.Count += 1
				render(entry)
				fade(entry, 0, NotificationConfig.FadeInSeconds)
				schedule(entry)
				return
			end
		end

		local frame = templateFrame:Clone()
		local label = frame:FindFirstChild("Message", true)
		if not label or not label:IsA("TextLabel") then
			warn("[Notifications] Template needs a TextLabel named Message")
			frame:Destroy()
			return
		end
		local stroke = label:FindFirstChildWhichIsA("UIStroke")
		style(label, stroke, kind)
		nextOrder += 1
		frame.Name = `Notification{nextOrder}`
		frame.LayoutOrder = nextOrder
		frame.BackgroundTransparency = 1
		label.TextTransparency = 1
		if stroke then
			stroke.Transparency = 1
		end
		local image = findIcon(frame, icon)
		if image then
			image.ImageTransparency = 1
			local textLabel = label
			frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				placeIcon(textLabel, image)
			end)
			label:GetPropertyChangedSignal("TextBounds"):Connect(function()
				placeIcon(textLabel, image)
			end)
		end
		frame.Visible = true
		frame.Parent = container

		local entry: Entry = {
			Kind = kind,
			Message = message,
			Count = 1,
			Frame = frame,
			Label = label,
			Stroke = stroke,
			Icon = image,
			Token = 0,
		}
		table.insert(entries, entry)
		render(entry)
		fade(entry, 0, NotificationConfig.FadeInSeconds)
		schedule(entry)

		while #entries > NotificationConfig.MaxVisible do
			remove(entries[1])
		end
	end

	local pinned: { [string]: Entry } = {}

	local function pop(entry: Entry)
		local scale = entry.Frame:FindFirstChildWhichIsA("UIScale") or Instance.new("UIScale")
		scale.Parent = entry.Frame
		scale.Scale = NotificationConfig.PinPopFromScale
		TweenService:Create(
			scale,
			TweenInfo.new(NotificationConfig.PinPopSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = 1 }
		):Play()
	end

	local function pin(id: string, kind: string, message: string, order: number)
		local existing = pinned[id]
		if existing then
			if existing.Message ~= message then
				existing.Message = message
				render(existing)
				pop(existing)
			end
			return
		end
		local frame = templateFrame:Clone()
		local label = frame:FindFirstChild("Message", true)
		if not label or not label:IsA("TextLabel") then
			warn("[Notifications] Template needs a TextLabel named Message")
			frame:Destroy()
			return
		end
		local stroke = label:FindFirstChildWhichIsA("UIStroke")
		findIcon(frame, nil)
		frame.Name = `Pinned{id}`
		frame.LayoutOrder = NotificationConfig.PinnedLayoutOrder + order
		frame.Visible = true
		frame.Parent = container
		local entry: Entry = {
			Kind = kind,
			Message = message,
			Count = 1,
			Frame = frame,
			Label = label,
			Stroke = stroke,
			Token = 0,
		}
		pinned[id] = entry
		render(entry)
		pop(entry)
	end

	local function unpin(id: string)
		local entry = pinned[id]
		if not entry then
			return
		end
		pinned[id] = nil
		fade(entry, 1, NotificationConfig.FadeOutSeconds)
		task.delay(NotificationConfig.FadeOutSeconds, function()
			entry.Frame:Destroy()
		end)
	end

	local zoneTemplate = gui:FindFirstChild(ZoneBannerConfig.TemplateName)
	if zoneTemplate and zoneTemplate:IsA("CanvasGroup") then
		zoneTemplate.Visible = false
	else
		warn(`[Notifications] Missing CanvasGroup "{ZoneBannerConfig.TemplateName}"; zone banners disabled`)
		zoneTemplate = nil
	end
	local zoneBanner: CanvasGroup? = nil
	local zoneToken = 0

	local function hideZone(banner: CanvasGroup)
		TweenService:Create(
			banner,
			TweenInfo.new(ZoneBannerConfig.FadeOutSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ GroupTransparency = 1 }
		):Play()
		task.delay(ZoneBannerConfig.FadeOutSeconds, function()
			banner:Destroy()
		end)
	end

	local function showZone(zone: string)
		local settings = ZoneBannerConfig.Zones[zone]
		if not zoneTemplate or not settings then
			return
		end
		if zoneBanner then
			zoneBanner:Destroy()
			zoneBanner = nil
		end
		local banner = (zoneTemplate :: CanvasGroup):Clone()
		local title = banner:FindFirstChild(ZoneBannerConfig.TitleName, true)
		if title and title:IsA("TextLabel") then
			title.Text = `{settings.Title} {settings.Emoji}`
			Typography.ApplyTextStyle(title, settings.TextStyle)
		end
		local row = banner:FindFirstChild(ZoneBannerConfig.RecommendedName, true)
		local label = row and row:FindFirstChild(ZoneBannerConfig.LabelName)
		if label and label:IsA("TextLabel") then
			label.Text = ZoneBannerConfig.RecommendedText
		end
		local icon = row and row:FindFirstChild(ZoneBannerConfig.IconName)
		if icon and icon:IsA("ImageLabel") then
			icon.Image = IconConfig.Strength
		end
		local value = row and row:FindFirstChild(ZoneBannerConfig.ValueName)
		local rocks: { [string]: RockConfig.Rock } = RockConfig.Rocks
		local rock = rocks[settings.RecommendedRock]
		if value and value:IsA("TextLabel") then
			value.Text = if rock
				then `{NumberFormat.CompactRock(rock.StrengthRequired)}{ZoneBannerConfig.ValueSuffix}`
				else ""
			Typography.ApplyTextStyle(value, ZoneBannerConfig.ValueStyle)
		end
		if row and row:IsA("GuiObject") then
			row.Visible = rock ~= nil
		end
		banner.Name = `Zone{zone}`
		banner.LayoutOrder = ZoneBannerConfig.LayoutOrder
		banner.GroupTransparency = 1
		banner.Visible = true
		banner.Parent = container
		zoneBanner = banner
		zoneToken += 1
		local token = zoneToken
		TweenService:Create(
			banner,
			TweenInfo.new(ZoneBannerConfig.FadeInSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ GroupTransparency = 0 }
		):Play()
		task.delay(ZoneBannerConfig.FadeInSeconds + ZoneBannerConfig.HoldSeconds, function()
			if zoneToken == token and zoneBanner == banner then
				zoneBanner = nil
				hideZone(banner)
			end
		end)
	end

	trove:Connect(controller.ZoneEntered, showZone)
	trove:Connect(controller.Notified, show)
	trove:Connect(controller.Pinned, pin)
	trove:Connect(controller.Unpinned, unpin)
	for id, current in controller:GetPins() do
		pin(id, current.Kind, current.Message, current.Order)
	end

	return {
		Modal = false,
		StartsOpen = true,
		Open = function(_self: Types.Screen)
			gui.Enabled = true
		end,
		Close = function(_self: Types.Screen)
			gui.Enabled = false
		end,
		Destroy = function(_self: Types.Screen)
			trove:Destroy()
			for _, entry in entries do
				entry.Frame:Destroy()
			end
			table.clear(entries)
			for _, entry in pinned do
				entry.Frame:Destroy()
			end
			table.clear(pinned)
			if zoneBanner then
				zoneBanner:Destroy()
				zoneBanner = nil
			end
		end,
	}
end

return Notifications
