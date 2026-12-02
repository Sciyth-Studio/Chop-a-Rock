--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local MonetizationConfig = require(ReplicatedStorage.Config.MonetizationConfig)
local PlaytimeRewardConfig = require(ReplicatedStorage.Config.PlaytimeRewardConfig)
local PotionConfig = require(ReplicatedStorage.Config.PotionConfig)
local RobuxShopConfig = require(ReplicatedStorage.Config.RobuxShopConfig)
local BlockButton = require(ReplicatedStorage.Utils.BlockButton)
local LocalSound = require(ReplicatedStorage.Utils.LocalSound)
local NumberFormat = require(ReplicatedStorage.Utils.NumberFormat)
local ViewportScale = require(ReplicatedStorage.Utils.ViewportScale)
local Packets = require(ReplicatedStorage.Packets)
local Trove = require(ReplicatedStorage.Packages.Trove)
local WaitFor = require(ReplicatedStorage.Packages.WaitFor)
local ShopCards = require(script.Parent.Parent.ShopCards)
local Types = require(script.Parent.Parent.Types)

local REFRESH_SECONDS = 0.25

local PlaytimeRewards = {}

type Tile = {
	Frame: Frame,
	Button: GuiButton?,
}

local boostNames: { [string]: string } = {}
for _, boost in MonetizationConfig.Boosts do
	boostNames[boost.Key] = boost.DisplayName
end

