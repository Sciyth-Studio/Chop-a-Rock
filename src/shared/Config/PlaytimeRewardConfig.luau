--!strict

local AnalyticsConfig = require(script.Parent.AnalyticsConfig)
local IconConfig = require(script.Parent.IconConfig)
local PotionConfig = require(script.Parent.PotionConfig)

export type ItemKind = "Cash" | "Potion" | "Boost"

export type Item = {
	Kind: ItemKind,
	PetMinutes: number?,
	MinGeodes: number?,
	Potion: string?,
	Boost: string?,
	Amount: number?,
	Seconds: number?,
}

export type Reward = {
	Minutes: number,
	Items: { Item },
	Icon: string,
}

export type PlaytimeRewardSettings = {
	Rewards: { Reward },
	RejoinGraceSeconds: number,
	ClaimToleranceSeconds: number,
	TickSeconds: number,
	CashAttributePrefix: string,
	ScreenName: string,
	ButtonContainerPath: { string },
	ButtonName: string,
	ButtonFillColor: Color3,
	BadgeName: string,
	HeaderColors: { Edge: Color3, Center: Color3, Studs: Color3 },
	TilePalette: string,
	ReadyColors: { Edge: Color3, Center: Color3, Studs: Color3 },
	WaitingColors: { Edge: Color3, Center: Color3, Studs: Color3 },
	BounceDegrees: number,
	BounceEverySeconds: number,
	Results: {
		Claimed: string,
		NotReady: string,
		AlreadyClaimed: string,
		Failed: string,
	},
	Texts: {
		Title: string,
		Subtitle: string,
		ButtonLabel: string,
		Ready: string,
		Claim: string,
		Claimed: string,
		Minutes: string,
		CashReward: string,
		BoostReward: string,
		Join: string,
		ReadyNotice: string,
		ClaimedNotice: string,
	},
	NoticeKind: string,
	ClaimSound: string,
	CashFlow: AnalyticsConfig.CashFlow,
	Funnel: AnalyticsConfig.Funnel,
	AdminMaxMinutes: number,
}

local luck = PotionConfig.Potions.Luck
local double = PotionConfig.Potions.Hatch

local PlaytimeRewardConfig: PlaytimeRewardSettings = {
	Rewards = {
		table.freeze({
			Minutes = 5,
			Items = { table.freeze({ Kind = "Cash" :: ItemKind, PetMinutes = 1, MinGeodes = 3 } :: Item) },
			Icon = IconConfig.Cash1,
		}),
		table.freeze({
			Minutes = 10,
			Items = { table.freeze({ Kind = "Potion" :: ItemKind, Potion = luck.Key, Amount = 1 } :: Item) },
			Icon = luck.Icon,
		}),
		table.freeze({
			Minutes = 15,
			Items = { table.freeze({ Kind = "Cash" :: ItemKind, PetMinutes = 2, MinGeodes = 6 } :: Item) },
			Icon = IconConfig.Cash3,
		}),
		table.freeze({
			Minutes = 30,
			Items = { table.freeze({ Kind = "Boost" :: ItemKind, Boost = "Cash", Seconds = 300 } :: Item) },
			Icon = IconConfig.Money,
		}),
		table.freeze({
			Minutes = 50,
			Items = {
				table.freeze({ Kind = "Potion" :: ItemKind, Potion = double.Key, Amount = 1 } :: Item),
				table.freeze({ Kind = "Cash" :: ItemKind, PetMinutes = 5, MinGeodes = 15 } :: Item),
			},
			Icon = IconConfig.Cash5,
		}),
	},
	RejoinGraceSeconds = 600,
	ClaimToleranceSeconds = 2,
	TickSeconds = 1,
	CashAttributePrefix = "PlaytimeRewardCash",
	ScreenName = "PlaytimeRewards",
	ButtonContainerPath = { "MenuButtons", "Container" },
	ButtonName = "RewardsButton",
	ButtonFillColor = Color3.fromRGB(255, 40, 160),
	BadgeName = "Badge",
	HeaderColors = table.freeze({
		Edge = Color3.fromRGB(230, 0, 140),
		Center = Color3.fromRGB(255, 140, 220),
		Studs = Color3.fromRGB(150, 0, 90),
	}),
	TilePalette = "Magenta",
	ReadyColors = table.freeze({
		Edge = Color3.fromRGB(70, 190, 0),
		Center = Color3.fromRGB(190, 255, 60),
		Studs = Color3.fromRGB(40, 130, 0),
	}),
	WaitingColors = table.freeze({
		Edge = Color3.fromRGB(120, 120, 120),
		Center = Color3.fromRGB(215, 215, 215),
		Studs = Color3.fromRGB(70, 70, 70),
	}),
	BounceDegrees = 8,
	BounceEverySeconds = 2,
	Results = table.freeze({
		Claimed = "Claimed",
		NotReady = "NotReady",
		AlreadyClaimed = "AlreadyClaimed",
		Failed = "Failed",
	}),
	Texts = table.freeze({
		Title = "Free Rewards",
		Subtitle = "Keep playing to unlock free rewards!",
		ButtonLabel = "Rewards",
		Ready = "Ready!",
		Claim = "Claim!",
		Claimed = "Claimed",
		Minutes = "%d min",
		CashReward = "$%s",
		BoostReward = "%s %d min",
		Join = " + ",
		ReadyNotice = "Free reward ready! Open Rewards to claim it.",
		ClaimedNotice = "Reward claimed!",
	}),
	NoticeKind = "Unlock",
	ClaimSound = "SFX_Money_Gain",
	CashFlow = table.freeze({
		Type = Enum.AnalyticsEconomyTransactionType.TimedReward.Name,
		Sku = "PlaytimeReward",
	}),
	Funnel = {
		Name = "PlaytimeRewards",
		Steps = table.freeze({ Reward1 = 1, Reward2 = 2, Reward3 = 3, Reward4 = 4, Reward5 = 5 }),
		StepNames = table.freeze({ "5 min", "10 min", "15 min", "30 min", "50 min" }),
	},
	AdminMaxMinutes = 120,
}

table.freeze(PlaytimeRewardConfig.Rewards)
table.freeze(PlaytimeRewardConfig.Funnel)
return table.freeze(PlaytimeRewardConfig)
