--!strict

export type SettingsSettings = {
	Toggles: { string },
	Sliders: { string },
	SoundSliders: { [string]: string },
	MaxVolumePercent: number,
	VolumeStepPercent: number,
	LowGraphicsAttribute: string,
	ScreenShakeAttribute: string,
	LowGraphicsEmitScale: number,
	AutoSellRow: string,
	AutoSellKey: string,
	AutoSellToggle: string,
	AutoSellOffText: string,
	EggModePanelHeight: number,
	TopbarImage: string,
	TopbarCaption: string,
	TopbarOrder: number,
	TopbarAlignment: string,
	TopbarImageScale: number,
}

local SettingsConfig: SettingsSettings = {
	Toggles = { "LowGraphics", "Notifications", "AutoEquip", "ScreenShake" },
	Sliders = { "MusicVolume", "SoundEffectsVolume" },
	SoundSliders = {
		MusicVolume = "Music",
		SoundEffectsVolume = "SoundEffects",
	},
	MaxVolumePercent = 100,
	VolumeStepPercent = 10,
	LowGraphicsAttribute = "LowGraphics",
	ScreenShakeAttribute = "ScreenShake",
	LowGraphicsEmitScale = 0.4,
	AutoSellRow = "AutoSellRow",
	AutoSellKey = "AutoSellUpTo",
	AutoSellToggle = "AutoSellToggle",
	AutoSellOffText = "Off",
	EggModePanelHeight = 520,
	TopbarImage = "rbxassetid://129560734755623",
	TopbarCaption = "Settings",
	TopbarOrder = 2,
	TopbarAlignment = "Left",
	TopbarImageScale = 0.62,
}

return table.freeze(SettingsConfig)
