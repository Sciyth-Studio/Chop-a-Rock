--!strict

local IconConfig = require(script.Parent.IconConfig)
local ShopConfig = require(script.Parent.ShopConfig)

export type Kind = {
	Title: string,
	Lead: string,
	ButtonText: string,
	TeleportId: string,
	Icon: string,
	TintIcon: boolean,
	NameStyle: string,
	TileColor: Color3,
}

export type Card = {
	Kind: string,
	Name: string,
	Price: number?,
	Color: Color3?,
}

export type UpgradePopupSettings = {
	Screen: string,
	ShowSeconds: number,
	PopSeconds: number,
	CenterLighten: number,
	StudsDarken: number,
	FreeText: string,
	PriceThreshold: number,
	SoundKey: string,
	HoldWhileOpen: { string },
	HeaderColors: ShopConfig.MeterColors,
	ButtonColors: ShopConfig.MeterColors,
	Kinds: { [string]: Kind },
}

local UpgradePopupConfig: UpgradePopupSettings = {
	Screen = "UpgradePopup",
	ShowSeconds = 8,
	PopSeconds = 0.25,
	CenterLighten = 0.55,
	StudsDarken = 0.4,
	FreeText = "Free",
	PriceThreshold = 1e3,
	SoundKey = "SFX_Notification",
	HoldWhileOpen = { "ChopBar", "EnemyFight" },
	HeaderColors = {
		Edge = Color3.fromRGB(220, 0, 200),
		Center = Color3.fromRGB(255, 120, 240),
		Studs = Color3.fromRGB(140, 0, 130),
	},
	ButtonColors = ShopConfig.Palette.Green,
	Kinds = {
		Aura = {
			Title = "New Aura Unlocked!",
			Lead = "You can now buy",
			ButtonText = "Shop",
			TeleportId = "Aura",
			Icon = "rbxassetid://117629056330338",
			TintIcon = true,
			NameStyle = "Red",
			TileColor = Color3.fromRGB(150, 0, 255),
		},
		Training = {
			Title = "New Stand Unlocked!",
			Lead = "You can now buy",
			ButtonText = "Go",
			TeleportId = "TrainingUpgrade",
			Icon = IconConfig.Strength,
			TintIcon = false,
			NameStyle = "Strength",
			TileColor = Color3.fromRGB(255, 120, 0),
		},
		Base = {
			Title = "Base Upgrade Ready!",
			Lead = "You can now upgrade to",
			ButtonText = "Go",
			TeleportId = "BaseUpgrade",
			Icon = IconConfig.Pet,
			TintIcon = false,
			NameStyle = "Green",
			TileColor = Color3.fromRGB(0, 170, 40),
		},
		Cannon = {
			Title = "New Cannon Unlocked!",
			Lead = "You can now equip",
			ButtonText = "Shop",
			TeleportId = "Cannon",
			Icon = "rbxassetid://71640565838700",
			TintIcon = true,
			NameStyle = "Orange",
			TileColor = Color3.fromRGB(60, 60, 70),
		},
	},
}

return table.freeze(UpgradePopupConfig)
