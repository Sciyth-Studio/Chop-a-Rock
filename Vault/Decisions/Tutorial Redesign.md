---
description: 2026-12-02 approved and built (not playtested) - from-scratch tutorial that runs through the first Silver Aura and its payoff (train to the Boulder, chop it), with the Free Gift and Desert pan folded in; aura and Boulder hints retired; funnel v3; save migration maps old steps.
type: decision
---
# Tutorial redesign (proposed 2026-12-02)

User: "I think we need to recreate the tutorial from scratch so that it's as seamless as possible to match the current game. it ending right before silver aura effectively didn't do anything." Status: **approved 2026-12-02 and built, not playtested.** User picks: stop at the Boulder (Upgrade Popup takes over after), and Silver Aura x1.5 (Jade x1.75 so it stays above Silver; drafts). All wording and numbers are drafts.

## What a new player gets today (Balance Simulator timeline + code, 2026-12-02)
- Loading cover ("Chop to load") → 22.6 s intro → tutorial: train to 4 → walk to the Forest, chop a forced-Perfect Stone → Huge Fox drops, coached Guardian fight, grab → place it in the pen → walk to the Free Gift pad → Desert pan → "Tutorial complete!" banner, 5 min 2x Luck, Mystery Rock lands (opens at 15 min). About 1.5-2 min.
- Then the staggered hints: Aura ("Save up $x/$150", buy Silver, train 3 reps), Boulder (train to 20, chop a Boulder), Cannon (at 500 Strength). Upgrade Popup cards are held while any hint runs.
- Sim goal timeline from a fresh start: Silver $150 0:25, Jade $2,400 1:35, Bronze stand $8k 2:50, Desert 4:10, Volt 4:40, Iron 5:10, Solar 7:10, Base level 2 $500k 9:40. Playtime reward 1 at 5 min.
- **Where it drops them:** the banner says "complete" with $0-50 and nothing bought. The loop (chop → cash → upgrade → train faster → bigger rock) is never closed inside the tutorial; the aura hint reads as "after the tutorial", so it feels like nothing happened.
- Silver Aura is only x1.25 training (+2 walk speed). On its own that isn't "noticeably faster", so the payoff has to be shown (glow, bigger "+" numbers, reaching the Boulder), or Silver gets a bigger number (user's call).

## Proposed flow (one tutorial, "complete" only at the very end)
| # | Goal | Line (≤4 words) | Points at | Completes when |
|---|---|---|---|---|
| 1 | Train | "Break the boards! 1/4" | your stand, Train prompt | Strength 4 (Rock Break rocks may pop up; no extra step) |
| 2 | Chop | "Chop a rock!" | nearest Stone, walk to Forest | first Stone breaks (forced Perfect) |
| 3 | Grab | "Grab your Pet!" | the Fox, coached fight | Fox in hand |
| 4 | Place | "Place your Pet!" | your pen | Pet placed |
| 5 | Earn | "Chop for cash! $x/$150" | nearest Stone | cash ≥ Silver price (skipped if already there) |
| 6 | Aura | "Buy the Silver Aura!" | Shops → Aura pad, Buy spotlight | Silver owned |
| 7 | Gift | "Claim your free gift!" | lobby gift pad (next to the shops) | standing on the pad, or already claimed |
| 8 | Feel it | "Train to 20!" | your stand (Base teleport) | Strength 20, the Boulder unlock; "Your aura trains faster!" detail |
| 9 | Boulder | "Chop a Boulder!" | nearest Boulder (Launch/walk) | first Boulder break |
| 10 | Finale | Desert pan "New zones to unlock!" | Desert gate | pan ends → banner, 2x Luck, Mystery Rock |

Estimated 3.5-4 min. Pads stay locked only until the step that needs them; chopping is free from step 5.

