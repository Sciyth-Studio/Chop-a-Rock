--!strict

export type DropMode = "Egg" | "Animal"

export type Animal = {
	PetKey: string,
	Rarity: string,
	OneIn: number?,
	RestWeight: number?,
}

export type Zone = {
	ZoneLuck: number,
	Animals: { Animal },
}

export type AnimalDropSettings = {
	DropMode: DropMode,
	LuckyFrom: number,
	MaxLuckyShare: number,
	AnnounceTopCount: number,
	CelebrateFrom: number,
	LuckyFlashMin: number,
	LuckyFlashFormat: string,
	LuckLabelFormat: string,
	LuckLabelRevealLiftStuds: number,
	LaunchSeconds: number,
	LaunchHeightStuds: number,
	LandDistanceStuds: number,
	DoubleSpreadDegrees: number,
	ShuffleSeconds: number,
	ShuffleSwaps: number,
	ShowSeconds: number,
	HopSeconds: number,
	HopHeightStuds: number,
	GroundSeconds: number,
	MaxOnGround: number,
	PromptRangeStuds: number,
	PromptRangeSlackStuds: number,
	PromptText: string,
	BagFullText: string,
	RanAwayFormat: string,
	AnnouncementKind: string,
	AutoSellKind: string,
	AutoSoldFormat: string,
	FolderName: string,
	Zones: { [string]: Zone },
}

local RarityConfig = require(script.Parent.RarityConfig)

local function zone(
	zoneLuck: number,
	firstRarity: number,
	petKeys: { string },
	restWeights: { number },
	oneIns: { number }
): Zone
	local animals: { Animal } = {}
	for index, petKey in petKeys do
		local rarity = RarityConfig.Order[firstRarity + index - 1]
		if not rarity then
			error(`[AnimalDropConfig] no rarity at {firstRarity + index - 1} for {petKey}`)
		end
		table.insert(animals, {
			PetKey = petKey,
			Rarity = rarity,
			RestWeight = restWeights[index],
			OneIn = oneIns[index - #restWeights],
		})
	end
	return { ZoneLuck = zoneLuck, Animals = animals }
end

local AnimalDropConfig: AnimalDropSettings = {
	DropMode = "Animal",
	LuckyFrom = 4,
	MaxLuckyShare = 0.95,
	AnnounceTopCount = 2,
	CelebrateFrom = 4,
	LuckyFlashMin = 2,
	LuckyFlashFormat = "Lucky x%d!",
	LuckLabelFormat = "x%.2f",
	LuckLabelRevealLiftStuds = 8,
	LaunchSeconds = 0.6,
	LaunchHeightStuds = 10,
	LandDistanceStuds = 7,
	DoubleSpreadDegrees = 40,
	ShuffleSeconds = 1.5,
	ShuffleSwaps = 9,
	ShowSeconds = 2.5,
	HopSeconds = 0.4,
	HopHeightStuds = 3,
	GroundSeconds = 120,
	MaxOnGround = 4,
	PromptRangeStuds = 10,
	PromptRangeSlackStuds = 6,
	PromptText = "Grab",
	BagFullText = "Bag full! Sell Pets",
	RanAwayFormat = "%s ran away!",
	AnnouncementKind = "Event",
	AutoSellKind = "Event",
	AutoSoldFormat = "Auto-sold %s: +$%s",
	FolderName = "AnimalDrops",
	Zones = {
		Forest = zone(
			1,
			1,
			{ "Bunny", "Squirrel", "Fox", "Owl", "Bear", "Unicorn" },
			{ 59.78, 25 },
			{ 18, 66, 210, 2100 }
		),
		Desert = zone(
			1.5,
			1,
			{ "Gecko", "Armadillo", "Scorpion", "Vulture", "Camel", "Sphinx" },
			{ 57.2, 25 },
			{ 36, 170, 530, 4800 }
		),
		Jungle = zone(
			2,
			2,
			{ "Monkey", "Toucan", "Sloth", "Tiger", "Gorilla", "Panther" },
			{ 54.6, 25 },
			{ 49, 300, 820, 7400 }
		),
		Ocean = zone(
			4,
			2,
			{ "Pufferfish", "Clownfish", "Turtle", "Octopus", "Shark", "Narwhal" },
			{ 49.4, 25 },
			{ 42, 460, 1200, 7600 }
		),
		Snow = zone(
			5,
			3,
			{ "Penguin", "Seal", "Reindeer", "Walrus", "ArcticWolf", "WoollyMammoth" },
			{ 44.2, 25 },
			{ 50, 650, 1500, 11000 }
		),
		Swamp = zone(
			8,
			3,
			{ "Frog", "Duck", "Snail", "Beaver", "Anaconda", "Hydra" },
			{ 39, 25 },
			{ 54, 1100, 2400, 15000 }
		),
		Savanna = zone(
			12,
			4,
			{ "Zebra", "Giraffe", "Rhino", "Elephant", "Cheetah", "Lion" },
			{ 37, 25 },
			{ 49, 1500, 3700, 20000 }
		),
		Bamboo = zone(
			18,
			4,
			{ "Beetle", "Koi", "Crane", "Panda", "RedPanda", "MonkeySensei" },
			{ 35, 25 },
			{ 50, 2300, 6400, 29000 }
		),
		Volcano = zone(
			25,
			5,
			{ "Salamander", "ImpCat", "LavaTortoise", "Hellhound", "Dragon", "Phoenix" },
			{ 33, 25 },
			{ 58, 3700, 11000, 45000 }
		),
		Ruins = zone(
			40,
			5,
			{ "Bat", "Raven", "WizardCat", "GuardDog", "Minotaur", "NineTailedFox" },
			{ 31, 25 },
			{ 68, 6800, 22000, 89000 }
		),
	},
}

return table.freeze(AnimalDropConfig)
