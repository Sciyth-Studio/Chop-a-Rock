--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local AssetRegistry = require(ReplicatedStorage.AssetRegistry)
local ConfettiConfig = require(ReplicatedStorage.Config.ConfettiConfig)
local LocalSound = require(ReplicatedStorage.Utils.LocalSound)
local LowGraphics = require(ReplicatedStorage.Utils.LowGraphics)
local PetConfig = require(ReplicatedStorage.Config.PetConfig)
local RarityConfig = require(ReplicatedStorage.Config.RarityConfig)
local ViewportScale = require(ReplicatedStorage.Utils.ViewportScale)
local Trove = require(ReplicatedStorage.Packages.Trove)
local WaitFor = require(ReplicatedStorage.Packages.WaitFor)
local Pieces = require(script.Pieces)
local Triggers = require(script.Triggers)

type TroveInstance = typeof(Trove.new())

export type BurstOptions = {
	Silent: boolean?,
}

local ConfettiController = {
	Name = "ConfettiController",
	_trove = nil :: TroveInstance?,
}

local controllers: { [string]: any } = {}
local layer: GuiObject? = nil
local template: Frame? = nil
local live: { Pieces.Piece } = {}
local pool: { Frame } = {}
local stepConnection: RBXScriptConnection? = nil
local lastBurstAt = -math.huge
local lastRank = 0

local function takeFrame(parent: GuiObject, source: Frame): Frame
	local pooled = table.remove(pool)
	if pooled then
		return pooled
	end
	local frame = source:Clone()
	frame.Name = "Piece"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BorderSizePixel = 0
	frame.Active = false
	frame.Interactable = false
	frame.Parent = parent
	return frame
end

local function step(dt: number)
	local current = layer
	if not current then
		return
	end
	local height = current.AbsoluteSize.Y
	local index = 1
	while index <= #live do
		local piece = live[index]
		if Pieces.Step(piece, dt, height) then
			index += 1
		else
			piece.Frame.Visible = false
			table.insert(pool, piece.Frame)
			live[index] = live[#live]
			live[#live] = nil
		end
	end
	if #live == 0 and stepConnection then
		stepConnection:Disconnect()
		stepConnection = nil
	end
end

local function playSound(kind: ConfettiConfig.Kind)
	local asset = AssetRegistry.get(ConfettiConfig.SoundKey)
	if not asset:IsA("Sound") then
		asset:Destroy()
		return
	end
	asset.Volume *= kind.SoundVolumeScale
	LocalSound.PlayInstance(asset)
	task.delay(math.max(asset.TimeLength, 1) + 1, function()
		if asset.Parent then
			asset:Destroy()
		end
	end)
end

function ConfettiController.Burst(_self: any, kindName: string, options: BurstOptions?)
	local kind = ConfettiConfig.Kinds[kindName]
	if not kind then
		warn(`[ConfettiController] Unknown confetti kind "{kindName}"`)
		return
	end
	local now = os.clock()
	if now - lastBurstAt < ConfettiConfig.CooldownSeconds and kind.Rank <= lastRank then
		return
	end
	lastBurstAt = now
	lastRank = kind.Rank
	if not (options and options.Silent) then
		playSound(kind)
	end
	local current = layer
	local source = template
	if not current or not source then
		return
	end
	local size = current.AbsoluteSize
	if size.X <= 0 or size.Y <= 0 then
		return
	end
	local aspect = size.X / size.Y
	local pixelScale = math.max(ViewportScale.Compute(size), ConfettiConfig.MinScreenScale)
	local count =
		math.floor(kind.Pieces * (if LowGraphics.IsOn() then ConfettiConfig.LowGraphicsPieceScale else 1))
	count = math.min(count, ConfettiConfig.MaxLivePieces - #live)
	for index = 1, count do
		local cannon = kind.Cannons[(index - 1) % #kind.Cannons + 1]
		table.insert(live, Pieces.Make(takeFrame(current, source), kind, cannon, aspect, pixelScale))
	end
	if #live > 0 and not stepConnection then
		stepConnection = RunService.RenderStepped:Connect(step)
	end
end

function ConfettiController.Celebrate(_self: any, trigger: string, options: BurstOptions?)
	local kindName = ConfettiConfig.Triggers[trigger]
	if kindName then
		ConfettiController:Burst(kindName, options)
	end
end

function ConfettiController.CelebrateHatch(_self: any, rarity: string, size: string?, petKey: string)
	local rank = table.find(RarityConfig.Order, rarity) or 0
	local minRank = table.find(RarityConfig.Order, ConfettiConfig.HatchMinRarity) or math.huge
	local pet = PetConfig.Pets[petKey]
	local isBossPet = pet ~= nil and pet.BossPet == true
	local isBigSize = size ~= nil and ConfettiConfig.HatchSizes[size] == true
	if rank >= minRank or isBossPet or isBigSize then
		ConfettiController:Celebrate("Hatch")
	end
end

function ConfettiController.Init(self: any, registry: { [string]: any })
	self._trove = Trove.new()
	controllers = registry
end

function ConfettiController.Start(self: any)
	local trove = self._trove :: TroveInstance
	trove:Add(function()
		if stepConnection then
			stepConnection:Disconnect()
			stepConnection = nil
		end
		table.clear(live)
		table.clear(pool)
		layer = nil
		template = nil
	end)
	trove:AddPromise(WaitFor.Child(Players.LocalPlayer, "PlayerGui", 15)
		:andThen(function(playerGui: Instance)
			return WaitFor.Child(playerGui, ConfettiConfig.GuiName, 15)
		end)
		:andThen(function(gui: Instance)
			if not gui:IsA("ScreenGui") then
				error(`{gui:GetFullName()} is a {gui.ClassName}, not a ScreenGui`)
			end
			gui.ResetOnSpawn = false
			local foundLayer = gui:FindFirstChild(ConfettiConfig.LayerName)
			local foundTemplate = foundLayer and foundLayer:FindFirstChild(ConfettiConfig.TemplateName)
			if
				not foundLayer
				or not foundLayer:IsA("GuiObject")
				or not foundTemplate
				or not foundTemplate:IsA("Frame")
			then
				error(
					`needs {ConfettiConfig.LayerName}.{ConfettiConfig.TemplateName} Frame in {gui:GetFullName()}`
				)
			end
			foundTemplate.Visible = false
			layer = foundLayer
			template = foundTemplate
		end)
		:catch(function(problem: any)
			warn(`[ConfettiController] Confetti pieces disabled (sound still plays): {tostring(problem)}`)
		end))
	Triggers.Bind(controllers, function(kindName: string)
		ConfettiController:Burst(kindName)
	end, trove)
end

function ConfettiController.Destroy(self: any)
	local trove = self._trove :: TroveInstance?
	if trove then
		trove:Destroy()
		self._trove = nil
	end
end

return ConfettiController
