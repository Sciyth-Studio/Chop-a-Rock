---
description: Rock Break (2026-11-14) - training minigame that replaced Board Slice; rocks pop up on screen while you train, tap/click/controller-press them for bonus strength (x2/x3/x5; x1 removed 2026-12-01); EV set to perfect Board Slice (x1.69 training); server-authoritative; built, not playtested.
type: system
---
# Rock Break (2026-11-14)

Replaces [[Training Minigame Board Slice]] (user 2026-11-12 decided to replace it; 2026-11-14 spec: "rocks just appear on your screen and you tap them to break them for more strength", each with a varied multiplier, average payout equal to perfect Board Slice). No Play button and no panel: while training, rocks appear straight on the screen. Idle reps keep coming at 1/s whether you tap or not.

## The maths
- Board Slice perfect play, from `TrainingMinigameConfig` and `Minigame.luau`: a wave every 1.3 s of 1-3 pieces (uniform), 12% bomb per piece, the last piece never a bomb if the wave has no board yet. Boards per wave: 1, 1.7744, 2.6417 for 1/2/3 pieces, mean 1.8054. 1.8054 / 1.3 = 1.389 boards/s × 0.5 rep = **0.694 bonus reps/s, so x1.694 training** (matches the Balance Model's x1.69).
- Rock Break: each rock pays `Multiplier × BonusRepsPerMultiplier` (0.34) reps of strength (stand per-rep × aura × passes, same carry as idle reps). Weights x2 70 / x3 20 / x5 10 → mean multiplier 2.5 → 0.85 reps per rock. One rock every `SpawnIntervalSeconds` 1.224 s (± 0.3 s uniform jitter, mean unchanged) → 0.85 / 1.224 = 0.6944 reps/s = **x1.694**, same as perfect Board Slice.
- 2026-12-01: x1 rock removed (user: "Having a 1x rock appear during training doesn't really make sense"). User picked "same pace" over "fewer rocks": the interval stayed 1.224 s and `BonusRepsPerMultiplier` went 0.5 → 0.34 to hold the EV. Before: x1 55 / x2 30 / x3 10 / x5 5 at 0.5 reps. Odds are drafts.
- `MaxAliveRocks` 4 never binds (at most ~2 rocks live at once), so it doesn't lower the EV. If you change lifetimes or the interval, recheck that.

## Look (picked by the user 2026-11-14, Claude's recommendation)
Rock card icons from `ItemIconConfig.Rock`. Bigger number = smaller and quicker:
- (x1 Basic rock, 0.22, 2.2 s: removed 2026-12-01)
- x2 Second rock, 0.18, 1.8 s
- x3 Third rock, 0.15, 1.5 s
- x5 Basic rock tinted gold, 0.12, 1.2 s, spinning gold sparkle behind it, label in `Gold` style (others `Chrome`)
- Smash: squash to 0.8, then pop to 1.35 and fade, 6 rock-coloured shards fly out, `SFX_Rock_Break`, and a "+N" (TrainingMinigame's Gain template, Strength style) floats up when the server's gain arrives. Missed rocks shrink away, no penalty. Appear sound `SFX_Slice_ThrowBoard` (placeholder).

## Server authority
`TrainingService/RockBreak.luau`: the session starts in `startTraining` and ends in `stopTraining`. The server picks each rock's kind and spot (x 0.15-0.85, y 0.25-0.72 of the screen, tries to keep 0.2 apart) and sends `TrainingRockSpawn(id, kind, x, y)`. The client only sends `TrainingRockTap(id)` (packet rate limit 10/s). A tap pays once per id, only between `MinTapSeconds` 0.1 and lifetime + `LatencySlackSeconds` 0.5, at most one every `MinTapGapSeconds` 0.05, only while training. `TrainingRockGain(id, gain)` sends the real gain back. A cheater can at most tap every rock = perfect play.

## Input
Rocks are `ImageButton`s, so `Activated` covers touch, mouse and gamepad A. On gamepad (`Input.PreferredInput`) the oldest live rock is auto-selected (`GuiService.SelectedObject`, white ring `SelectionImageObject`); the thumbstick moves between rocks; when it breaks or vanishes the next oldest is selected. `TrainingController`'s Stop action (Space / ButtonA) passes ButtonA through while anything is selected, so A smashes instead of stopping. Since a rock is almost always selected, ButtonB was added to the Stop action (2026-11-14) so controller players can still stop training. Check in play that B isn't eaten by Roblox's own GUI deselect first.

## Where it lives
- `src/shared/Config/RockBreakConfig.luau`, `src/server/Services/TrainingService/RockBreak.luau` (wired in `TrainingService/init.luau`), `src/client/Controllers/UIController/Screens/RockBreak.luau`, packets in `Packets.luau`.
- Opened/closed by `TrainingController` with the training hint. Hidden in the tutorial (`TutorialConfig.HiddenScreens`) and blocks WelcomeBack like the old minigame.
- Studio (built 2026-11-14 through the MCP; not in git, **save the place**): `StarterGui.RockBreak` (IgnoreGuiInset, DisplayOrder 3, disabled), `Field` (full screen, not Active), `Templates`: `Rock` (ImageButton + UIScale, `SelectionRing`, `Sparkle`, `Multiplier` label with gradient + stroke), `Shard`, `Gain` (copied from TrainingMinigame). Sizes are set in code from the screen short side, so no `ScreenScale`.

## Board Slice disabled, not deleted
`TrainingMinigameConfig.Enabled = false`: `TrainingController` no longer opens the TrainingMinigame screen and the server refuses `TrainingMinigameOpen`. All Board Slice code, the StarterGui and sounds are kept until the user confirms deleting them.

## Not checked
Not playtested (user low on usage): how it looks on screen, rock icon sizes on phone, gamepad selection and the A/stop conflict, the real bonus rate, the sounds.

Related: [[Training Minigame Board Slice]], [[Balance Model]], [[Item Icons]], [[Movement Lock]]
