--!strict

export type Colors = {
	Edge: Color3,
	Center: Color3,
	Studs: Color3,
}

export type GrowingEggsSettings = {
	Screen: string,
	ClosesScreen: string,
	FallbackIcon: string,
	BarWidthOffset: number,
	BarReadyWidthOffset: number,
	OpenColors: Colors,
	ReadyText: string,
	RefreshSeconds: number,
	BarColors: Colors,
	ReadyBarColors: Colors,
	GrowAllColors: Colors,
	GrowAllDisabledColors: Colors,
}

local GrowingEggsConfig: GrowingEggsSettings = {
	Screen = "GrowingEggs",
	ClosesScreen = "ActivePets",
	FallbackIcon = "rbxassetid://88606902814397",
	BarWidthOffset = -116,
	BarReadyWidthOffset = -248,
	OpenColors = {
		Edge = Color3.fromRGB(0, 190, 40),
		Center = Color3.fromRGB(150, 255, 120),
		Studs = Color3.fromRGB(0, 120, 20),
	},
	ReadyText = "Ready!",
	RefreshSeconds = 0.25,
	BarColors = {
		Edge = Color3.fromRGB(0, 190, 40),
		Center = Color3.fromRGB(150, 255, 120),
		Studs = Color3.fromRGB(0, 120, 20),
	},
	ReadyBarColors = {
		Edge = Color3.fromRGB(255, 190, 0),
		Center = Color3.fromRGB(255, 240, 120),
		Studs = Color3.fromRGB(190, 120, 0),
	},
	GrowAllColors = {
		Edge = Color3.fromRGB(255, 170, 0),
		Center = Color3.fromRGB(255, 235, 90),
		Studs = Color3.fromRGB(200, 110, 0),
	},
	GrowAllDisabledColors = {
		Edge = Color3.fromRGB(120, 120, 120),
		Center = Color3.fromRGB(215, 215, 215),
		Studs = Color3.fromRGB(70, 70, 70),
	},
}

return table.freeze(GrowingEggsConfig)
