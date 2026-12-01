---
description: 2026-11-17 screen-space paper confetti + celebration SFX on positive moments, local player only; ConfettiController:Burst / Celebrate, ConfettiConfig (Small / Big), the StarterGui.Confetti layer, the trigger table, and what was checked.
type: system
---
# Confetti

Built 2026-11-17. The user asked for "a confetti effect on the screen for positive actions + sfx" and left the details to Claude. Much of the audience is young kids on phones, so it is kept for special moments, never a chop or a routine notification.

## Code
- `src/client/Controllers/ConfettiController/` (registered after `CelebrationEffectController`):
  - `init.luau`: `ConfettiController:Burst(kind, { Silent = true }?)` with kind `Small` or `Big`; `:Celebrate(trigger, options?)` maps a trigger name through `ConfettiConfig.Triggers`; `:CelebrateHatch(rarity, size, petKey)` decides whether a hatch is worth it. Frames are pooled, one RenderStepped connection runs only while pieces are alive.
  - `Pieces.luau`: per-piece motion. Units are screen heights per second, so it looks the same on any screen. Launch, gravity, side drag, a capped fall speed, sway once falling, a fake 3D flip (width follows |cos|, darker back side), spin and a fade over the last quarter of life.
  - `Triggers.luau`: data-driven triggers through `DataController:Observe`, baseline taken on load, fires on a new key or a higher number (so a load, migration or the 100-receipt prune never fires it).
