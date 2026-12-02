---
description: Playtime rewards (approved and built 2026-12-01, not playtested) - five free rewards at 5/10/15/30/50 min of a session (cash from Pet earnings, Luck Potion, 2x Cash boost, Double Potion), Rewards button with countdown under Index, "Free Rewards" panel; PlaytimeRewardService, PlaytimeRewardConfig, Screens/PlaytimeRewards
type: system
updated: 2026-12-01
---
# Playtime Rewards

For [[Launch Checklist]] §3 (session length; target 30.7 min, [[Target 90th Percentile]]). The user approved the proposal on 2026-12-01 ("i think this is ok"). All numbers and wording are drafts.

## Design (approved)
| Time | Reward |
|---|---|
| 5 min | Cash: 1 min of the player's Pet income, at least 3 zone geodes |
| 10 min | Luck Potion x1 (goes to the bag) |
| 15 min | Cash: 2 min of Pet income, at least 6 geodes |
| 30 min | 2x Cash boost, 5 min (the paid boost, as a free trial: [[Boosts Lead Into Passes]]) |
| 50 min | Double Potion x1 + cash: 5 min of Pet income, at least 15 geodes |

- **Potions:** the user accepted that this is a second potion source; until now [[Potions]] were boss-only.
- **Per session, not daily.** Claiming is manual, so AFK players collect nothing until they return. A rejoin within 10 min (`RejoinGraceSeconds`) keeps the timer and the claims, so [[Idle Rejoin]] at 18 min and disconnects don't reset it. Offline time doesn't count.
- **Why Pet income and not geodes:** a zone geode is about 3 s of income in the Forest and about 77 s in the Ruins (Balance Simulator, 2026-12-01), so geodes alone scale unevenly. Geodes are only the floor for players with no Pets placed.
- **Balance (estimate; the simulator doesn't model rewards):** about +2 min of income before 30 min. The first session still ends in the Jungle and the Ocean comes 1-2 min sooner. Over 50 min it's about +10 min of income (15-20% faster). No zone is skipped.

## How it works
- `PlaytimeRewardService`: on `PlayerLoaded` it sets `PlaytimeRewards.StartedAt` (os.time), or shifts it forward when resuming within the grace period. `PlayerReleasing` writes `LastAt` directly. `ClaimPlaytimeReward(index)` checks `os.time() - StartedAt >= Minutes*60 - 2` and not claimed, sets `Claimed[index]` first, then grants: `AdjustCash` (flow `PlaytimeReward`, TimedReward, SKU `PlaytimeReward:Reward<n>`), `PotionService:Grant`, `BoostService:AddPersonal`.
- A 1 s loop sends a one-time "Free reward ready!" notification per reward and keeps the player attributes `PlaytimeRewardCash<n>` (cash per reward from `PedestalService:GetIncomeRate`) current for the panel.
- Data: `PlaytimeRewards = { StartedAt, LastAt, Claimed = { ["1"] = true } }` in `PlayerData` (template + validation; Reconcile fills it in, no schema bump).
- Analytics: funnel `PlaytimeRewards` (steps "5 min" … "50 min") per session, plus the cash economy events. Both are defined in `PlaytimeRewardConfig`, not `AnalyticsConfig`.
- Admin: `playtime <min>` (Events tab, "Playtime Rewards +min (0 resets)") moves `StartedAt` back; 0 resets the timer and the claims.

## UI (Studio)
- `MenuButtons.Container.RewardsButton`: a clone of `IndexButton`, LayoutOrder 3 (under Index; the grid is centred, so Shop and Index moved up 56 px). Pink fill (255,40,160), outlined gift icon, "Rewards" label in the top half and an italic white `Timer` + `TimerShadow` under it ("4:59" / "Ready!"). Its `Badge` shows how many rewards are ready, and the icon wobbles while any are ready. It hides once all five are claimed. It's driven by `Screens/PlaytimeRewards`, not `MenuButtons.luau`.
- `StarterGui.PlaytimeRewards`: a copy of the Free Gift panel, 1040x610. The header is painted pink by code, title "Free Rewards". The card is painted with the `Magenta` palette and holds `Subtitle` and `Tiles`, with a hidden `TileTemplate` (176x330: `Time`, `Icon`, `Reward` in Green style, block `ClaimButton`: green "Claim!", grey countdown, grey "Claimed").
- Backup: `ServerStorage.UIBackup["MenuButtons.BeforeRewardsButton"]`.

Related: [[Free Gift]], [[Potions]], [[Analytics]], [[Balance Simulator]]
