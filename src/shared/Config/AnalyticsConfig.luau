--!strict

export type CashFlow = {
	Type: string,
	Sku: string,
}

export type Funnel = {
	Name: string,
	Steps: { [string]: number },
	StepNames: { string },
}

export type AnalyticsSettings = {
	Currency: string,
	SkuSeparator: string,
	Sources: { [string]: CashFlow },
	Sinks: { [string]: CashFlow },
	RobuxShopFunnel: Funnel,
	PromptKinds: { string },
	Events: { [string]: string },
	FirstEventPrefix: string,
}

local gameplay = Enum.AnalyticsEconomyTransactionType.Gameplay.Name
local shop = Enum.AnalyticsEconomyTransactionType.Shop.Name
local purchase = Enum.AnalyticsEconomyTransactionType.IAP.Name
local reward = Enum.AnalyticsEconomyTransactionType.TimedReward.Name

local AnalyticsConfig: AnalyticsSettings = {
	Currency = "Cash",
	SkuSeparator = ":",
	Sources = {
		Chop = table.freeze({ Type = gameplay, Sku = "Chop" }),
		StormRock = table.freeze({ Type = gameplay, Sku = "StormRock" }),
		GoldenRock = table.freeze({ Type = gameplay, Sku = "GoldenRock" }),
		DiamondRock = table.freeze({ Type = gameplay, Sku = "DiamondRock" }),
		Boss = table.freeze({ Type = gameplay, Sku = "Boss" }),
		Pad = table.freeze({ Type = gameplay, Sku = "Pad" }),
		Offline = table.freeze({ Type = reward, Sku = "Offline" }),
		SellPets = table.freeze({ Type = shop, Sku = "SellPets" }),
		IndexClaim = table.freeze({ Type = gameplay, Sku = "IndexClaim" }),
		CashPack = table.freeze({ Type = purchase, Sku = "CashPack" }),
		GiftCashPack = table.freeze({ Type = purchase, Sku = "GiftCashPack" }),
		StarterPack = table.freeze({ Type = purchase, Sku = "StarterPack" }),
		OfflineClaim = table.freeze({ Type = purchase, Sku = "OfflineClaim" }),
		FreeGift = table.freeze({ Type = reward, Sku = "FreeGift" }),
	},
	Sinks = {
		Aura = table.freeze({ Type = shop, Sku = "Aura" }),
		PedestalSlot = table.freeze({ Type = shop, Sku = "PedestalSlot" }),
		TrainingUpgrade = table.freeze({ Type = shop, Sku = "TrainingUpgrade" }),
		BaseUpgrade = table.freeze({ Type = shop, Sku = "BaseUpgrade" }),
	},
	RobuxShopFunnel = {
		Name = "RobuxShop",
		Steps = table.freeze({ Opened = 1, Prompted = 2, Purchased = 3 }),
		StepNames = table.freeze({ "Opened", "Prompted", "Purchased" }),
	},
	PromptKinds = { "Product", "Pass" },
	Events = {
		FreeGiftClaimed = "FreeGiftClaimed",
		BossWin = "BossWin",
	},
	FirstEventPrefix = "Event",
}

table.freeze(AnalyticsConfig.Sources)
table.freeze(AnalyticsConfig.Sinks)
table.freeze(AnalyticsConfig.RobuxShopFunnel)
table.freeze(AnalyticsConfig.PromptKinds)
table.freeze(AnalyticsConfig.Events)

return table.freeze(AnalyticsConfig)
