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
- **Done 2026-12-01: long tracks load on play.** Before, 170 of 173 sounds loaded at join, including about 40 minutes of music. Now 29 tracks keep their id in the `LazySoundId` attribute with `SoundId` empty (everything in `Assets.Music` and `Assets.Ambience`, plus `Assets.Sounds` 30 s or longer: intro music, fight music, thunderstorm). `Utils/LazySound` fills the id in on the clone: `AssetRegistry.get`, the music playlist, boss music and sting, Guardian fight music and ambience. Checked in Play: 0 of 29 loaded at join, the playlist and the Forest ambience loaded and played on demand. Not played: intro, boss and fight music, thunderstorm. **A new long track** dropped into those folders works with a plain `SoundId` but loads at join; move its id into `LazySoundId` to keep join light.
- `Assets.Ambience.Ruins` reports `TimeLength` 0 (not loaded; maybe still in moderation).
- VFX pile-up test (storm + Diamond Rock; Hot Streak is off since 2026-12-01) not run yet.
