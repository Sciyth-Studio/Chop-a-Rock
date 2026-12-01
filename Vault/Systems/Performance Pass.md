---
description: Pre-launch performance pass started 2026-12-01: what was measured in Studio, the dev leftovers tagged EditorOnly, all sounds loading on join, and what still needs a real phone.
type: project
updated: 2026-12-01
---
# Performance Pass

Started 2026-12-01 from the [[Launch Checklist]] performance section.

## Studio can't stand in for a phone
- `Stats:GetTotalMemoryUsageMb()` and the per-tag memory in a Studio playtest cover Studio, its plugins and the server and client together (3.5 GB total, LuaHeap ~990 MB). Use `gcinfo()` in the Client datamodel for the game's own client Lua heap: 24.9 MB, flat over 20 s.
- Frame rate in Studio with the MCP running was 15 FPS; meaningless for phones.
- Phone numbers (FPS, memory, cold join time) need the user on a real device with the MicroProfiler and the Developer Console.

## Done 2026-12-01
- Tagged `EditorOnly` (in Studio, Team Create saves it): `VFXReference` (67 parts, 144 enabled emitters), `BossAnimPreview` (174 parts), `TemplateR15`, `Cube.041` (23 emitters), `Main`, two stray `VFX_Chop_CutLine` copies at the Workspace root. No code reads them. A live client went from about 1,250 to 916 parts and 39 enabled emitters. Survey script: count `BasePart`s and enabled `ParticleEmitter`s per Workspace child with their tags.
- MaxDistance audit: see the Launch Checklist (only the Boss Arena gate sign was unlimited; set to 250).

## Open
- **Every Sound loads on join.** 170 of 173 sounds were loaded a few seconds after joining, including 18 tracks over a minute (13 music tracks, boss fight tracks, intro music, fight music, thunderstorm), about 40 minutes of audio. A Sound with a SoundId anywhere in the DataModel downloads on join. Proposed fix (not built): long tracks keep their id in an attribute and get `SoundId` set only just before they play.
- `Assets.Ambience.Ruins` reports `TimeLength` 0 (not loaded; maybe still in moderation).
- VFX pile-up test (storm + Diamond Rock; Hot Streak is off since 2026-12-01) not run yet.