- `src/shared/Config/ConfettiConfig.luau`: per-kind piece count, life, speed, cannons (anchor, angle, spread) and sound volume; trigger table; hatch rule; palette (seven max-saturation colours: red, orange, yellow, green, sky, purple, pink); piece size 22-38 x 12-20 px at 1080p; `MinScreenScale` 0.6 so phones (ScreenScale ~0.36) still get readable pieces; Low Graphics keeps 45% of the pieces; at most 160 live; a 1.2 s cooldown drops an equal-or-smaller burst that comes right after another (a Big still plays over a Small).
- The user asked for confetti that covers the whole screen (2026-11-17). A cannon can take an optional `Span` (random start box, in screen width / height), `Speed` (overrides the kind's speed) and `DelaySeconds` (launch stagger), which makes a full-width "rain" from just above the top edge.
- Small: 48 pieces, all rain across the full width with a 0.7 s stagger. Every fifth of the screen has pieces by ~0.9 s; they're gone by ~2 s. Big: 120 pieces, split evenly between both bottom-corner cannons (up and inward) and the full-width rain (1.1 s stagger). Every row and column of the screen is filled at ~1.2 s, and the last pieces leave by ~2.2 s. The edge columns are thinner than the middle.

## Studio
`StarterGui.Confetti` (save the place): DisplayOrder 8 (above HUD and modal panels at 0-6, under HatchReveal 9, Notifications 10 and TutorialComplete 20), `IgnoreGuiInset`, `ScreenInsets` None, `ClipToDeviceSafeArea` off, so it covers the whole phone screen. `Layer` (full-screen, transparent, `Active`/`Interactable` off, clips) holds the hidden `PieceTemplate` (white Frame with a 35° white-to-grey `UIGradient` so the code's colour reads as folded paper). Pieces never take input. Missing UI warns once and the sound still plays.

## Sound
Key `SFX_UI_Confetti` in `Assets.Sounds.UI` / `AssetRegistry`, played through `LocalSound.PlayInstance` (SFX group, settings volume) with Volume x`SoundVolumeScale` (Small 0.7, Big 1). **Current sound (2026-11-17): the user swapped in a Toolbox sound themselves, rbxassetid://135913294904080 (2.0 s, Volume 0.5, loads). Nobody has measured it with earshot.** The earlier upload below is no longer used: asset 118636311807858 ("Confetti Pop Sparkle", Audio, group 10962733, uploaded 2026-11-17, "Reviewing" at upload so it doesn't load yet), Sound Volume 0.5 (file -13.9 LUFS, so about -20 in game, a little over the [[SFX Audit]] median of -24 for a reward beat).

Made by layering two CC0 1.0 Freesound recordings (licences read on each page 2026-11-17), with the user's OK to download 29 candidate previews (3.7 MB):
- Pop: 575527 dr19 "Cork pop", trim 0.836-1.06 s (earshot find: cork pop z +4.56, clean head -49 dB / tail -33 dB), +3 dB, 34 ms fade-out.
- Sparkle: 878614 Qvantor "Gem Sparkle", 0-1.7 s with a 0.5 s fade-out, +8 dB, starting 90 ms after the pop.
- Mono 48 kHz WAV, loudnorm to -16 LUFS / -1.5 dBTP; result 1.79 s, peak -1.5 dBFS, attack 7 ms.
- earshot on the mix: success chime z +3.88, magic sparkle chime +3.07, "satisfying" +3.22; "a harsh piercing shrill sound" no match (z +1.96); realness uncertain (p_real 0.57 on an earlier take; chimes read as synth-ish). The pop on its own isn't confirmed inside the mix (0-0.12 s reads cork pop z +1.6: windows that short are weak evidence).
- Rejected: 458398 Breviceps "Balloon Pop / Christmas cracker / Confetti Cannon" (reads punchy impact / explosion, peaks +3 dBFS), 717771 1bob "victory chime" (noise floor -20 dBFS), 878622 Qvantor "Secret Found" (3.5 s, dull), 416453 "Confetti Rustle" (reads dry leaves, no pop).
- Nobody has listened yet.

## Triggers
| Moment | Kind | Hook |
| --- | --- | --- |
| Hatch of Epic or better, any Huge/Colossal, any Boss Pet (own hatch) | Big | `HatchController` at the reveal pop |
| Cannon unlocked (a new zone's strength reached; every zone from the Desert has one) | Big | `Triggers`: new key in `Cannons` |
| Training stand upgrade | Small | `Triggers`: `TrainingTier` up (no edit to `TrainingController`) |
| Base upgrade | Small | `Triggers`: `BaseLevel` up |
| World boss win (you earned a chest) | Big | `BossChestController` on `BossChestPending` |
| Boss Chest opened (reward lands) | Big | `BossChestController.landReward` |
| Guardian (zone enemy) fight won | Big | `EnemyController` on `Won` |
| Index claim, zone reward or Claim All | Small | `Triggers`: new key under `Index.Claimed` |
| Tutorial complete | Big, silent | `TutorialController.celebrate` beside the existing `CelebrationEffectController` burst, which keeps its `SFX_Level_Up` |
| Robux purchase granted (product receipt or pass) | Small | `Triggers`: new key in `Receipts` or `Passes` |

"A new zone reached for the first time" uses the cannon unlock, since the game has no saved "visited" list; walking into a zone again never fires it. The Forest has no cannon, so it never fires for the starting zone.

## Checked (2026-11-17)
- check.ps1 passes. Rojo synced.
- Real path in Play: admin `SetBaseLevel 4` fired a Small burst through the data watcher (34 pieces, visible 0.5 s to 1.8 s after the command).
- Big burst sampled on desktop (1868x841): 80 pieces, peak above the top edge at 0.9 s, x from 250 to 1640, all gone by 2.7 s. Screenshots on desktop and the iPhone 13 simulator (landscape, 844x390) of a frame held still 0.8 s in (the test script's loop ends with the call, which freezes the copy's pieces).
- Not checked: hatch, boss, Guardian, chest, Index, Robux and tutorial triggers in Play (each is one call next to code that already runs at that moment); Low Graphics count on screen; the sound in game (in moderation).

## Gotchas
- An `execute_luau` test that requires a copy of the controller loses its RenderStepped connection when the call returns, so pieces freeze where they are. Sample or capture inside one call, or hold a frame on purpose.
- Studio's phone check: `StudioDeviceSimulatorService:SetDeviceAsync("iphone_13")` + `SetOrientationAsync(LandscapeLeft)` in Edit, then Play; `StopSimulationAsync()` puts it back.
