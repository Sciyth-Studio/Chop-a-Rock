---
description: 5-step first-time tutorial (train, chop 1 Stone, grab the zone egg, take it home, open it and place the Pet, then a 3 s finish), no Skip, ends with 5 min of 2x Luck and the Starter Egg, followed by staggered hints; server owns the step in PlayerData, client draws one pinned line, a chest-height arrow ray, teleport-button spotlights, a chop-meter pointer and red pad locks. Built 2026-10-16.
type: system
updated: 2026-11-15
---
# Tutorial

Plan and decisions: `TutorialSystemPlan.md` (approved 2026-10-16). Pacing rule from the user: a training step lasts at most ~5 s, and a chopping step needs at most 3 rocks.

## Current steps (checked in code 2026-11-15)
Much of this note below is history (geode buying, Crack/Collect, shop spotlights). What the code does now:
1. **Train** "Break the boards!" to `TrainGoal` 4 Strength (needs a rep made during the step). Base teleport; TeleportBar and Toolbar hidden unless the Base teleport helps.
2. **Chop** "Chop a rock!" 1 Stone (`FirstChopRocks`), forced Perfect. **Walk** there: no teleport hint.
3. **GetGeode** "Grab your egg!" nearest zone geode (coached fight with the zone enemy). Walk, no teleport hint.
4. **Place** "Take your egg home!" to a hatch pad. Base teleport.
5. **Open** "Open your egg!", then "Place your Pet!" at the pen (the first Pet goes in your hand).
6. **Final** "You're ready! Go chop!" for 3 s, then Done: burst, `TutorialComplete` banner "Free 2x Luck!", 5 min Luck Potion timer, [[Starter Egg]].

All shop pads are locked during the tutorial (`Tutorial.IsPadOpen`), so there are no buy-button spotlights in the core tutorial any more.

**Launch button (2026-11-15):** the teleport hint uses each destination's `Label`, so it reads "Click Launch!" (it said "Click Rocks!" after the button was renamed). `Teleports` knows Launch fires your equipped cannon: with one equipped, the landing is that cannon's `Cannon<Zone>` marker, not the Forest gate, so no Launch hint shows for a Forest target and the "outside the zone" rule only applies to the gate. A new player has no cannon, so in the tutorial Launch still lands at `TeleportPoints.Rocks` (42, -205, checked in Studio).

**Walk to the Forest (user 2026-11-15):** "the tutorial should probably ask you to walk to forest instead of pressing the launch button to teleport since the launch doesn't really do that after". The Chop and GetGeode steps no longer spotlight Launch (`Teleports.destinationFor` returns nil for them). While the player is on the lobby side of the gate (behind `TutorialConfig.ForestGateMarker`, the `TeleportPoints.Rocks` marker facing +Z), the line reads `WalkToForestText` "Walk to the Forest!", with the arrow ray and camera turn pointing the way; inside the zone it falls back to the title until near the rock or egg. Bases are about 100-250 studs from the gate. The Launch button stays visible and still works if pressed. The Boulder hint still uses the Launch teleport (`RockHint.TeleportId`). Not playtested.

**Tap to chop:** chop prompt text follows `ChopConfig.PromptHoldSeconds` ("Click to chop", not "Click and hold") in the Chop and GetGeode steps, like the Boulder hint.

