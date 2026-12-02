---
description: Since 2026-12-01 the Studio Baseplate and every dev showcase sit 20,000 studs out on X (x -20000), tagged EditorOnly, so players never get them; the game floats over open sky.
type: reference
updated: 2026-12-01
---
# Dev area

On 2026-12-01 the user asked for the Studio Baseplate (the big grey 2048x2048 part named `Baseplate`) and all the development stuff on it to be moved out of player render distance.

- **Everything was shifted by X -20000** (same Y and Z, so the rock showcase still lines up with its zones): `Baseplate`, `VFXShowcase`, `RockShowcase`, `DecorShowcase`, `EggShowcase`, `VFXReference`, `BossAnimPreview`, `TemplateR15`, `SliceTest`, `Cube.041`, `Main`, three stray `Part`s and two `VFX_Chop_CutLine` copies.
- **All of it is tagged `EditorOnly`** (`SliceTest` stays `StudioOnly`), so servers move it to `ServerStorage.EditorOnly` at start. The Baseplate was untagged before; players never stood on it (raycasts at every plot, base spot and teleport point hit Lobby, BasePlots or Zones).
- **Stays in place:** `BossPreview` (EditorOnly, inside the Boss Arena on purpose) and `AdminWarps`.
- **Result:** the lobby, bases and zones float over open sky. Playtested 2026-12-01: spawn on the base fine, no errors.
- **To work on showcases in Studio,** fly to x -20000. New dev content goes there too, tagged `EditorOnly`. The rock showcase rebuild script's `CENTER_X` is now -20900 ([[Rock Showcase]]).
- **Not checked:** whether a player can now fall off an edge into the void where the baseplate used to catch them. Roblox kills them below `FallenPartsDestroyHeight` and they respawn at their base.