## Reuse / retire
- Steps 1-4 reuse today's code (targets, coached fight, pen). Step 5-6 reuse the aura hint's Save/Buy views, step 8-9 the Boulder hint's views. `AuraHintService` and `RockHintService` retire.
- Free Gift step and Desert pan are kept (steps 7, 10). Cannon hint stays a staggered hint at 500 Strength.
- After the tutorial, the Upgrade Popup takes over (Jade, Bronze stand, base level).

## Funnel v3
1 Train, 2 Chop, 3 GrabAnimal, 4 PlaceAnimal, 5 EarnCash, 6 BuyAura, 7 FreeGift, 8 TrainWithAura, 9 ChopBoulder, 10 Done, 11 SecondStand, 12 DesertReached, 13 FirstBaseUpgrade, 14 Played30Min, 15 Played60Min. SecondAnimal, AuraBought/Trained and FirstBoulder become tutorial steps.

## Saves (no progress reset)
`Tutorial.Step` numbers change (Done 7 → 10), so the migration runs in `PlayerData.Migrate` before the replica exists, keyed on `FunnelVersion < 3`: old Done 7 → new Done; old 6 (gift) → 7; old 4/5 → 4; 1-3 unchanged. Old `Furthest` > 7 → `LastMilestone`. Mid-step players resume at the mapped step, and the server's `decide` moves them forward at once if they already own the aura, are past 20 Strength or have broken a Boulder. Players already past the tutorial stay Done; their aura and Boulder hints are set Done silently and the Upgrade Popup covers them.

Related: [[Tutorial]], [[Launch Checklist]], [[Upgrade Popup]], [[Free Gift]], [[Analytics]]

## Build (2026-12-02, passes check.ps1, not playtested)
- `Tutorial.luau`: steps Train 1, Chop 2, GetGeode 3, Place 4, Earn 5, BuyAura 6, Gift 7, TrainAura 8, Boulder 9, Done 10, then SecondStand 11, DesertReached 12, FirstBaseUpgrade 13, Played30Min 14, Played60Min 15. `Open` is kept as an alias of Place for the egg-mode code. `AuraPrice` and `BoulderStrength` come from `AuraConfig` tier `TutorialConfig.AuraTier` (2) and `RockConfig[BoulderRockKey]` ("Second"). Gates: chopping is allowed in every step but Train; grabbing animals from step 3; the aura can be bought from Earn; `TutorialPads` (Shop, FreeGift) open from Earn, while the Sell and Cannon shops read "Finish the tutorial!".
- `Tutorial.Migrate` (called from `PlayerData.Migrate`, before the replica exists) maps v1/v2 saves: old 1-3 stay the same, 4 and 5 become 4, 6 becomes 5 (Earn), 7+ becomes Done. Old `Furthest` ≥ 7 becomes `LastMilestone`. Sets `FunnelVersion = 3`.
- `TutorialService.decide` loops `decideOnce` so a save that already meets later goals skips ahead in one check (stopping at the gift pad unless the gift is claimed). Training stops when leaving Train or TrainAura. The milestone ladder is now SecondStand, then DesertReached (CannonHint Done), then FirstBaseUpgrade, then playtime.
- Client: titles with counters ("Chop for cash! $87/$150", "Train with your aura! 12/20"). While training in TrainAura the detail is "Your aura trains faster!". BuyAura uses the Aura teleport through the Shops fan, then "Step on red pad", then a spotlight on `Shop…Tier2.BuyButton`, and the Shop closes when the step advances. Earn and Boulder walk to the nearest Stone or Boulder with the chop prompt text; the meter arrow only shows on the first Stone.
- Retired: `AuraHintService`, `RockHintService`, shared and client `AuraHint`/`RockHint`, the `TutorialConfig.AuraHint`/`RockHint` settings, and the admin "Aura Hint"/"Boulder Hint" reset choices. Old `Hints.Aura*`/`Hints.Rock*` keys stay in saves unread. Their custom events (`AuraHint`, `RockHint`) no longer log. The cannon hint is unchanged.
- Egg mode (`DropMode = "Egg"`) is no longer guided past step 3. The tutorial assumes Animal mode.
