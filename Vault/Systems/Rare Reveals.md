---
description: 2026-12-01 tiered animal-drop reveal above Legendary - Mythic/Cosmic get a shockwave; Secret, Eternal and Divine add a tease glow, a freeze (dim, music duck, camera push), shockwave(s), rays, shake, an on-screen name card, an impact/riser and a gold server announcement; presentation only; RevealTierConfig, HatchController/Spectacle; not playtested.
type: system
---
# Rare reveals

Built 2026-12-01 for the [[Launch Checklist]] item "make Secret hatches spectacular" (done when a Secret looks clearly bigger than a Legendary). The user approved the tiered proposal as is ("yes to 1 / yes to 2 / no to 3"): Mythic and Cosmic get a small step (shockwave only), and announcements stay in the player's own server (no cross-server). All numbers are drafts.

**Rule:** presentation only. The server rolls the animal before the reveal starts. The silhouette flicker is the same honest cycle through the zone's animals, with no fake near-misses. Only the player who broke the rock sees the reveal (the drop packet goes to them alone); everyone in the server sees the announcement.

## Beats by rarity (`RevealTierConfig.Tiers`)
| Rarity | Tease (last 0.5 s of flicker) | Freeze | Pop | Card | Sound | Extra time |
|---|---|---|---|---|---|---|
| Legendary and below | none | none | as before (burst, flash, confetti for the zone's 4th-6th animal) | no | rarity sting | 0 |
| Mythic, Cosmic | none | none | + one rarity-coloured shockwave | no | rarity sting | 0 |
| Secret | rarity glow light grows, flicker ticks speed up | 0.35 s: dim, saturation -0.4, music -12 dB, FOV push 12 | shockwave, shake 0.6 | "Secret!" + name | sting + impact | +0.8 s |
| Eternal | same + riser | 0.5 s, saturation -0.6, -18 dB, FOV 14 | 2 shockwaves, light rays, shake 0.8 | "Eternal!" | riser, sting, impact | +1.0 s |
| Divine | same + riser | 0.7 s, saturation -1 (black and white), -24 dB, FOV 16 | 2 rainbow shockwaves, rainbow rays, colour floods back, shake 1.0 | "Divine!" | riser, sting, impact | +1.3 s |

- Shake goes through `FallEffects.ShakeCamera`, so the Screen Shake setting turns it off. Low Graphics scales every emitter's `EmitCount` by `SettingsConfig.LowGraphicsEmitScale`.
- If two drops land at once (Double potion), only the first big one freezes and dims (the "lead" stage); the other still gets its shockwave, rays and card.
- The music duck is an `EqualizerSoundEffect` on `SoundService.Music`, not the group volume, so the Music slider is never touched. The FOV push only restores if nothing else moved the camera FOV meanwhile (Hot Streak and Master chop also drive FOV).
- Server: `ZoneGeodeService/Animals` `announce` sends the gold `Announcement` kind (8 s, shows even with Notifications off) for Secret and up, as "Name found a Secret Unicorn!", timed to the pop. Lower rarities keep the zone-top-two `Event` toast.

## Pieces
- Code: `src/shared/Config/RevealTierConfig.luau`, `src/client/Controllers/HatchController/Spectacle.luau`, wired in `HatchController/AnimalReveal.luau` (tease, freeze, pop, longer stand time).
- Studio: `Assets.VFX.Hatch.VFX_Reveal_Shockwave` and `VFX_Reveal_Rays` (emitters with `NoTint` keep their own colour; others are painted the rarity colour or `RarityConfig.Rainbow` from code, sizes scaled by the animal's size up to x3); `StarterGui.RevealCard` (Card > UIScale, Rarity, PetName); sounds `SFX_Reveal_Riser` and `SFX_Reveal_Impact`. All registered in `AssetRegistry`; a missing one warns once and is skipped.
- Sounds: rendered from earshot's bank in `assets/Sounds/Reveal/`: `RevealRiser.wav` (riser/rush, 1.2 s, ends on its peak at the pop; earshot "reverse cymbal swell" z +3.5) and `RevealImpact.wav` (impact/classic trimmed to 2.2 s; "cinematic hit with a long tail" z +3.8; impact/blast was rejected for a second hit in its tail). Both clean. See the upload status below.
- Admin: "Next Hatch Rarity" (Geodes tab, bar `rarity <name>`) and Ctrl+Shift+H (Secret) now also force the next **animal drop**: `GeodeService:TakeForcedRarity`, then `forcedAnimal` picks that rarity's animal in the rock's zone, or the first zone that has one (the flicker then shows the rock zone's silhouettes).

## Status
- Studio pieces built 2026-12-01 in Edit (save the place): `VFX_Reveal_Shockwave` (Diamond shockwave + white core [NoTint] + Master ring + LevelUp glints, scaled to ~30 studs) and `VFX_Reveal_Rays` (the Welcome Back sunburst 98918865309369 as two counter-rotating FacingCamera sprites, soft glow 131288307457982, glints; already-uploaded textures, no new uploads), both checked in Edit with `Capture.hold` (rays at 0.6 s, ring at 0.22 s, tinted Secret pink). Showcase stands `Workspace.VFXShowcase.Player.Stand_VFX_Reveal_*` at the end of the row. `StarterGui.RevealCard` (DisplayOrder 9, card at 24% from the top, Rarity label tilted -3°, PetName with the Chrome style).
- **Sounds not uploaded yet:** auto mode blocked the Open Cloud upload. `Assets.Sounds.Hatch.SFX_Reveal_Riser` (Volume 0.35) and `SFX_Reveal_Impact` (Volume 0.5) exist with an empty SoundId, which `Spectacle` skips silently. Once the WAVs in `assets/Sounds/Reveal/` are uploaded as Audio under the group, paste `rbxassetid://<id>` into each SoundId and save.
- Not playtested; the user tests.

- **Sounds uploaded 2026-12-01 by the main session:** `SFX_Reveal_Riser` 117922196333058, `SFX_Reveal_Impact` 82241195118427 (Audio, Sciyth Studio group), set on the Sounds in `Assets.Sounds.Hatch`. Ids in `assets/Sounds/Reveal/uploaded.json`.

## Luck count-up (2026-12-01)
The user asked for the luck number above the animal, counting up, instead of the "Lucky xN!" toast (as eggs had it). `AnimalReveal` reuses the egg-era `EggInfo` billboard (`EggDropConfig.LabelTemplateKey`, clover + Luck label) above the silhouette: it counts x1.00 up to the drop's total luck over the flicker (`ShuffleSeconds`, cubic ease, `AnimalDropConfig.LuckLabelFormat`), holds through the freeze, then lifts `LuckLabelRevealLiftStuds` (8, draft) at the reveal to sit above the name label, and leaves with the hop. The toast is gone. Not playtested.
