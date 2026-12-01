--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Assumptions = require(script.Parent.Assumptions)
local Economy = require(script.Parent.Economy)
local NumberFormat = require(ReplicatedStorage.Utils.NumberFormat)
local Simulator = require(script.Parent.Simulator)

local Report = {}

local divider = string.rep("=", 72)
local goalKinds = { Stand = true, Aura = true, Base = true, Zone = true }

local function clock(seconds: number): string
	local total = math.floor(seconds + 0.5)
	local hours = total // 3600
	local minutes = (total % 3600) // 60
	local secs = total % 60
	if hours > 0 then
		return string.format("%d:%02d:%02d", hours, minutes, secs)
	end
	return string.format("%d:%02d", minutes, secs)
end

local function money(value: number): string
	return "$" .. NumberFormat.Compact(value)
end

local function gapLimit(time: number): number
	local targets = Assumptions.Targets
	local minutes = if time <= targets.FirstSessionWindowMinutes * 60
		then targets.MaxGoalGapFirstMinutes
		else targets.MaxGoalGapLaterMinutes
	return minutes * 60
end

local function zoneAt(result: Simulator.Result, time: number): string
	local name = result.Zones[1].Name
	for _, zone in result.Zones do
		if zone.EnterTime and zone.EnterTime <= time then
			name = zone.Name
		end
	end
	return name
end

function Report.Format(result: Simulator.Result): string
	local targets = Assumptions.Targets
	local lines: { string } = {}
	local flags: { string } = {}
	local function push(text: string)
		table.insert(lines, text)
	end
	local function section(title: string)
		push("")
		push(title)
		push(string.rep("-", #title))
	end

	push(divider)
	push("CHOP A ROCK - BALANCE SIMULATION")
	push(divider)
	push("Reads the live configs. Bot: buy the cheapest affordable stand, aura or base level;")
	push("train when the next rock unlock is nearer than the next purchase, else chop the best rock.")
	local share = Assumptions.QualityShare
	push(
		string.format(
			"Assumed chop mix P/G/Gd/M/B %d/%d/%d/%d/%d%%, luck x%.2f, Rock Break x%.2f, %ds walk per rock.",
			share.Perfect * 100,
			share.Great * 100,
			share.Good * 100,
			share.Mid * 100,
			share.Bad * 100,
			Assumptions.ChopLuck,
			Assumptions.RockBreakMultiplier,
			Assumptions.WalkSecondsPerRock
		)
	)

	local days = result.TotalSeconds / 60 / targets.MinutesPerDay
	section("AT A GLANCE")
	push(
		string.format(
			"  Top of %s .......... %s%s",
			result.Zones[#result.Zones].Name,
			clock(result.TotalSeconds),
			if result.IsFinished then "" else "  (NOT reached, hit the time cap)"
		)
	)
	push(
		string.format(
			"  First session (%.1f min) ends in %s",
			targets.FirstSessionMinutes,
			zoneAt(result, targets.FirstSessionMinutes * 60)
		)
	)
	push(string.format("  Days of content ...... %.1f at %d min a day", days, targets.MinutesPerDay))
	push(
		string.format(
			"  Final ................ %s stand, %s aura, base level %d, %s strength",
			Economy.StandName(result.StandTier),
			Economy.AuraName(result.AuraTier),
			result.BaseLevel,
			NumberFormat.Compact(result.FinalStrength)
		)
	)
	if not result.IsFinished then
		table.insert(flags, "INCOMPLETE: the bot did not reach the top rock within the time cap.")
	end
	if days < targets.ContentDays then
		table.insert(
			flags,
			string.format(
				"CONTENT: %.1f days at %d min a day, target %d.",
				days,
				targets.MinutesPerDay,
				targets.ContentDays
			)
		)
	end

	section("ZONES")
	push(
		string.format(
			"  %-8s %8s %6s %6s  %-16s %9s %9s %6s",
			"Zone",
			"Enter",
			"Min",
			"Train",
			"Best rock",
			"Chop/s",
			"Pets/s",
			"Pets%"
		)
	)
	for _, zone in result.Zones do
		local earned = zone.ChopCash + zone.PetCash
		local petShare = if earned > 0 then zone.PetCash / earned else 0
		local trainShare = if zone.Seconds > 0 then zone.TrainSeconds / zone.Seconds else 0
		push(
			string.format(
				"  %-8s %8s %6.1f %5d%%  %-16s %9s %9s %5d%%",
				zone.Name,
				if zone.EnterTime then clock(zone.EnterTime) else "-",
				zone.Seconds / 60,
				math.floor(trainShare * 100 + 0.5),
				zone.BestRock,
				money(zone.EndChopRate),
				money(zone.EndPetRate),
				math.floor(petShare * 100 + 0.5)
			)
		)
		if zone.Seconds > 0 and (petShare < targets.PetShareMin or petShare > targets.PetShareMax) then
			table.insert(
				flags,
				string.format(
					"PET SHARE: %s Pets earn %d%% of cash (target %d-%d%%).",
					zone.Name,
					math.floor(petShare * 100 + 0.5),
					targets.PetShareMin * 100,
					targets.PetShareMax * 100
				)
			)
		end
	end

	section("GOALS  (stands, auras, base levels, zones)")
	push(string.format("  %8s %7s  %-6s %-22s %s", "Time", "Gap", "Kind", "Goal", "Price"))
	local lastGoal = 0
	local longestGap, longestLabel = 0, "-"
	for _, event in result.Events do
		if goalKinds[event.Kind] then
			local gap = event.Time - lastGoal
			local isSlow = gap > gapLimit(event.Time)
			push(
				string.format(
					"  %8s %7s  %-6s %-22s %s%s",
					clock(event.Time),
					clock(gap),
					event.Kind,
					event.Label,
					if event.Price then money(event.Price) else "",
					if isSlow then "   << slow" else ""
				)
			)
			if isSlow then
				table.insert(
					flags,
					string.format(
						'GOAL GAP: %s before "%s" at %s (limit %d min).',
						clock(gap),
						event.Label,
						clock(event.Time),
						gapLimit(event.Time) // 60
					)
				)
			end
			if gap > longestGap then
				longestGap, longestLabel = gap, event.Label
			end
			lastGoal = event.Time
		end
	end
	push(string.format('  Longest gap: %s before "%s"', clock(longestGap), longestLabel))

	section(string.format("FLAGS  (%d)", #flags))
	if #flags == 0 then
		push("  None.")
	end
	for _, flag in flags do
		push("  ! " .. flag)
	end
	push(divider)
	return table.concat(lines, "\n")
end

return Report
