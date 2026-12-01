--!strict

local AnimalDropConfig = require(script.Parent.AnimalDropConfig)

export type RewardKind = number

export type PoolEntry = {
	Weight: number,
	Kind: RewardKind,
	Keys: { string },
	Count: number,
	IsEach: boolean,
}

local Kinds = table.freeze({
	Potion = 1,
	Egg = 2,
	Pet = 3,
})

local pool: { PoolEntry } = {
	{ Weight = 42, Kind = Kinds.Potion, Keys = { "Strength", "Hatch" }, Count = 3, IsEach = false },
	{ Weight = 27, Kind = Kinds.Potion, Keys = { "Luck" }, Count = 3, IsEach = false },
	{
		Weight = 20,
		Kind = Kinds.Potion,
		Keys = { "Luck", "Strength", "Hatch", "Speed", "Focus" },
		Count = 1,
		IsEach = true,
	},
	{ Weight = 8, Kind = Kinds.Egg, Keys = {}, Count = 1, IsEach = false },
}

local BossChestConfig = table.freeze({
	Kinds = Kinds,
	Pool = table.freeze(pool),
	EachKey = "Each",
	ModelKey = "Model_Boss_Chest",
	LidName = "Lid",
	PotionModelKeys = table.freeze({
		Luck = "Model_Potion_Luck",
		Strength = "Model_Potion_Strength",
		Hatch = if AnimalDropConfig.DropMode == "Animal" then "Model_Potion_Double" else "Model_Potion_Hatch",
		Speed = "Model_Potion_Speed",
		Focus = "Model_Potion_Focus",
	}),
	GlassName = "Glass",
	GlassTransparency = 0.55,
	InwardStuds = 22,
	TriggerStuds = 30,
	WaitTimeoutSeconds = 120,
	WaitingText = "Your Boss Chest is waiting at the entrance!",
	DropHeightStuds = 180,
	FallSeconds = 1.3,
	FallSpins = 2,
	FallTiltDegrees = 25,
	OpenDelaySeconds = 3,
	ChestScale = 1.6,
	SquashSeconds = 0.35,
	HopStuds = 2.5,
	ShakeStuds = 2.2,
	ShakeSeconds = 0.7,
	EffectColor = Color3.fromRGB(170, 0, 255),
	OpenColor = Color3.fromRGB(255, 200, 25),
	ImpactScale = 1.6,
	OpenBurstScale = 0.9,
	FallSoundKey = "SFX_Cannon_Whoosh",
	ImpactSoundKey = "SFX_Cannon_Land",
	LidOpenDegrees = 110,
	LidOpenSeconds = 0.35,
	RiseStuds = 7,
	RiseSeconds = 0.6,
	ItemStuds = 3.2,
	EachRingStuds = 2.4,
	ShuffleSeconds = 2,
	ShuffleSwaps = 10,
	HoldSeconds = 1.2,
	FlySeconds = 0.8,
	HeadOffsetStuds = 2.5,
	ShrinkTo = 0.15,
	ChestFadeSeconds = 0.6,
	ChestLingerSeconds = 1.5,
	SpinDegreesPerSecond = 90,
	LandSoundKey = "SFX_Boss_BigLand",
	OpenSoundKey = "SFX_Hatch_Rare",
	RevealSoundKey = "SFX_Level_Up",
	TickSoundKey = "SFX_UI_Tab",
	TickPitchStart = 0.8,
	TickPitchEnd = 1.6,
	TickMinGapSeconds = 0.05,
	OutlineColor = Color3.new(1, 1, 1),
	SilhouetteColor = Color3.new(0, 0, 0),
})

return BossChestConfig