function PlaytimeRewards.new(context: Types.Context, gui: ScreenGui): Types.Screen
	local trove = Trove.new()
	ViewportScale.Bind(gui, trove)

	local player = Players.LocalPlayer
	local dataController = context.Controllers.DataController
	local texts = PlaytimeRewardConfig.Texts
	local results = PlaytimeRewardConfig.Results
	local rewards = PlaytimeRewardConfig.Rewards
	local tiles: { Tile } = {}
	local isBusy = false

	local panel = gui:FindFirstChild("Panel", true)
	local body = if panel then panel:FindFirstChild("Body") else nil
	local card = if body then body:FindFirstChild("Card") else nil
	local list = if card then card:FindFirstChild("Tiles") else nil
	local template = if list then list:FindFirstChild("TileTemplate") else nil
	if
		not (body and body:IsA("Frame") and card and card:IsA("Frame") and template and template:IsA("Frame"))
	then
		warn(`[PlaytimeRewards] Missing Panel.Body.Card.Tiles.TileTemplate in {gui:GetFullName()}`)
	end

	if panel then
		local header = panel:FindFirstChild("Header")
		if header then
			for _, name in { "Title", "TitleShadow" } do
				local label = header:FindFirstChild(name, true)
				if label and label:IsA("TextLabel") then
					label.Text = texts.Title
				end
			end
			local fill = header:FindFirstChild("Fill", true)
			if fill then
				BlockButton.Paint(fill, PlaytimeRewardConfig.HeaderColors)
			end
		end
		local close = panel:FindFirstChild("CloseButton", true)
		if close and close:IsA("GuiButton") then
			trove:Connect(close.Activated, function()
				context.Close(PlaytimeRewardConfig.ScreenName)
			end)
		end
	end
	if body and body:IsA("Frame") and card and card:IsA("Frame") then
		ShopCards.Paint(body, card, RobuxShopConfig.Palettes[PlaytimeRewardConfig.TilePalette])
		ShopCards.SetText(card, "Subtitle", texts.Subtitle)
	end

	local function elapsed(): number
		local startedAt = dataController:Get({ "PlaytimeRewards", "StartedAt" })
		if type(startedAt) ~= "number" or startedAt <= 0 then
			return 0
		end
		return math.max(0, workspace:GetServerTimeNow() - startedAt)
	end

	local function isClaimed(index: number): boolean
		return dataController:Get({ "PlaytimeRewards", "Claimed", tostring(index) }) == true
	end

	local function rewardText(index: number, reward: PlaytimeRewardConfig.Reward): string
		local parts: { string } = {}
		for _, item in reward.Items do
			if item.Kind == "Cash" then
				local cash = player:GetAttribute(PlaytimeRewardConfig.CashAttributePrefix .. index)
				local amount = if type(cash) == "number" then NumberFormat.Compact(cash) else "..."
				table.insert(parts, string.format(texts.CashReward, amount))
			elseif item.Kind == "Potion" and item.Potion then
				local potion = PotionConfig.Potions[item.Potion]
				table.insert(parts, if potion then potion.DisplayName else item.Potion)
			elseif item.Kind == "Boost" and item.Boost then
				local name = boostNames[item.Boost] or item.Boost
				table.insert(parts, string.format(texts.BoostReward, name, (item.Seconds or 0) // 60))
			end
		end
		return table.concat(parts, texts.Join)
	end

	local function claim(index: number, button: GuiButton?)
		if isBusy then
			return
		end
		isBusy = true
		task.spawn(function()
			local result = Packets.ClaimPlaytimeReward:Fire(index)
			isBusy = false
			local isSuccess = result == results.Claimed or result == results.AlreadyClaimed
			if isSuccess then
				LocalSound.Play(PlaytimeRewardConfig.ClaimSound)
			end
			context.Feedback(button, isSuccess)
		end)
	end

	if list and template and template:IsA("Frame") then
		template.Visible = false
		for index, reward in rewards do
			local frame = template:Clone()
			frame.Name = `Tile{index}`
			frame.LayoutOrder = index
			frame.Visible = true
			ShopCards.SetText(frame, "Time", string.format(texts.Minutes, reward.Minutes))
			ShopCards.SetIcon(frame, reward.Icon, true)
			local button = ShopCards.Find(frame, "ClaimButton")
			if button then
				trove:Connect(button.Activated, function()
					local left = reward.Minutes * 60 - elapsed()
					if isClaimed(index) or left > 0 then
						context.Feedback(button, false)
						return
					end
					claim(index, button)
				end)
			end
			frame.Parent = list
			trove:Add(frame)
			table.insert(tiles, { Frame = frame, Button = button })
		end
	end

	local menuButton: Frame? = nil
	local timerLabel = "Timer"
	local bounceTween: Tween? = nil

	local function setMenuText(name: string, text: string)
		if menuButton then
			ShopCards.SetText(menuButton, name, text)
		end
	end

	local function refresh()
		local seconds = elapsed()
		local readyCount = 0
		local nextLeft: number? = nil
		for index, reward in rewards do
			local claimed = isClaimed(index)
			local left = reward.Minutes * 60 - seconds
			if not claimed then
				if left <= 0 then
					readyCount += 1
				elseif not nextLeft or left < nextLeft then
					nextLeft = left
				end
			end
			local tile = tiles[index]
			if tile then
				ShopCards.SetText(tile.Frame, "Reward", rewardText(index, reward))
				if claimed then
					ShopCards.SetButton(tile.Button, texts.Claimed, PlaytimeRewardConfig.WaitingColors)
				elseif left <= 0 then
					ShopCards.SetButton(tile.Button, texts.Claim, PlaytimeRewardConfig.ReadyColors)
				else
					ShopCards.SetButton(
						tile.Button,
						ShopCards.Clock(math.ceil(left)),
						PlaytimeRewardConfig.WaitingColors
					)
				end
			end
		end
		if not menuButton then
			return
		end
		local isDone = readyCount == 0 and nextLeft == nil
		menuButton.Visible = not isDone
		setMenuText(
			timerLabel,
			if readyCount > 0 then texts.Ready else ShopCards.Clock(math.ceil(nextLeft or 0))
		)
		local badge = menuButton:FindFirstChild(PlaytimeRewardConfig.BadgeName)
		if badge and badge:IsA("GuiObject") then
			badge.Visible = readyCount > 0
			local mark = badge:FindFirstChild("Mark")
			if mark and mark:IsA("TextLabel") then
				mark.Text = tostring(readyCount)
			end
		end
	end

	local function bindMenuButton(buttonFrame: Instance)
		if not buttonFrame:IsA("Frame") then
			warn(`[PlaytimeRewards] {buttonFrame:GetFullName()} is not a Frame`)
			return
		end
		menuButton = buttonFrame
		setMenuText("Label", texts.ButtonLabel)
		local click = buttonFrame:FindFirstChild("Button")
		if click and click:IsA("GuiButton") then
			trove:Connect(click.Activated, function()
				local uiController = context.Controllers.UIController
				if uiController and uiController:IsOpen(PlaytimeRewardConfig.ScreenName) then
					context.Close(PlaytimeRewardConfig.ScreenName)
				else
					context.Open(PlaytimeRewardConfig.ScreenName)
				end
			end)
		end
		local icon = buttonFrame:FindFirstChild("Icon")
		if icon and icon:IsA("ImageLabel") then
			local info = TweenInfo.new(0.12, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 3, true)
			trove:Add(task.spawn(function()
				while true do
					task.wait(PlaytimeRewardConfig.BounceEverySeconds)
					local badge = buttonFrame:FindFirstChild(PlaytimeRewardConfig.BadgeName)
					if badge and badge:IsA("GuiObject") and badge.Visible and buttonFrame.Visible then
						icon.Rotation = -PlaytimeRewardConfig.BounceDegrees
						bounceTween =
							TweenService:Create(icon, info, { Rotation = PlaytimeRewardConfig.BounceDegrees })
						if bounceTween then
							bounceTween:Play()
							bounceTween.Completed:Wait()
						end
						icon.Rotation = 0
					end
				end
			end))
		end
		refresh()
	end

	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	local path = PlaytimeRewardConfig.ButtonContainerPath
	if playerGui then
		trove:AddPromise(WaitFor.Child(playerGui, path[1], 15)
			:andThen(function(menuGui: Instance)
				return WaitFor.Descendant(menuGui, PlaytimeRewardConfig.ButtonName, 15)
			end)
			:andThen(bindMenuButton)
			:catch(function()
				warn(`[PlaytimeRewards] Missing {table.concat(path, ".")}.{PlaytimeRewardConfig.ButtonName}`)
			end))
	end

	trove:Add(task.spawn(function()
		while true do
			refresh()
			task.wait(REFRESH_SECONDS)
		end
	end))
	trove:Add(function()
		if bounceTween then
			bounceTween:Cancel()
		end
	end)

	return {
		Modal = true,
		StartsOpen = false,
		Open = function(_self: Types.Screen)
			refresh()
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

return PlaytimeRewards
