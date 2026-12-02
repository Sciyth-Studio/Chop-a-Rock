--!strict

export type WelcomeBackSettings = {
	RaysImage: string,
	RaysColor: Color3,
	RaysTransparency: number,
	RaysDegreesPerSecond: number,
}

local WelcomeBackConfig: WelcomeBackSettings = {
	RaysImage = "rbxassetid://98918865309369",
	RaysColor = Color3.fromRGB(255, 255, 200),
	RaysTransparency = 0.35,
	RaysDegreesPerSecond = 20,
}

return table.freeze(WelcomeBackConfig)
