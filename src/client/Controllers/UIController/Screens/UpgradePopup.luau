--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local BlockButton = require(ReplicatedStorage.Utils.BlockButton)
local LocalSound = require(ReplicatedStorage.Utils.LocalSound)
local NumberFormat = require(ReplicatedStorage.Utils.NumberFormat)
local Typography = require(ReplicatedStorage.Utils.Typography)
local UpgradePopupConfig = require(ReplicatedStorage.Config.UpgradePopupConfig)
local ViewportScale = require(ReplicatedStorage.Utils.ViewportScale)
local Packets = require(ReplicatedStorage.Packets)
local Trove = require(ReplicatedStorage.Packages.Trove)
local Types = require(script.Parent.Parent.Types)

local UpgradePopup = {}

local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)

local function find(root: Instance, name: string, className: string): any
	local instance = root:FindFirstChild(name, true)
	if instance and instance:IsA(className) then
		return instance
	end
	warn(`[UpgradePopup] Missing {className} "{name}" in {root:GetFullName()}`)
	return nil
end

local function setText(label: TextLabel?, shadow: TextLabel?, text: string)
	if label then
		label.Text = text
	end
	if shadow then
		shadow.Text = text
	end
end

local function colorsFor(color: Color3): BlockButton.Colors
	return {
		Edge = color,
		Center = color:Lerp(white, UpgradePopupConfig.CenterLighten),
		Studs = color:Lerp(black, UpgradePopupConfig.StudsDarken),
	}
end

