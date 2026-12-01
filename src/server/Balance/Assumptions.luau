--!strict

export type Assumptions = {
	Zones: { string },
	QualityShare: { Perfect: number, Great: number, Good: number, Mid: number, Bad: number },
	CycleFractionPerRound: number,
	WalkSecondsPerRock: number,
	ChopLuck: number,
	RockBreakMultiplier: number,
	StepSeconds: number,
	MaxSeconds: number,
	Targets: {
		FirstSessionMinutes: number,
		FirstSessionWindowMinutes: number,
		MaxGoalGapFirstMinutes: number,
		MaxGoalGapLaterMinutes: number,
		MinutesPerDay: number,
		ContentDays: number,
		PetShareMin: number,
		PetShareMax: number,
	},
}

local Assumptions: Assumptions = {
	Zones = {
		"Forest",
		"Desert",
		"Jungle",
		"Ocean",
		"Snow",
		"Swamp",
		"Savanna",
		"Bamboo",
		"Volcano",
		"Ruins",
	},
	QualityShare = { Perfect = 0.2, Great = 0.25, Good = 0.3, Mid = 0.15, Bad = 0.1 },
	CycleFractionPerRound = 0.5,
	WalkSecondsPerRock = 4,
	ChopLuck = 1.5,
	RockBreakMultiplier = 1.69,
	StepSeconds = 5,
	MaxSeconds = 12 * 3600,
	Targets = {
		FirstSessionMinutes = 30.7,
		FirstSessionWindowMinutes = 45,
		MaxGoalGapFirstMinutes = 5,
		MaxGoalGapLaterMinutes = 8,
		MinutesPerDay = 45,
		ContentDays = 7,
		PetShareMin = 0.3,
		PetShareMax = 0.5,
	},
}

return table.freeze(Assumptions)