**Reward (user 2026-11-15):** 2x Luck instead of 2x Strength. `BoostService` adds `TasteSeconds` (300) to the Luck Potion timer (`PotionConfig.BoostKey(MonetizationConfig.TastePotionKey)`), so it shows the potion pill, gives x2 egg luck and counts down only in a zone (the potion's `CountsWhile = "InZone"`). Banner text is `MonetizationConfig.TasteText`. Still once per profile (`Offers.BoostTaste`). Not playtested.

## Steps (history)
`Tutorial.luau` (shared) numbered them: Train 1, Chop 2, BuyGeode 3, Crack 4, Collect 5, Final 6, Done 7 (now Train, Chop, GetGeode, Place, Open, Final, Done), then funnel-only milestones AuraBought 8, AuraTrained 9, SecondPet 10, SecondStand 11 (was FirstRebirth until 2026-11-09), Played30Min 12, Played60Min 13 (`Tutorial.LastMilestone`). 2026-10-27 (user, from Hud's Guide via the [[Launch Checklist]]): the aura, train-again and chop-again steps moved out to the staggered [[#Aura hint]], so the core is about a minute. Goals are in `TutorialConfig` (Strength 4). The chop cash goal is `TutorialConfig.GeodePrice` ($150), so changing it moves the step. Since 2026-10-19 the Forest Geode costs $500 everywhere else; during the BuyGeode step a single Forest geode costs `TutorialConfig.GeodePrice` instead (`Tutorial.GeodeCost`, used by `GeodeService/Purchasing` and the Geode Shop's price label, which also watches `Tutorial` data). Buying 3 costs full price. The $150 Forest geode had made hatch-and-sell pay ([[Balance Pass Oct 18]]).

## Server: `TutorialService`
- Owns `Tutorial = { Step, Taps, Furthest }` in `PlayerData`. New profiles start at 1. Old profiles with any progress are migrated to Done in `PlayerData.Migrate`. `DataService:ResetData` restarts it, and admin presets set Done unless the preset is fresh.
- `check(player)` runs every 0.25 s for every player:
  - Later milestones win: a hatched Pet goes to Collect, a held geode to Crack.
  - Cash dropping below the goal sends the step back.
  - Training steps need a rep made during the step (`TrainingService.Trained` adds to `Taps`).
  - Collect waits for `PedestalService.Collected`.
  - Final turns into Done after 3 s.
- Funnel: `LogOnboardingFunnelStepEvent` logs each step once, tracked by `Furthest`, filling in every step up to the furthest reached. Step 1 is logged on join. After Done, `milestone(data)` picks the highest milestone reached (60 / 30 min of `Playtime`, a second training stand (`TrainingTier` ≥ `SecondStandTier` 2), 2 Pet kinds in `Index.Pets`, Silver Aura bought, then aura hint Done) and logs up to it, so out-of-order milestones count as passed. Migrated old profiles and non-fresh admin presets start at `LastMilestone`. Thresholds in `TutorialConfig` (`SecondPetCount`, `Played30MinSeconds`, `Played60MinSeconds`). Economy events and the Robux shop funnel are in [[Analytics]].
- Gates, all through the shared module:
  - Chopping is refused outside the chop steps (`RockService`).
  - Auras can't be bought at all during the tutorial, and `GeodeService/Purchasing` only works on BuyGeode.
  - The first Basic rock in step Chop is forced Perfect on every hit, with no Master roll.
  - No Rush rock while the tutorial runs.
- Weather is ignored for tutorial players:
  - `WeatherService:RollStormRock(player)` and `RollHatchModifier(player)` return nil.
  - Catch rolls skip them.
  - `StartStorm` skips them.
  - Start and end notices skip them.

## Client: `TutorialController`
- `init` pins two notifications through `NotificationController:Pin(id, "Tutorial", text, order)`: the title with progress ("Break the boards! 2/4", "$87/$150") and the detail.
  - Pins never time out, bypass the Notifications setting, and sit at the top of the `Notifications` container.
  - Detail text adapts to the device: "Press E", "Tap Train" or "Press X" for training; "Hold E to chop a Stone" then "Press E when the line is in the glowing zone!" (gamepad R2, touch "Tap", a screen tap since 2026-11-15).
  - While the tutorial runs it hides `MenuButtons`, `WeatherPill`, `DiamondRockPill`, `HotStreakBar` and `TrainingHint` by taking them out of PlayerGui (`Parent = nil`) and puts them back at Done. The `TeleportBar` stays visible since 2026-10-19.
- `Teleports` (2026-10-19, user: "use teleport buttons as much as possible"): each step has a teleport (Train/Crack/Collect → Base, Chop → Rocks, BuyGeode → Geode). When it would save at least `TeleportSavingStuds` (40) of walking, or for Rocks whenever the player is behind the `TeleportPoints.Rocks` marker (lobby side of the gateway; the nearest Stone can be closer to the base through the zone wall), the spotlight goes on that bar button, the detail reads "Click Rocks to teleport there!" ("Tap" on touch), and the ground arrows hide. Shop teleports spotlight `ShopsButton` ("Click Shops at the top!") until the fan is open, then the `GeodeOption` slot (`AuraOption` for the aura hint).
- `Layout` keeps the pinned text under the bar while the tutorial runs: it offsets `Notifications.Container` to `NotificationGapPixels` below the bar, or below the lowest Shops fan slot while the fan is open, so the fan never covers "Click Aura to teleport there!". It leaves the text in place while Shop, GeodeStand or SellShop is open, and restores it at Done. The bar keeps DisplayOrder 0 so shop panels and the hatch reveal draw over it (a 2026-10-19 try at 11 put the bar over the panels).
- `Targets` finds each step's target:
  - Own plot = `BasePlots` child whose `OwnerUserId` matches.
  - The stand front comes from the `TrainingBoard` tag.
  - Nearest `Rocks.Rock_Basic`, the `ShopPad` tagged parts by `Screen`, `GeodeSpot`, and `Pedestal<slot>.EarningsPad`.
- Arrows run in a straight line from the character to a standing spot in front of the target. The `PathfindingService` version (`Path.luau`) was removed 2026-10-19 at the user's request.
- `Guide` (`Workspace.TutorialGuide`), chest-height arrow ray since 2026-11-09 (user: "Remove the arrows that appear above an object... opt for arrow rays at chest height ALL the time. The arrows above things often broke or covered important text."):
  - One `GuideRay` Beam (FaceCamera, Wrap, scrolling) from a `RayAnchor` attachment at the goal (`Attachment0`) to `TutorialRayStart` on the HumanoidRootPart (`Attachment1`, `RayChestOffset` up). The far end sits at the goal's ground height plus the player's root height, so it stays at chest height on terraces. Fades out at the player end (`RayFadeShare`). Hidden when within `RayMinStuds` of the stop point or when `isNear` the target; shown during teleport hints too.
  - Texture `assets/Textures/UI/GuideRay/GuideRay.png`, a white chevron with a black outline pointing **up** in the image, rbxassetid://77998487306867 (`TutorialConfig.RayTexture`). Beam gotcha: the image's vertical axis runs along the beam and the image's top faces `Attachment0`, so an up-pointing chevron points at `Attachment0` (checked on screen in Edit). A right-pointing chevron came out sideways. Edit mode doesn't scroll beams, so the `RayScrollSpeed` sign (flow toward the target) is not checked yet.
  - Idle urgency widens the ray (`IdleRayScale`) and speeds the highlight pulse.
  - Removed: the overhead `TutorialMarker` bobbing arrow billboard and the `UI_RockLabel` target label ("Stand", "Pad", "Pen", "Aura", "Forest"), with `Target.Label`, `MarkerHeight`, the hint `TargetLabel` settings and the old ground chevron settings.
  - One pulsing Highlight stays on the target.
  - Everything is hidden during a chop or training round, while the step's shop panel is open, and during `HatchReveal` and `Letterbox`.
- `Spotlight` wraps SpotlightUI (Rectangle, pulse 8, `DisplayOrder` 8 so the dim stays under the Notifications text). Targets:
  - `Shop…Tier2.BuyButton` and `GeodeStand…BuyOne`.
  - During the first Stone's chop rounds (`Tutorial.ForcesPerfect`), the Good-to-Perfect range of the meter. The meter is one UIGradient (solid colour blocks with sharp edges since 2026-10-29, was a blended ramp), so `Spotlight` keeps an invisible `TutorialGoodZone` Frame inside `ChopBar.Bar` (a vertical slice since the bar went horizontal, 2026-11-03) sized to the Good band from `ChopZones.Bands(center, ratio)`, refit every frame as the zone moves. Asked for by the user 2026-10-17 instead of the whole bar.
- `ChopHint` (2026-10-19, user asked for the minigame to be "clear as day"): `StarterGui.TutorialChopBarHint` (above the bar with the arrow pointing down since 2026-11-03; was `TutorialChopHint`; DisplayOrder 9, above the spotlight dim) holds `Pointer` (ScreenScale) → `ArrowBody` (84 px, `Pulse` UIScale; one object can't stack two UIScales) with the guide arrow image turned to point down and its shadow, plus `Label`/`LabelShadow` directly in `Pointer`. Only the arrow grows, because scaling the text box re-wrapped the text (user, 2026-10-19). During every tutorial chop and crack round it sits `ChopHintGapPixels` left of `ChopMeter.Bar`, its tip on the middle of the Good band, and switches between "Press E when the line is here" (`Chrome`, white arrow, gentle bob) and "Now! Press E!" (`Green`, green arrow, scale 1.25) while the cursor is inside the band. Hidden once released, when the rock can't be broken, and outside the tutorial. Positions checked by value; the look was seen in a screenshot of a preview copy, not in a real round.
- Since 2026-10-29 the keyboard release prompt reads "Click" (left click chops), so the hint says "Click here" / "Now! Click!" and the pinned line "Click in glow!". Touch players get wider, slower zones and the Good band follows them. The first geode always hatches a Huge Shroomy, and a free Master Chop comes 2-4 min after Done. See [[Kid Friendly Pass]]
- Cutscenes hold the tutorial: while `HatchController:IsPlaying()` (your own hatch only, through the reveal screen closing), `HatchReveal` or `Letterbox` is up, the guide, spotlight and pinned text are cleared. The next step (and its sound) appears only after. The server also keeps Crack until `GeodeService:IsRevealing` ends.
- No Master chop (rocks or geode crack, admin-forced included) and no Hot Streak (`RecordChop` isn't called, multiplier 1) while the tutorial runs.
- Hidden screens are reparented, never forced `Enabled = false` (2026-10-19). Forcing `Enabled` lost the screen's own state: when TrainingHint closed while already forced off, no change event fired, so it came back on at Done with "Press Space to stop training" stuck (seen twice: 2026-10-17 and 2026-10-19). Out of PlayerGui, screens keep writing their own `Enabled`. Tested in Play: train, stop, Skip → TrainingHint back with `Enabled = false`.
- Spotlight hide then show within the fade (teleport button → buy button after a teleport onto a shop pad): SpotlightUI's `Hide()` disables its gui after a delayed fade, which turned off the next spotlight. `Spotlight.Update` re-enables the gui every frame while it has a target.
- `Locks` puts a red Neon box and a "Aura first!"-style billboard over every pad that's closed for the step. `ShopPad` won't open a closed pad, and `RockController` hides chop prompts when chopping is locked.
- No Skip in the tutorial since 2026-10-27 (user, Hud's Guide: players skip by accident and get lost). The `TutorialSkip` packet and `TutorialSkipped` event are gone. `StarterGui.TutorialHud` (Skip with "Sure?" confirm) now shows only for the cannon hint.

## SpotlightUI
Vendored unmodified at `vendor/SpotlightUI` from `Vvshenok/SpotlightUI` commit `614cc28` (MIT, no releases published), mapped to `ReplicatedStorage.SpotlightUI` in `default.project.json`. It ships its own Janitor and GoodSignal and prints a banner on require.

## Tested in Play (2026-10-16, by value, not seen on screen)
- Full path on a reset profile, with these timings: 4 reps / ~4 s, 3 Stones ($88 + $53 + $9), arms bought through the spotlight, 3 reps at +2, 2 Stones, geode bought, cracked (Sprout), pad collected, Done after 3 s.
- The funnel fired 10 events, once each.
- Spotlight cut-outs were centred on both buy buttons within 1 px.
- Reset restarts the tutorial, and Done persists across Play.
- During a Sandstorm the tutorial player had 0 storm rocks, no pill and no notice; the weather shows after Skip.
- Skip with confirm works.
- Decal arrows (2026-10-17): the user played them and confirmed they point the right way.
- 2026-10-17 fixes: the user tested the chop-bar spotlight (works, asked for the Good-to-Perfect range instead). The Good-zone spotlight, master/streak off, hatch hold and hidden-screen fix pass the checks but are not playtested.
- **Not checked:** how the chevrons, marker, locks and spotlight look; touch and gamepad text; the move-back rule; phone layout of the Skip button.

## Gotchas
- `user_mouse_input` with an `instance_path` on `TutorialHud.Container.SkipButton.Button` clicked the middle of the screen. Click by coordinates, with x/y on the down and up steps.
- Two separate tool calls take longer than the 3 s Skip confirm. Send both taps in one batch.

## Staggered hints
Systems unlocked long after the tutorial get their own short guide when they unlock, not extra tutorial steps (user agreed 2026-10-20 for the cannon). First one: the Desert Cannon (`CannonHintSystemPlan.md`, approved and built 2026-10-20, passes check.ps1, waiting on the user's playtest), starting after rebirth 1 at 500 Strength (user).
- Stages in shared `CannonHint.luau`: Locked 0, Save 1, Buy 2, Fire 3, Done 4, stored in `PlayerData.Hints.Cannon` (furthest in `Hints.CannonFurthest`). Settings in `TutorialConfig.CannonHint`.
- `CannonHintService` re-decides every 0.25 s (later milestones win, Buy falls back to Save when cash drops), logs custom event `CannonHint` (value = stage) once per stage, sends "Desert Cannon unlocked!" on unlock. `CannonService.Landed(player, key)` from any cannon landing sets Done (with "Welcome to the Desert!" only if the hint was showing). Packet `CannonHintSkip` → Done + `CannonHintSkipped`.
- Client: a second session in `TutorialController` (`HintSession`, child `CannonHint.luau` builds the text, target and spotlight). Quiet while Strength < 500 unless in Fire, during hatches and `CannonController:IsFlying()`. Teleport hints go through `Teleports.ForDestination("Cannon", …)` (the shop is beside the lobby cannon). `TutorialHud` Skip shows during Buy/Fire.
- Migrate: profiles that own a cannon start Done. `ResetData` and presets set `Hints = {}`, so a preset with 500+ Strength shows the hint. (Rebirth runs no longer exist since 2026-11-09; time later hints by Strength or stand tier.) It reuses this controller's guide, spotlight, teleport and pinned-text parts and never locks anything.

Related: [[Shop Pads]], [[Weather]], [[Pedestals]], [[Geode Shop]], [[Rebirth Removed]], [[UI Feel]]

## Aura hint
Built 2026-10-27, the staggered half of the old aura steps (user approved the preview: core tutorial, then the aura hint, cannon hint unchanged). The user playtested the new tutorial and hint on 2026-10-27.
- Stages in shared `AuraHint.luau`: Locked 0, Save 1, Buy 2, Train 3, Done 4, in `PlayerData.Hints.Aura` (furthest in `Hints.AuraFurthest`, reps in `Hints.AuraReps`). Settings in `TutorialConfig.AuraHint` (tier 2 = Silver Aura, 3 reps).
- `AuraHintService` re-decides every 0.25 s once the tutorial is Done: Save until cash covers the aura, Buy, then Train after the buy, Done after 3 training reps (`TrainingService.Trained`). Owning the aura before the hint ever started, goes straight to Done silently. Sends "Silver Aura unlocked!" on unlock, logs custom event `AuraHint` (value = stage) once per stage. No Skip.
- Client: shares the cannon hint's `HintSession`. `hintKinds` lists aura then cannon; the first active one shows. Child `AuraHint.luau` builds the text: "Save up for it: $x/$150", arrows and the Aura teleport to the red pad then a spotlight on `Shop.Tier2.BuyButton`, then "Train with your new aura! n/3" with the Base teleport and "Your aura gives x1.25 strength per rep!" while training. Views now carry their own `Teleport` id.
- Admin: Reset Tutorial has an "Aura Hint" choice.

## Good-zone spotlight
`Spotlight.TargetFor` spotlights the chop meter's Good band (a `Frame` made inside `ChopBar.Bar`) during the first forced-Perfect Stone and, since 2026-10-27 (user, after playtesting), during the Crack step's minigame too, so the first geode open shows where to release. The crack isn't forced Perfect.

## Boulder hint
Built 2026-10-27 (user: "a staggered tutorial step for the first rock upgrade after you've trained to reach it"; picked the version with a training goal). Not playtested yet.
- Stages in shared `RockHint.luau`: Locked 0, Train 1, Chop 2, Done 3, in `PlayerData.Hints.Rock` (furthest in `Hints.RockFurthest`). Settings in `TutorialConfig.RockHint` (`RockKey = "Second"`, the Boulder).
- `RockHintService` re-decides every 0.25 s: Train starts once the aura hint is Done ("Train to unlock the Boulder! x/20", arrows and the Base teleport to your stand); at the Boulder's `StrengthRequired` it goes to Chop with a "Boulder unlocked!" notice ("Chop a Boulder! 4x cash", the multiple is Boulder ÷ Stone `BasePayout`, arrows to the nearest `Rock_Second`, Rocks teleport). Done on the first Boulder break (`Index.Rocks.Second`), or any rebirth. Already broken or rebirthed before it started = silent Done. Logs custom event `RockHint` per stage.
- Client: first in `hintKinds` (Boulder, then aura, then cannon), so its Chop stage shows over a waiting aura hint. Child `RockHint.luau`; `Targets.NearestRock(key)` replaced the Stone-only finder.
- Admin: Reset Tutorial has a "Boulder Hint" choice.

## Polish pass (2026-10-27)
Built from `TutorialPolishPlan.md` (user approved all six). Passes check.ps1, not playtested.
- **4 words max** (user rule, stricter than the guide's 5) for every title and detail line in the tutorial and all hints. Key names count, counters don't. The plan has the full before/after table.
- **Head start:** `TutorialConfig.StartStrength = 1` is the `PlayerData.Template` Strength, so the boards read 1/4 on join. The Chop title hides its cash counter until cash is above $0. Entering the aura hint's Train stage sets `Hints.AuraReps = 1` (buying counts as the first rep).
- **Praise removed (2026-10-27, user, after the playtest).** No step or hint praise; only the step sound plays.
- **Idle forgiveness:** `checkIdle` in `TutorialController`. After `IdleSeconds` (20) with no input (`UserInputService.InputBegan`), no movement (`Humanoid.MoveDirection`) and no step change, the guide goes urgent: `Guide.SetUrgent` doubles the marker and triples the highlight pulse, `SFX_Notification` pings every 20 s, the detail reads "Click here!"/"Tap here!" with a spotlighted button or "Over here!" with a world target, and teleports ignore the 40-stud rule (`Teleports.For(..., isForced)`). Runs in the core tutorial (not Final, not mid-chop or training) and in hint stages listed in `IdleStages` (aura Buy, cannon Buy, rebirth Ready).
- **Completion:** when the client sees the tutorial go to Done it calls `CelebrationEffectController:PlayBurst()` (`VFX_LevelUp` + `SFX_Level_Up`, keys in `CelebrationConfig`; was `RebirthEffectController` until 2026-11-09) and opens `StarterGui.TutorialComplete` ("Tutorial complete!" Chrome, "Free 2x Strength!" Green, cloned from the WelcomeBack card labels; built in Studio 2026-10-27, needs a place save) for `CompleteSeconds` (2.5). The banner's reward text comes from the `TasteBoostKey` boost. The old "Free 2x Strength for 5 min!" notification is gone; the 5 min boost itself is unchanged.
- **Starter Egg (2026-11-05):** the Robux starter offer is gone. `TutorialService.Finished` now gives the [[Starter Egg]]: a big Mystery Egg falls on the base and opens into the Capybara after 15 min of time in game.

## Rebirth hint (removed 2026-11-09)
Removed with rebirth ([[Rebirth Removed]]): `RebirthHintService`, shared and client `RebirthHint.luau`, `TutorialConfig.RebirthHint` and the admin choice are gone; old `Hints.Rebirth` keys stay in saves unread. What it was:
- Shared `RebirthHint.luau`: Locked 0, Ready 1, Done 2 in `Hints.Rebirth` (furthest `Hints.RebirthFurthest`), settings `TutorialConfig.RebirthHint`. Ready once the Boulder hint is Done and Strength reaches `RebirthStats.Get(1).StrengthRequired` (100). Done on the first rebirth (silent if already rebirthed). `RebirthHintService` logs `RebirthHint` per stage.
- Client `RebirthHint.luau`: "Rebirth for x1.25 cash!" / "Click Rebirth!", spotlight on `MenuButtons.Container.RebirthButton`, then `Rebirth…Buttons.RebirthButton` once the panel is open. Kept positive (user): no reset warning, the panel explains.
- Hint order in `hintKinds`: Boulder, rebirth, aura, cannon. Chain: tutorial → aura → Boulder → rebirth → cannon. Admin Reset Tutorial has a "Rebirth Hint" choice.

## One line of text (2026-10-27)
User rule after the playtest: **at most one line of tutorial/hint text on screen at a time.**
- Title and detail share one pinned notification (`TitleId`; `DetailId` is always unpinned). For `TitleSeconds` (2) after a step or hint stage starts, or after the line was hidden, it shows the title (the goal); after that the detail (the action), or the title when there's no detail. "Follow the arrows" and "Keep going!" are gone: the title shows instead.
- Hidden: during a tutorial chop/crack round (the meter arrow is the line, shown only after the pin's `FadeOutSeconds` fade so they never overlap); while GeodeStand, Shop or SellShop is open (the spotlight shows the button), or the hint's own panel; while the `TutorialComplete` banner is open; and while a normal notification is showing (`NotificationController.Notified`, ~3.25 s).
- `NotificationController.Notify` drops normal notifications while the tutorial runs and while the completion banner is open. This removed "Stone unlocked!", "Bought a Forest Geode!" and "Crack it at your base!" (and admin notices) during the tutorial, and "Silver Aura unlocked!" during the banner.
- The banner shows "Tutorial complete!" then "Free 2x Strength!" one after the other (`CompleteSeconds` 3.5, swap halfway); Reward sits where Title is.
- `RockHintService` no longer sends "Boulder unlocked!" (StatsService already does).
- Claude's playtest 2026-10-27, logged every 0.1 s: one line throughout the tutorial except a 0.4 s overlap at chop start (fixed afterwards, not re-run) and the aura notice during the banner (fixed afterwards, not re-run). Idle "Click here!" fired after 20 s. The user took over testing after that.
- Other text seen on screen during the tutorial (not changed; the user's call): the "#1 on 4 boards" crown title over your head (solo test only), pedestal "Locked"/"$1,000" labels, rock name + strength labels, prompt text ("E / Training Board / Train"), "Geode first!" lock labels, the "Stand"/"Pit" target labels, the leaderboard boards, the paused 2x Strength boost pill, the full Geode Stand panel and the hatch reveal.

## Playtest fixes (2026-10-27, from the user's playtest)
Pass check.ps1; the user is testing.
- **Geode step waits for the rock:** if the Chop step's cash goal is reached mid-rock, the client keeps showing the Chop step (line, meter arrow, sound) until the chop minigame ends (`ChopEnded` when the rock breaks). The server only gates starting a chop, so finishing the rock is allowed.
- **One collect line:** the Collect title is "Step on green pad!" and it has no detail line (the user said the two lines said the same thing).
- **Floor arrows to pads:** arrows used to stop `ChevronStopDistance` (9) studs short of every target, so the short pit-to-pad walk showed almost none. Pad targets (earnings pads, shop pads) now carry `StopStuds = PadStopStuds` (1) and `Guide.DrawPath` takes it.
- **Shops close on the next step:** the aura hint's `CloseStages` closes the Shop when it reaches Train (buying the aura), so the Base spotlight isn't under the open shop. The core tutorial closes GeodeStand when BuyGeode is done.
- **Camera turns to walk targets** (user: little kids don't rotate the camera): `TutorialController/CameraTurn` eases the Custom camera's yaw around `camera.Focus` over `CameraTurnSeconds` (0.5), bound at `RenderPriority.Camera + 1`. It fires once each time a walk target appears (new target, or a jump of more than `CameraTurnJumpStuds` (20) such as a teleport), only while the player has to walk (target not near, no teleport hint, not chopping or training). It runs in the core tutorial and every hint. Not checked in Play.
- **No turn when a teleport would help** (user, 2026-10-27): the turn is skipped while `Teleports.IsWorthUsing(destination, target)` is true, i.e. the step's teleport would save at least `CameraTurnTeleportShare` (0.5) of `TeleportSavingStuds` (20 studs), or the player is outside the zone for Rocks. This also covers the moments the teleport hint flickers off. After landing, the turn to the walk target still happens.


- 2026-11-05 ([[Playtest Feedback Nov 5]]): `BaseSpawn` in the `Model_BasePlot` template sits 5 studs in front of the training board facing it (moved from 12.5 studs to the side), and the intro ends with the camera zoomed out to `ArriveZoomStuds` (18) by briefly raising `CameraMinZoomDistance`. During the Train step `TrainStepHiddenScreens` (TeleportBar, Toolbar) are reparented out like `HiddenScreens`, unless the Base teleport is worth using.

- 2026-11-06 (user: "first pet should be player placed and part of tutorial"): nothing auto-places any more. After the first hatch the new Pet is put in your hand (`PetService:Equip`, after the reveal), the Open step stays until a Pet is placed (`TutorialService.decide`), the title becomes "Place your Pet!", the guide points at the pen (label "Pen") and the text is "Press E to place!" (or "Click your Pet!" if it was put away). Final follows once it is in the pen. Step numbers unchanged, so saves and the funnel are unaffected; the funnel's Final step now also means "placed".

## Free Gift step and Desert pan (2026-12-01)
User: "I also think I'll add it as the last tutorial step." The user picked "before the banner" and the Desert gate pan for the [[Launch Checklist]] item "Show the long-term goal early". Passes check.ps1, not playtested.
- **Step 6 (`Final`) is now "Claim your free gift!"** (draft wording). The 3 s "You're ready! Go chop!" hold, `FinalHoldSeconds` and `FinalSoundKey` are gone. The arrow and highlight go to the `ShopPad` with `Screen = FreeGift` (`Targets.For`), and `Tutorial.IsPadOpen` opens that one pad during the step. Other pads read "Gift first!". There's no teleport hint: you walk.
- **Server:** `TutorialService.decide` moves Final to Done when the character's root is on the gift pad (pad bounds + `FreeGiftPadPaddingStuds` 2, up to `FreeGiftPadHeightStuds` 8), or when `Offers.FreeGift` is already set. It never needs a group join or a claim. Step numbers and saves are unchanged.
- **Client ending (`finishTutorial`):** after `EndingGraceSeconds` (0.5), it waits while the FreeGift panel is open or a cutscene is busy. Then `GoalPan.Play` runs: Letterbox, Scriptable camera eases (`InSeconds` 1.2) to a view over `Zones.ZoneDesert.ZoneTemplate.ZoneEntrance` looking into the Desert, and pins "New zones to unlock!" (draft) for `HoldSeconds` 2.5. It eases back (`OutSeconds` 0.8). Then the burst, confetti and `TutorialComplete` banner play. Hints wait until this sequence ends. Settings are in `TutorialConfig.GoalPan`.
- **Replay:** admin Reset Tutorial (Main or All) also clears the Free Gift claim. A profile that still has placed Pets jumps straight to the gift step (the existing hasPet rule), so use Reset My Data for the whole tutorial.

## Onboarding funnel v2 (2026-12-01)
Audit finding: in Animal mode almost every player has 2 animal kinds seconds after Done. The old `milestone()` checked SecondPet before the aura, so it filled in AuraBought and AuraTrained for everyone. Step 4 (TakeAnimalHome) can't fire on its own in Animal mode either; it's filled in with step 5. The user approved a new ladder (draft order): 1-5 unchanged, 6 `FreeGift` (Pet placed, gift step starts), 7 Done (reached the gift), 8 SecondAnimal, 9 AuraBought, 10 AuraTrained, 11 FirstBoulder (`Index.Rocks.Second`), 12 SecondStand, 13 DesertReached (`CannonHint` Done: first landing, or the Skip), 14 FirstBaseUpgrade (`BaseLevel` >= 2), 15 Played30Min, 16 Played60Min. `milestone()` checks highest first, so out-of-order steps still fill in.
- `Tutorial.FunnelVersion` (`TutorialConfig.FunnelVersion` 2) is in the tutorial state. On load, `upgradeFunnel` moves older saves whose `Furthest` is past Done (old ladder meanings) to `LastMilestone`, so they don't log mixed steps.

## Tutorial v3 (2026-12-02)
Rebuilt from scratch: see [[Tutorial Redesign]] for the steps, gates, save migration and funnel v3. The aura and Boulder hints (sections above) are retired and folded into steps 5-9. The cannon hint, Free Gift step and Desert pan stay. The "Onboarding funnel v2" section above is superseded by funnel v3.

- **Chevron path texture (2026-12-02, user):** the guide ray now uses the user's `assets/Textures/UI/GuideRay/GuideRayChevrons.png` (two white up-pointing chevrons with white edge lines, transparent background, tiles top to bottom), rbxassetid://78960793665244. "Seamless": `TextureLength` always equals the beam width (6 since the user tripled it on 2026-12-02, 9.6 when the idle scale kicks in), so one square tile covers exactly one width and the chevrons and edge lines join without gaps. "Not transparent at all": the end fade is gone (`Transparency` 0 along the whole beam); `RaySpacing` and `RayFadeShare` were removed from `TutorialConfig`. Checked on a test beam in Edit: continuous edges, even chevrons. Not playtested.