function UpgradePopup.new(context: Types.Context, gui: ScreenGui): Types.Screen
	local trove = Trove.new()
	ViewportScale.Bind(gui, trove)

	local container: GuiObject? = find(gui, "Container", "GuiObject")
	local panel: GuiObject? = if container then find(container, "Panel", "GuiObject") else nil
	if not container or not panel then
		return {
			Modal = false,
			StartsOpen = false,
			Open = function(_self: Types.Screen) end,
			Close = function(_self: Types.Screen) end,
			Destroy = function(_self: Types.Screen)
				trove:Destroy()
			end,
		}
	end
	local root: GuiObject = container
	local body: GuiObject = panel

	local header: Frame? = find(body, "Header", "Frame")
	local headerFill = if header then header:FindFirstChild("Fill", true) else nil
	local title: TextLabel? = find(body, "Title", "TextLabel")
	local titleShadow: TextLabel? = find(body, "TitleShadow", "TextLabel")
	local closeButton: GuiButton? = find(body, "CloseButton", "GuiButton")
	local tile: Frame? = find(body, "Tile", "Frame")
	local tileFill = if tile then tile:FindFirstChild("Fill", true) else nil
	local icon: ImageLabel? = if tile then find(tile, "Icon", "ImageLabel") else nil
	local iconShadow: ImageLabel? = if tile then find(tile, "IconShadow", "ImageLabel") else nil
	local lead: TextLabel? = find(body, "Lead", "TextLabel")
	local leadShadow: TextLabel? = find(body, "LeadShadow", "TextLabel")
	local itemName: TextLabel? = find(body, "ItemName", "TextLabel")
	local itemShadow: TextLabel? = find(body, "ItemNameShadow", "TextLabel")
	local price: TextLabel? = find(body, "Price", "TextLabel")
	local priceShadow: TextLabel? = find(body, "PriceShadow", "TextLabel")
	local shopButton: GuiButton? = find(body, "ShopButton", "GuiButton")
	local shopLabel: TextLabel? = if shopButton then find(shopButton, "Label", "TextLabel") else nil
	local shopShadow: TextLabel? = if shopButton then find(shopButton, "LabelShadow", "TextLabel") else nil
	local timer: Frame? = find(body, "Timer", "Frame")
	local timerFill: Frame? = if timer then find(timer, "Fill", "Frame") else nil
	local popScale: UIScale? = find(body, "PopScale", "UIScale")

	BlockButton.Paint(headerFill, UpgradePopupConfig.HeaderColors)
	if shopButton then
		BlockButton.Paint(shopButton:FindFirstChild("Fill", true), UpgradePopupConfig.ButtonColors)
	end
	root.Visible = false

	local queue: { UpgradePopupConfig.Card } = {}
	local current: UpgradePopupConfig.Card? = nil
	local shownAt = 0

	local function hide()
		current = nil
		root.Visible = false
	end

	local showNext: () -> ()

	local function show(card: UpgradePopupConfig.Card)
		local kind = UpgradePopupConfig.Kinds[card.Kind]
		if not kind then
			warn(`[UpgradePopup] Unknown kind {card.Kind}`)
			showNext()
			return
		end
		current = card
		shownAt = os.clock()
		setText(title, titleShadow, kind.Title)
		setText(lead, leadShadow, kind.Lead)
		setText(itemName, itemShadow, card.Name)
		if itemName then
			Typography.ApplyTextStyle(itemName, kind.NameStyle)
		end
		local priceText = if card.Price and card.Price > 0
			then `${NumberFormat.Compact(card.Price, UpgradePopupConfig.PriceThreshold)}`
			else UpgradePopupConfig.FreeText
		setText(price, priceShadow, priceText)
		setText(shopLabel, shopShadow, kind.ButtonText)
		BlockButton.Paint(tileFill, colorsFor(kind.TileColor))
		if icon then
			icon.Image = kind.Icon
			icon.ImageColor3 = if kind.TintIcon and card.Color then card.Color else white
		end
		if iconShadow then
			iconShadow.Image = kind.Icon
		end
		if timerFill then
			timerFill.Size = UDim2.fromScale(1, 1)
		end
		root.Visible = true
		if popScale then
			popScale.Scale = 0
			TweenService:Create(
				popScale,
				TweenInfo.new(UpgradePopupConfig.PopSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Scale = 1 }
			):Play()
		end
		LocalSound.Play(UpgradePopupConfig.SoundKey)
	end

	showNext = function()
		local card = table.remove(queue, 1)
		if card then
			show(card)
		else
			hide()
		end
	end

	local function isHeld(): boolean
		local tutorial = context.Controllers.TutorialController
		if tutorial and tutorial:IsHinting() then
			return true
		end
		local ui = context.Controllers.UIController
		if not ui then
			return false
		end
		for _, name in UpgradePopupConfig.HoldWhileOpen do
			if ui:IsOpen(name) then
				return true
			end
		end
		return false
	end

	trove:Connect(RunService.RenderStepped, function()
		if isHeld() then
			if current then
				table.insert(queue, 1, current)
				hide()
			end
			return
		end
		if not current then
			if #queue > 0 then
				showNext()
			end
			return
		end
		local left = 1 - (os.clock() - shownAt) / UpgradePopupConfig.ShowSeconds
		if timerFill then
			timerFill.Size = UDim2.fromScale(math.max(left, 0), 1)
		end
		if left <= 0 then
			showNext()
		end
	end)

	if closeButton then
		trove:Connect(closeButton.Activated, showNext)
	end
	if shopButton then
		trove:Connect(shopButton.Activated, function()
			local card = current
			local kind = if card then UpgradePopupConfig.Kinds[card.Kind] else nil
			if kind then
				Packets.Teleport:Fire(kind.TeleportId)
			end
			table.clear(queue)
			hide()
		end)
	end

	local alerts = context.Controllers.UpgradeAlertController
	if alerts and alerts.Ready then
		trove:Add(alerts.Ready:Connect(function(card: UpgradePopupConfig.Card)
			for _, queued in queue do
				if queued.Kind == card.Kind then
					queued.Name, queued.Price, queued.Color = card.Name, card.Price, card.Color
					return
				end
			end
			table.insert(queue, card)
		end))
	else
		warn("[UpgradePopup] UpgradeAlertController.Ready is missing")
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
		end,
	}
end

return UpgradePopup
