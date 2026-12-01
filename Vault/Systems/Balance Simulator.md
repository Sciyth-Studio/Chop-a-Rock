---
description: Luau balance simulator (built 2026-11-22) in src/server/Balance, modelled on the user's SimulatedBalancingExample.rbxl Tree Farm example; reads the live configs, a greedy bot plays to the top of Ruins, prints zone times, Pets share and goal gaps against the Balance Model targets; core loop only
type: system
---
# Balance Simulator

Built 2026-11-22 from the user's example place `SimulatedBalancingExample.rbxl` (a "Tree Farm" idle-game sim: `EconomyConfig` + a greedy `EconomySimulator` + boards). User picks: **core loop only**, **in the repo, Studio-only**, **complements** the [[Balance Model]] (the spreadsheet stays the planning tool), output to the Output window.

## Run it
Studio command bar (Edit mode is fine), or `execute_luau` through MCP:
`require(game.ServerScriptService.Balance).Print()`. `.Report()` returns the text and `.Run()` the raw result. Nothing requires it at runtime, so it never runs on live servers.

## Files (`src/server/Balance`)
- `Assumptions.luau`: the only hand-typed numbers. Player behaviour (chop quality mix 20/25/30/15/10, luck x1.5, Rock Break x1.69, 4 s walk per rock, half a bar cycle per round) and the targets copied from the Balance Model (30.7 min first session, 5 / 8 min goal gaps, 45 min a day, 7 days, Pets share 30-50%).
- `Economy.luau`: formulas over the real configs (`RockConfig`, `RockSpawnConfig`, `CannonConfig`, `TrainingConfig`, `AuraConfig`, `BaseUpgradeConfig`, `PetConfig`, `HatchOdds.AnimalChances`, `ChopZones.StrengthProgress`).
- `Simulator.luau`: 5 s steps. It buys the cheapest affordable stand, aura or base level, then trains if the next rock unlock is nearer than the next purchase, else chops the best-paying rock. Pets come from the expected animal drops (one per break), and the best `PenSlots` of them earn all the time.
- `Report.luau`: summary, zone table, goal timeline and flags.

## Limits
- Pets are modelled on the **animal drop (No Eggs)** loop, but `AnimalDropConfig.DropMode` is still `"Egg"` in code.
- Left out: bosses, weather, golden rocks, Hot Streak, potions, Index bonus, passes, offline, master chops, selling and bag space.
- The Pets share counts Pet cash earned while training too, so it reads higher than the spreadsheet's.

## First run (2026-11-22)
3:27:35 to the top of Ruins (spreadsheet: about 227 min), the first session ends in the Jungle, 4.6 days of content. 20 flags: Pets share 52-85% in every zone after the Forest, and goal gaps over 8 min from the Swamp on (the longest is 15:00 before the Dark Matter stand). The late stand prices are the main gap.
