--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseLevels = require(ReplicatedStorage.Utils.BaseLevels)
local BlockButton = require(ReplicatedStorage.Utils.BlockButton)
local GeodeConfig = require(ReplicatedStorage.Config.GeodeConfig)
local GrowingEggsConfig = require(ReplicatedStorage.Config.GrowingEggsConfig)
local ItemIcons = require(ReplicatedStorage.Utils.ItemIcons)
local Packets = require(ReplicatedStorage.Packets)
local Trove = require(ReplicatedStorage.Packages.Trove)
local ViewportScale = require(ReplicatedStorage.Utils.ViewportScale)
local Types = require(script.Parent.Parent.Types)

type Row = {
	Frame: Frame,
	Fill: GuiObject?,
	Label: TextLabel?,
	Progress: GuiObject?,
	OpenButton: GuiButton?,
	GeodeKey: string,
	ReadyAt: number,
	TotalSeconds: number,
	IsReady: boolean?,
}

local GrowingEggs = {}

local function find(root: Instance, name: string, className: string): any
	local found = root:FindFirstChild(name, true)
	if found and found:IsA(className) then
		return found
	end
	warn(`[GrowingEggs] Missing {className} "{name}" in {root:GetFullName()}`)
	return nil
end

local function formatSeconds(seconds: number): string
	if seconds < 60 then
		return `{seconds}s`
	elseif seconds < 3600 then
		return `{seconds // 60}m {seconds % 60}s`
	end
	return `{seconds // 3600}h {(seconds % 3600) // 60}m`
end

function GrowingEggs.new(context: Types.Context, gui: ScreenGui): Types.Screen
	local trove = Trove.new()
	ViewportScale.Bind(gui, trove)
	local dataController = context.Controllers.DataController

	local list: ScrollingFrame? = find(gui, "List", "ScrollingFrame")
	local template: Frame? = find(gui, "RowTemplate", "Frame")
	local emptyLabel: TextLabel? = find(gui, "EmptyLabel", "TextLabel")
	local growAll: GuiButton? = find(gui, "GrowAllButton", "GuiButton")
	if template then
		template.Visible = false
	end

	local isOpen = false
	local rows: { [string]: Row } = {}
	local rowTrove = trove:Extend()

	local function paintGrowAll(isActive: boolean)
		if growAll then
			BlockButton.Paint(
				growAll:FindFirstChild("Fill", true),
				if isActive then GrowingEggsConfig.GrowAllColors else GrowingEggsConfig.GrowAllDisabledColors
			)
		end
	end

	local function update()
		local now = workspace:GetServerTimeNow()
		local isAnyGrowing = false
		for _, row in rows do
			local left = math.max(0, math.ceil(row.ReadyAt - now))
			local isReady = left <= 0
			isAnyGrowing = isAnyGrowing or not isReady
			local progress = if isReady then 1 else math.clamp(1 - left / math.max(row.TotalSeconds, 1), 0, 1)
			if row.Fill then
				row.Fill.Size = UDim2.fromScale(progress, 1)
				if row.IsReady ~= isReady then
					BlockButton.Paint(
						row.Fill,
						if isReady then GrowingEggsConfig.ReadyBarColors else GrowingEggsConfig.BarColors
					)
				end
			end
			row.IsReady = isReady
			if row.OpenButton then
				row.OpenButton.Visible = isReady
			end
			if row.Progress then
				row.Progress.Size = UDim2.new(
					1,
					if isReady
						then GrowingEggsConfig.BarReadyWidthOffset
						else GrowingEggsConfig.BarWidthOffset,
					row.Progress.Size.Y.Scale,
					row.Progress.Size.Y.Offset
				)
			end
			if row.Label then
				row.Label.Text = if isReady then GrowingEggsConfig.ReadyText else formatSeconds(left)
			end
		end
		paintGrowAll(isAnyGrowing)
	end

	local function rebuild()
		rowTrove:Clean()
		table.clear(rows)
		if not list or not template then
			return
		end
		local pads = dataController:Get({ "HatchPads" })
		local multiplier = BaseLevels.HatchMultiplier(dataController:Get({ "BaseLevel" }))
		local keys = {}
		if type(pads) == "table" then
			for indexText, record in pads do
				if type(record) == "table" and GeodeConfig.Geodes[record.GeodeKey] then
					table.insert(keys, indexText)
				end
			end
		end
		table.sort(keys, function(a, b)
			return pads[a].ReadyAt < pads[b].ReadyAt
		end)
		for order, indexText in keys do
			local record = pads[indexText]
			local frame = template:Clone()
			frame.Name = `Pad{indexText}`
			frame.LayoutOrder = order
			frame.Visible = true
			local icon = frame:FindFirstChild("Icon")
			if icon and icon:IsA("ImageLabel") then
				icon.Image = ItemIcons.Get("Geode", record.GeodeKey) or GrowingEggsConfig.FallbackIcon
			end
			local progress = frame:FindFirstChild("Progress")
			local fill = if progress then progress:FindFirstChild("Fill", true) else nil
			local label = if progress then progress:FindFirstChild("Label") else nil
			local openButton = frame:FindFirstChild("OpenButton")
			local padIndex = tonumber(indexText)
			if openButton and openButton:IsA("GuiButton") and padIndex then
				BlockButton.Paint(openButton:FindFirstChild("Fill", true), GrowingEggsConfig.OpenColors)
				local isSent = false
				rowTrove:Connect(openButton.Activated, function()
					if isSent then
						return
					end
					isSent = true
					Packets.OpenHatchPad:Fire(padIndex)
				end)
			end
			rows[indexText] = {
				Frame = frame,
				Fill = if fill and fill:IsA("GuiObject") then fill else nil,
				Label = if label and label:IsA("TextLabel") then label else nil,
				Progress = if progress and progress:IsA("GuiObject") then progress else nil,
				OpenButton = if openButton and openButton:IsA("GuiButton") then openButton else nil,
				GeodeKey = record.GeodeKey,
				ReadyAt = record.ReadyAt,
				TotalSeconds = math.ceil(GeodeConfig.Geodes[record.GeodeKey].HatchSeconds * multiplier),
			}
			frame.Parent = list
			rowTrove:Add(frame)
		end
		if emptyLabel then
			emptyLabel.Visible = #keys == 0
		end
		update()
	end

	trove:Add(dataController:Observe({ "HatchPads" }, function()
		if isOpen then
			rebuild()
		end
	end))

	if growAll then
		trove:Connect(growAll.Activated, function()
			Packets.GrowAllEggs:Fire()
		end)
	end

	local collapse: GuiButton? = find(gui, "CollapseButton", "GuiButton")
	if collapse then
		trove:Connect(collapse.Activated, function()
			context.Close(GrowingEggsConfig.Screen)
		end)
	end

	trove:Add(task.spawn(function()
		while true do
			task.wait(GrowingEggsConfig.RefreshSeconds)
			if isOpen then
				update()
			end
		end
	end))

	return {
		Modal = false,
		StartsOpen = false,
		Open = function(_self: Types.Screen)
			isOpen = true
			context.Close(GrowingEggsConfig.ClosesScreen)
			rebuild()
			gui.Enabled = true
		end,
		Close = function(_self: Types.Screen)
			isOpen = false
			gui.Enabled = false
			rowTrove:Clean()
			table.clear(rows)
		end,
		Destroy = function(_self: Types.Screen)
			trove:Destroy()
		end,
	}
end

return GrowingEggs
