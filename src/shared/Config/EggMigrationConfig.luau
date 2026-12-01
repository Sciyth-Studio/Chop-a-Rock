--!strict

export type EggMigrationSettings = {
	RetryBoostKey: string,
	RetryBoostSeconds: number,
	NoticeKind: string,
	NoticeDelaySeconds: number,
	BoostTries: number,
	HatchedOneText: string,
	HatchedManyFormat: string,
	RetryBoostFormat: string,
}

local EggMigrationConfig: EggMigrationSettings = {
	RetryBoostKey = "Double",
	RetryBoostSeconds = 900,
	NoticeKind = "Event",
	NoticeDelaySeconds = 6,
	BoostTries = 10,
	HatchedOneText = "Eggs are gone! Your egg hatched into a Pet.",
	HatchedManyFormat = "Eggs are gone! Your %d eggs hatched into Pets.",
	RetryBoostFormat = "Your Retry credits became %d min of Double Animals!",
}

return table.freeze(EggMigrationConfig)
