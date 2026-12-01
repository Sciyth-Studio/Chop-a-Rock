--!strict

local AnimalDropConfig = require(script.Parent.AnimalDropConfig)

export type MenuButton = {
	Name: string,
	Screen: string,
}

export type TrainingOffer = {
	Replaces: string,
	Button: string,
	Key: string,
	BoostProductIndex: number,
	Title: string,
	PriceLabelName: string,
	BoostPriceFormat: string,
	PassPriceFormat: string,
	RefreshSeconds: number,
}

export type MenuButtonSettings = {
	ButtonSuffix: string,
	ClickButtonName: string,
	Buttons: { MenuButton },
	TrainingOffer: TrainingOffer,
	Badge: {
		Buttons: { string },
		BadgeName: string,
		LabelName: string,
		Symbol: string,
		WiggleEverySeconds: number,
		WiggleDegrees: { number },
		WiggleStepSeconds: number,
	},
}

local buttons: { MenuButton } = {
	{ Name = "Shop", Screen = "RobuxShop" },
	{ Name = "Index", Screen = "Index" },
	{ Name = "Pets", Screen = "ActivePets" },
}
if AnimalDropConfig.DropMode ~= "Animal" then
	table.insert(buttons, { Name = "Egg", Screen = "GrowingEggs" })
end

local MenuButtonConfig: MenuButtonSettings = {
	ButtonSuffix = "Button",
	ClickButtonName = "Button",
	Buttons = buttons,
	TrainingOffer = {
		Replaces = "Index",
		Button = "Strength",
		Key = "Strength",
		BoostProductIndex = 1,
		Title = "x2 Strength",
		PriceLabelName = "Price",
		BoostPriceFormat = "Only %s",
		PassPriceFormat = "Forever %s",
		RefreshSeconds = 0.5,
	},
	Badge = {
		Buttons = { "Index" },
		BadgeName = "Badge",
		LabelName = "Mark",
		Symbol = "!",
		WiggleEverySeconds = 3,
		WiggleDegrees = { -16, 14, -10, 6, 0 },
		WiggleStepSeconds = 0.08,
	},
}

return table.freeze(MenuButtonConfig)
