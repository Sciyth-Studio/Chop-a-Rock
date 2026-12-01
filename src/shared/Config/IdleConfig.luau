--!strict

export type IdleSettings = {
	RejoinAfterSeconds: number,
	TeleportDataKey: string,
	ArrivalNoticeKind: string,
	ArrivalNoticeText: string,
	ArrivalNoticeDelaySeconds: number,
}

local IdleConfig: IdleSettings = {
	RejoinAfterSeconds = 18 * 60,
	TeleportDataKey = "IdleRejoin",
	ArrivalNoticeKind = "Info",
	ArrivalNoticeText = "You were idle, so we rejoined you!",
	ArrivalNoticeDelaySeconds = 8,
}

return table.freeze(IdleConfig)
