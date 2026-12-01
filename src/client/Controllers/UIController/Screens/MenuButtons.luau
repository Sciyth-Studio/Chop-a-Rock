--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local IndexRewards = require(ReplicatedStorage.IndexRewards)
local MenuButtonConfig = require(ReplicatedStorage.Config.MenuButtonConfig)
local MonetizationConfig = require(ReplicatedStorage.Config.MonetizationConfig)
local RarityConfig = require(ReplicatedStorage.Config.RarityConfig)
local ViewportScale = require(ReplicatedStorage.Utils.ViewportScale)
local Trove = require(ReplicatedStorage.Packages.Trove)
local ShopPrices = require(script.Parent.Parent.ShopPrices)
local Types = require(script.Parent.Parent.Types)

local MenuButtons = {}

function MenuButtons.new(context: Types.Context, gui: ScreenGui): Types.Screen
	local trove = Trove.new()
	ViewportScale.Bind(gui, trove)

	for _, entry in MenuButtonConfig.Buttons do
		local frameName = entry.Name .. MenuButtonConfig.ButtonSuffix
		local frame = gui:FindFirstChild(frameName, true)
		local click = if frame then frame:FindFirstChild(MenuButtonConfig.ClickButtonName) else nil
		if not click or not click:IsA("GuiButton") then
			warn(`[MenuButtons] Missing button "{frameName}" in {gui:GetFullName()}`)
			continue
		end
		trove:Connect(click.Activated, function()
			local uiController = context.Controllers.UIController
			if uiController and uiController:IsOpen(entry.Screen) then
				context.Close(entry.Screen)
			else
				context.Open(entry.Screen)
			end
		end)
	end

	local badgeSettings = MenuButtonConfig.Badge
	local dataController = context.Controllers.DataController

	local badgeRules: { [string]: { Paths: { { string } }, IsShown: () -> boolean } } = {
		Index = {
			Paths = { { "Index" } },
			IsShown = function()
				return #IndexRewards.Claimable(dataController:Get({ "Index" })) > 0
			end,
		},
	}

	local wiggleInfo = TweenInfo.new(badgeSettings.WiggleStepSeconds, Enum.EasingStyle.Sine)
	for _, buttonName in badgeSettings.Buttons do
		local badgeButton = gui:FindFirstChild(buttonName .. MenuButtonConfig.ButtonSuffix, true)
		local badge = if badgeButton then badgeButton:FindFirstChild(badgeSettings.BadgeName) else nil
		local badgeLabel = if badge then badge:FindFirstChild(badgeSettings.LabelName, true) else nil
		local rule = badgeRules[buttonName]
		if not (badge and badge:IsA("GuiObject") and badgeLabel and badgeLabel:IsA("TextLabel") and rule) then
			warn(`[MenuButtons] Missing {buttonName} badge in {gui:GetFullName()}`)
			continue
		end
		badge.Visible = false
		badgeLabel.Text = badgeSettings.Symbol
		for _, path in rule.Paths do
			trove:Add(dataController:Observe(path, function()
				badge.Visible = rule.IsShown()
			end))
		end
		trove:Add(task.spawn(function()
			while true do
				task.wait(badgeSettings.WiggleEverySeconds)
				if badge.Visible then
					for _, degrees in badgeSettings.WiggleDegrees do
						local tween = TweenService:Create(badge, wiggleInfo, { Rotation = degrees })
						tween:Play()
						tween.Completed:Wait()
					end
				end
			end
		end))
	end

	local offerSettings = MenuButtonConfig.TrainingOffer
	local replaced = gui:FindFirstChild(offerSettings.Replaces .. MenuButtonConfig.ButtonSuffix, true)
	local offerButton = gui:FindFirstChild(offerSettings.Button .. MenuButtonConfig.ButtonSuffix, true)
	local offerClick = if offerButton
		then offerButton:FindFirstChild(MenuButtonConfig.ClickButtonName)
		else nil
	local boost: MonetizationConfig.Boost? = nil
	for _, candidate in MonetizationConfig.Boosts do
		if candidate.Key == offerSettings.Key then
			boost = candidate
		end
	end
	local pass: MonetizationConfig.Pass? = nil
	for _, candidate in MonetizationConfig.Passes do
		if candidate.Key == offerSettings.Key then
			pass = candidate
		end
	end
	local product = if boost then boost.Products[offerSettings.BoostProductIndex] else nil
	if
		replaced
		and replaced:IsA("GuiObject")
		and offerButton
		and offerButton:IsA("GuiObject")
		and offerClick
		and offerClick:IsA("GuiButton")
		and product
		and pass
	then
		local purchases = context.Controllers.PurchaseController
		local trainingController = context.Controllers.TrainingController
		local boostPrice = product.RobuxPrice
		local passPrice = pass.RobuxPrice
		ShopPrices.Watch("Product", product.ProductId, product.RobuxPrice, function(price: number)
			boostPrice = price
		end)
		ShopPrices.Watch("Pass", pass.GamepassId, pass.RobuxPrice, function(price: number)
			passPrice = price
		end)

		local fill = offerButton:FindFirstChild("Fill", true)
		local gradient = if fill then fill:FindFirstChildOfClass("UIGradient") else nil
		if gradient then
			gradient.Color = RarityConfig.Rainbow
			gradient.Rotation = 0
		end

		local function setText(name: string, text: string)
			for _, labelName in { name, name .. "Shadow" } do
				local label = offerButton:FindFirstChild(labelName)
				if label and label:IsA("TextLabel") then
					label.Text = text
				end
			end
		end
		setText("Label", offerSettings.Title)

		local function isSellingPass(): boolean
			return purchases:GetBoostSecondsLeft(offerSettings.Key) > 0
		end

		local function refreshOffer()
			local isTraining = trainingController ~= nil and trainingController:IsTraining()
			local isShown = isTraining and not purchases:OwnsPass(offerSettings.Key)
			offerButton.Visible = isShown
			replaced.Visible = not isShown
			if not isShown then
				return
			end
			local priceText = if isSellingPass()
				then string.format(offerSettings.PassPriceFormat, ShopPrices.Format(passPrice))
				else string.format(offerSettings.BoostPriceFormat, ShopPrices.Format(boostPrice))
			setText(offerSettings.PriceLabelName, priceText)
		end

		trove:Connect(offerClick.Activated, function()
			if isSellingPass() then
				purchases:PromptPass(offerSettings.Key)
			else
				purchases:PromptBoost(offerSettings.Key, offerSettings.BoostProductIndex)
			end
		end)
		refreshOffer()
		trove:Add(task.spawn(function()
			while true do
				task.wait(offerSettings.RefreshSeconds)
				refreshOffer()
			end
		end))
	else
		warn(`[MenuButtons] Missing training offer button in {gui:GetFullName()}`)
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

return MenuButtons
