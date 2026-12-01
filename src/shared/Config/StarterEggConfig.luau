--!strict

export type StarterEggSettings = {
	Key: string,
	DisplayName: string,
	MysteryText: string,
	ReadyText: string,
	PromptText: string,
	PetKey: string,
	HatchSeconds: number,
	ModelKey: string,
	Scale: number,
	ModifierKey: string,
	DropRangeStuds: number,
	MarkerLeadSeconds: number,
	FallSeconds: number,
	FallHeightStuds: number,
	SaveSeconds: number,
	PromptRangeStuds: number,
	Tag: string,
	ModelName: string,
	OwnerAttribute: string,
	LandsAtAttribute: string,
	EndsAtAttribute: string,
	Color: Color3,
	EffectScale: number,
	ShakeStuds: number,
	ShakeSeconds: number,
	SpinSecondsPerTurn: number,
	BobStuds: number,
	BobSeconds: number,
	OutlineSeconds: number,
	LabelHeightStuds: number,
	LabelMaxDistance: number,
	FallingText: string,
	LandedText: string,
	ReadyNoticeText: string,
	BagFullText: string,
	SpotPartName: string,
}

local AnimalDropConfig = require(script.Parent.AnimalDropConfig)

local isAnimal = AnimalDropConfig.DropMode == "Animal"

local StarterEggConfig: StarterEggSettings = {
	Key = "StarterEgg",
	DisplayName = if isAnimal then "Mystery Rock" else "Mystery Egg",
	MysteryText = "???",
	ReadyText = "Ready!",
	PromptText = if isAnimal then "Chop" else "Open",
	PetKey = "Capybara",
	HatchSeconds = 900,
	ModelKey = if isAnimal then "Model_Rock_RuinsThird" else "Model_Egg_RuinsRune",
	Scale = if isAnimal then 0.35 else 1.8,
	ModifierKey = "Eclipsed",
	DropRangeStuds = 120,
	MarkerLeadSeconds = 2.5,
	FallSeconds = 1.4,
	FallHeightStuds = 260,
	SaveSeconds = 30,
	PromptRangeStuds = 14,
	Tag = "StarterEgg",
	ModelName = "StarterEgg",
	OwnerAttribute = "OwnerUserId",
	LandsAtAttribute = "LandsAt",
	EndsAtAttribute = "EndsAt",
	Color = Color3.fromRGB(190, 0, 255),
	EffectScale = 1.6,
	ShakeStuds = 1.2,
	ShakeSeconds = 0.7,
	SpinSecondsPerTurn = 8,
	BobStuds = 0.6,
	BobSeconds = 2.5,
	OutlineSeconds = 3,
	LabelHeightStuds = 2,
	LabelMaxDistance = 400,
	FallingText = "Something is falling on your base...",
	LandedText = if isAnimal
		then "A Mystery Rock landed on your base! Stay 15 min to chop it"
		else "A Mystery Egg landed on your base! Stay 15 min to open it",
	ReadyNoticeText = if isAnimal
		then "Your Mystery Rock is ready to chop!"
		else "Your Mystery Egg is ready to open!",
	BagFullText = if isAnimal then "Bag full! Sell Pets to chop it" else "Bag full! Sell Pets to open it",
	SpotPartName = "MysteryRockSpot",
}

return table.freeze(StarterEggConfig)
