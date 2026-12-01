--!strict

local AnimalDropConfig = require(script.Parent.AnimalDropConfig)

export type Event = {
	Key: string,
	Weight: number,
}

export type Clock = {
	Name: string,
	PeriodSeconds: number,
	OffsetSeconds: number,
	Events: { Event },
	KeyAttribute: string,
	AtAttribute: string,
}

export type EventClockSettings = {
	Clocks: { Clock },
}

local weatherEvents: { Event } = { { Key = "Weather", Weight = 60 } }
if AnimalDropConfig.DropMode ~= "Animal" then
	table.insert(weatherEvents, { Key = "GeodeFall", Weight = 40 })
end

local EventClockConfig: EventClockSettings = {
	Clocks = {
		{
			Name = "Weather",
			PeriodSeconds = 300,
			OffsetSeconds = 0,
			Events = weatherEvents,
			KeyAttribute = "WeatherClockEvent",
			AtAttribute = "WeatherClockAt",
		},
		{
			Name = "Boss",
			PeriodSeconds = 900,
			OffsetSeconds = 150,
			Events = {
				{ Key = "DiamondRock", Weight = 20 },
				{ Key = "BigCroc", Weight = 80 / 3 },
				{ Key = "BoulderCrab", Weight = 80 / 3 },
				{ Key = "FrostYeti", Weight = 80 / 3 },
			},
			KeyAttribute = "BossClockEvent",
			AtAttribute = "BossClockAt",
		},
	},
}

return table.freeze(EventClockConfig)
