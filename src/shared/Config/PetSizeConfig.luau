--!strict

export type Size = {
	DisplayName: string,
	Weight: number,
	Scale: number,
	TextStyle: string,
}

export type Cap = {
	KneeStuds: number,
	MaxStuds: number,
}

export type PetSizeSettings = {
	Order: { string },
	Sizes: { [string]: Size },
	DefaultKey: string,
	MaxBigShare: number,
	Attribute: string,
	Caps: {
		Pen: Cap,
		Held: Cap,
		Reveal: Cap,
	},
}

local PetSizeConfig: PetSizeSettings = {
	Order = { "Tiny", "Normal", "Big", "Giant", "Huge", "Colossal", "Mega", "Titan" },
	Sizes = {
		Tiny = { DisplayName = "Tiny", Weight = 15, Scale = 0.75, TextStyle = "Chrome" },
		Normal = { DisplayName = "Normal", Weight = 54, Scale = 1, TextStyle = "Chrome" },
		Big = { DisplayName = "Big", Weight = 18, Scale = 1.5, TextStyle = "Chrome" },
		Giant = { DisplayName = "Giant", Weight = 8, Scale = 2, TextStyle = "Chrome" },
		Huge = { DisplayName = "Huge", Weight = 3.5, Scale = 3, TextStyle = "Chrome" },
		Colossal = { DisplayName = "Colossal", Weight = 1.1, Scale = 5, TextStyle = "Chrome" },
		Mega = { DisplayName = "Mega", Weight = 0.3, Scale = 10, TextStyle = "Chrome" },
		Titan = { DisplayName = "Titan", Weight = 0.1, Scale = 20, TextStyle = "Chrome" },
	},
	DefaultKey = "Normal",
	MaxBigShare = 0.75,
	Attribute = "Size",
	Caps = {
		Pen = { KneeStuds = 24, MaxStuds = 40 },
		Held = { KneeStuds = 12, MaxStuds = 24 },
		Reveal = { KneeStuds = 24, MaxStuds = 40 },
	},
}

return table.freeze(PetSizeConfig)
