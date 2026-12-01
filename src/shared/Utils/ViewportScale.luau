--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ScaleConfig = require(ReplicatedStorage.Config.ScaleConfig)

local ViewportScale = {}

function ViewportScale.Compute(viewport: Vector2): number
	if viewport.X <= 0 or viewport.Y <= 0 then
		return 1
	end
	return math.min(
		viewport.X / ScaleConfig.ReferenceWidthPixels,
		viewport.Y / ScaleConfig.ReferenceHeightPixels
	)
end

function ViewportScale.ApplyToBillboard(billboard: BillboardGui)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local value = ViewportScale.Compute(camera.ViewportSize)
	for _, descendant in billboard:GetDescendants() do
		if descendant:IsA("UIScale") and descendant.Name == ScaleConfig.ScaleName then
			descendant.Scale = value
		end
	end
	local size = billboard.Size
	billboard.Size = UDim2.new(size.X.Scale, size.X.Offset * value, size.Y.Scale, size.Y.Offset * value)
end

function ViewportScale.Bind(root: Instance, trove: any)
	local scales: { UIScale } = {}
	for _, descendant in root:GetDescendants() do
		if descendant:IsA("UIScale") and descendant.Name == ScaleConfig.ScaleName then
			table.insert(scales, descendant)
		end
	end
	if #scales == 0 then
		warn(`[ViewportScale] Missing UIScale "{ScaleConfig.ScaleName}" in {root:GetFullName()}`)
		return
	end

	local anchored: { [GuiObject]: UDim2 } = {}
	for _, uiScale in scales do
		local parent = uiScale.Parent
		if
			uiScale:GetAttribute(ScaleConfig.ScalePositionAttribute) == true
			and parent
			and parent:IsA("GuiObject")
		then
			anchored[parent] = parent.Position
		end
	end

	local function refresh()
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local value = ViewportScale.Compute(camera.ViewportSize)
		for _, uiScale in scales do
			local multiplier = uiScale:GetAttribute(ScaleConfig.MultiplierAttribute)
			local minimum = uiScale:GetAttribute(ScaleConfig.MinScaleAttribute)
			local scaled = if type(multiplier) == "number" then value * multiplier else value
			if type(minimum) == "number" then
				scaled = math.max(scaled, minimum)
			end
			if uiScale.Scale ~= scaled then
				uiScale.Scale = scaled
			end
		end
		for frame, position in anchored do
			frame.Position = UDim2.new(
				position.X.Scale,
				position.X.Offset * value,
				position.Y.Scale,
				position.Y.Offset * value
			)
		end
	end

	local function watchCamera()
		local camera = workspace.CurrentCamera
		if camera then
			trove:Connect(camera:GetPropertyChangedSignal("ViewportSize"), refresh)
		end
		refresh()
	end

	trove:Connect(workspace:GetPropertyChangedSignal("CurrentCamera"), watchCamera)
	watchCamera()
end

return ViewportScale
