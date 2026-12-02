--!strict

export type Destination = {
	Id: string,
	Label: string,
	IsBase: boolean,
	Marker: string,
}

export type TeleportSettings = {
	CooldownSeconds: number,
	PointsFolderName: string,
	BaseSpawnName: string,
	BaseArrivalName: string,
	ScreenName: string,
	ButtonSuffix: string,
	ClickButtonName: string,
	ContainerName: string,
	BarWidthPixels: number,
	StreamTimeoutSeconds: number,
	Destinations: { Destination },
	SignLandings: { [string]: string },
	SignBoardName: string,
	SignStandStuds: number,
	SignRayHeight: number,
	LaunchId: string,
	ShopFan: {
		Button: string,
		FanName: string,
		OptionSuffix: string,
		PopScaleName: string,
		Options: { string },
		Columns: number,
		GapScale: number,
		SpacingScale: number,
		ColumnSpacingScale: number,
		StaggerSeconds: number,
		OpenSeconds: number,
		CloseSeconds: number,
	},
}

local TeleportConfig: TeleportSettings = {
	CooldownSeconds = 0.2,
	PointsFolderName = "TeleportPoints",
	BaseSpawnName = "BaseSpawn",
	BaseArrivalName = "BaseArrival",
	ScreenName = "TeleportBar",
	ButtonSuffix = "Button",
	ClickButtonName = "Button",
	ContainerName = "Container",
	BarWidthPixels = 645,
	StreamTimeoutSeconds = 2,
	LaunchId = "Rocks",
	SignLandings = {
		BaseUpgrade = "BaseUpgradeSign",
		TrainingUpgrade = "TrainingUpgradeSign",
	},
	SignBoardName = "Board",
	SignStandStuds = 6,
	SignRayHeight = 20,
	Destinations = {
		{ Id = "Base", Label = "Base", IsBase = true, Marker = "" },
		{ Id = "Aura", Label = "Aura", IsBase = false, Marker = "AuraShop" },
		{ Id = "Sell", Label = "Sell", IsBase = false, Marker = "SellShop" },

		{ Id = "Cannon", Label = "Cannon", IsBase = false, Marker = "CannonShop" },
		{ Id = "Rocks", Label = "Launch", IsBase = false, Marker = "Rocks" },
	},
	ShopFan = {
		Button = "Shops",
		FanName = "ShopFan",
		OptionSuffix = "Option",
		PopScaleName = "PopScale",
		Options = { "Aura", "Cannon", "Sell" },
		Columns = 2,
		GapScale = 0.15,
		SpacingScale = 0.95,
		ColumnSpacingScale = 1.08,
		StaggerSeconds = 0.04,
		OpenSeconds = 0.28,
		CloseSeconds = 0.14,
	},
}

return table.freeze(TeleportConfig)
