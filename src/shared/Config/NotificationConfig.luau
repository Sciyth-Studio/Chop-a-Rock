--!strict

local WeatherConfig = require(script.Parent.WeatherConfig)

export type NotificationSettings = {
	Kinds: { [string]: boolean },
	KindStyles: { [string]: string },
	KindHoldSeconds: { [string]: number },
	UnmutedKinds: { [string]: boolean },
	FallbackKind: string,
	SoundKey: string,
	MaxVisible: number,
	FadeInSeconds: number,
	HoldSeconds: number,
	FadeOutSeconds: number,
	RepeatSuffix: string,
	PinnedLayoutOrder: number,
	PinPopFromScale: number,
	PinPopSeconds: number,
	IconGapPixels: number,
	MinScreenScale: number,
}

local NotificationConfig: NotificationSettings = {
	Kinds = {
		Info = true,
		Purchase = true,
		Unlock = true,
		Event = true,
		Modifier = true,
		Error = true,
		Tutorial = true,
		Pass = true,
		Announcement = true,
	},
	KindStyles = {
		Pass = "Gold",
		Announcement = "Gold",
	},
	KindHoldSeconds = {
		Announcement = 8,
	},
	UnmutedKinds = {
		Announcement = true,
	},
	FallbackKind = "Info",
	SoundKey = "SFX_Notification",
	MaxVisible = 4,
	FadeInSeconds = 0.15,
	HoldSeconds = 2.5,
	FadeOutSeconds = 0.6,
	RepeatSuffix = " x",
	PinnedLayoutOrder = -1000,
	PinPopFromScale = 0.9,
	PinPopSeconds = 0.25,
	IconGapPixels = 10,
	-- Phones scale the 1080p layout down to about 0.36, which made the 36 px text about 13 px.
	MinScreenScale = 0.6,
}

for key in WeatherConfig.Modifiers do
	NotificationConfig.Kinds[WeatherConfig.NoticeKindPrefix .. key] = true
end

return table.freeze(NotificationConfig)
