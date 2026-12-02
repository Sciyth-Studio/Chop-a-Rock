---
description: Earshot audits of every Sound in the game - 2026-12-01 full mix pass (SFX, music, ambience, boss and Guardian sounds; Volume fixes applied) and the 2026-11-11 SFX pass (clipping, late starts, off-name sounds).
type: reference
---
# SFX audit

## 2026-12-01 mix pass (pre-release)
Launch Checklist item: one too-loud sound cut playtime 20% in an A/B test. Claude measured all 144 audio files the game plays (`ReplicatedStorage.Assets.Sounds`, `Assets.Music`, `Assets.Ambience`; long tracks through their `LazySoundId`) with earshot `measure` and ranked them with `rank` for "a harsh shrill piercing high-pitched sound". These are measurements only; nobody listened.

- **Routing:** `AssetRegistry.get` puts every SFX in `SoundService.SoundEffects`; music and ambience controllers use their groups. Both groups sit at Volume 1, so game level = file LUFS + 20·log10(Volume). Only the Settings sliders move the groups.
- **Reference levels:** sound effects have a median of **-22 LUFS** in game. UI sounds sit about -30, ambience about -34 (a quiet bed), and lobby music now about -19. Boss and Guardian moments go up to about -15, which is 7 dB over the median. Keep new sounds inside these bands: set Volume = 10^((target - file LUFS)/20).
- **What plays most often:** every chop plays `SFX_Chop_<quality>` (-22), `SFX_Rock_Break` (×0.4 `HitSoundVolumeMultiplier` on hits, full on the break; -21.8) and `SFX_Money_Gain` on each payout (-26; bright, centred around 10 kHz, but not ranked harsh). Then UI hover and click (-38 and -30). Guardian `*_Hurt` sounds play on **every hit** of a Guardian fight.
- **Found:** boss and Guardian sounds added after 2026-11-11 had Volume set around 1.06 and played at -11 to -15, which is 7-11 dB over everything else. `FrostYeti` boss music played at **-7.2**, 12 dB over the other boss tracks, because its file is mastered hot. The rank put `Guardian_Bat_Hurt` (z +3.3, balloon squeak) and `Guardian_Bunny_Hurt` (z +3.2) at the top for shrillness, and both played at -11 to -13 on every hit. `Boss_Dizzy` (a loop that reads as a record scratch) and `Boss_SpotMoved` (hiss centred around 10 kHz) played at -17.5. Lobby music had an 11 dB spread between tracks. `Slice_Fuse` is a hissing loop (spray can, z +3.8).
- **Applied (Studio, user approved):** each changed Sound keeps its old value in `AuditOldVolume`.
  - Boss music: FrostYeti 1.03 → 0.26.
  - Guardian hurts: Bat 1.04 → 0.42, Bunny 0.86 → 0.43, Penguin 1.06 → 0.59, Salamander 0.94 → 0.61, Zebra 0.87 → 0.60.
  - Guardian calls: Bat 0.78 → 0.48, Zebra 1.0 → 0.66, Crab 1.06 → 0.75.
  - Boss sounds: Win 1.06 → 0.67, MadRoar 0.74 → 0.48, Stomp 1.06 → 0.69, ShellHide 0.8 → 0.54, Roar 0.67 → 0.47, Swing 1.06 → 0.72, BigLand 1.01 → 0.84, HitShell 1.06 → 0.73, Dizzy 0.56 → 0.33, SpotMoved 1.06 → 0.62.
  - Slice_Fuse 0.5 → 0.30.
  - Music (all were 0.5): Bossa Nova Party 0.33, Happy Adventure 0.35, Prima Bossa Nova 0.36, Positive Day 0.37, One Day One Night 0.45, Roselita 0.59, Turkish March 1.0. Turkish March is capped at 1.0, so it still plays about 2 dB under the others.
- **Still open (needs new audio):** clipping is baked into Cannon_Boom, Cannon_Land, Rock_Break, FrostYeti, BigCroc and Battle Approach Sting. Weather_HeatWave and Weather_Eclipse have no SoundId. The **Ruins ambience** (id 99191302389203, Volume 0.327, about double the other zones) can't be downloaded ("Asset is not approved for the requester"), so it is unmeasured and may be silent in game. The Guardian Snore and Snort play at -47 and -40, but they are 3D sounds on the Guardian.
- **Re-run:** the scripts (`dl.py`, `meas.py`, `report.py`, `prop.py`) were in that session's scratchpad. To re-run, download the audio as below, run `api.measure` on each file, and add `20·log10(Volume)`.

## 2026-11-11 SFX pass

Claude ran earshot (`measure`, `describe`, `rank`) on every `SFX_` sound in `ReplicatedStorage.Assets.Sounds`. Audio was downloaded through the Open Cloud key, which needs the **Asset Delivery** permission (`legacy-asset:manage`; added by the user 2026-11-11). The files come back gzip-compressed OGG. The script and data are in that session's scratchpad, not in the repo. To re-run: download with `asset-delivery-api/v1/assetId/<id>`, gunzip, then call earshot's Python (`%APPDATA%\uv\tools\earshot\Scripts\python.exe`, `from earshot import api`).

"Game level" = the file's loudness (LUFS; RMS for clips under 0.4 s) plus the Sound's `Volume` in dB. Across all SFX the median is **-24 LUFS**, with the middle half between -29 and -20. These are measurements; nobody listened.

### Fix first
- **Clipping baked into the file** (samples at full scale, so it distorts at any volume): Cannon_Boom 9,414 clipped samples and true peak +2.8 dBTP, Cannon_Land 5,440, Diamond_Despawn 251, Rock_Break 108 (plays on every rock break), Slice_ThrowBomb 72, Rush_Chime / Weather_Start 44, Chop_Master 36.
- **Much louder than the rest:** Cannon_Boom -8.9 (15 dB over the median), Intro_Teleport -12.4, Cannon_Land -12.5, Intro_CarDrive -13.4.
- **Much quieter than the rest:** UI_Hover -50, UI_PanelOpen / PanelClose / Tab / ShopBell about -41, Enemy_Tick -41, Diamond_Beacon -36, Diamond_Tick / Rush_Tick -36. The UI sounds sit about 16 dB under everything else.
- **Silence before the sound** (the sound starts late after it is triggered): Intro_GoTrain 0.39 s, Intro_Dizzy 0.37, Weather_Sandstorm 0.35, Diamond_Appear / Level_Up 0.30 (0.375 at its 0.8 speed), Rock_Rise 0.30, Intro_Gulp 0.30, Diamond_Shimmer 0.25, **Diamond_Shatter 0.21** (the break should land on the hit), **UI_Error 0.20** (feedback feels laggy), Cannon_Whoosh 0.18. Fix with `Sound.TimePosition` or a trimmed re-upload.
- **No audio:** Weather_Eclipse and Weather_HeatWave have no SoundId.

### Sounds that may not be what their name says (earshot's top reading, z)
- **Chop_* (all five qualities):** a success chime (z 3.9) or kalimba note (3.0), not an impact. Pitch-shifted per quality (Bad 0.5, Mid 0.6, Good 1.0, Great 1.1, Perfect 1.25), so possibly on purpose.
- **Rock_Crack / Hatch_Step:** a squishy wet squelch (4.2).
- **Enemy_Roar:** a cow mooing (3.5). **Intro_GoTrain:** a cow mooing (2.8).
- **Intro_CarDrive:** a phone vibration buzz (3.2) or error buzz (2.8), not an engine.
- **Slice_ThrowBomb:** coins dropping (3.2), not a throw.
- **Cannon_Equip:** digging in soil (3.5).
- **Diamond_Hit / Money_Gain / Diamond_Payout:** coins dropping (3.7). Right for money, wrong for the Block round's "Blocked!".
- These match their names: Cannon_Boom explosion (4.4), Cannon_Whoosh fast whoosh (4.0), Enemy_Hit punchy impact (4.5), Slice swipes (3.7-4.4), Train_Steel glass ting (4.7), Train_Vault door slam (4.1), Weather_Thunder / Thunderstorm thunder (3.5 / 4.0), HotStreak_Loop crackling fire (4.7), UI_Click wooden block (3.8), UI_Error error buzz (4.0).

### Block round sounds
- Ranked for "a metal shield blocking a heavy hit, a solid clang": **Train_Vault** is the only strong match (z 3.5, sounds like a door slam), so it should replace Diamond_Hit's coins for "Blocked!". No sound in the game is a true metal clang.
- Ranked for "a rising whoosh building tension": **Cannon_Whoosh** is the only plausible match (z 2.8). It is 3.2 s long with a 0.18 s lead, so it needs trimming to fit the 0.6 s wind-up. The current warning sound, Intro_SlideUp, reads as a glass harp tone or balloon squeak (3.6 / 2.7).
- Enemy_Hit (Ouch, punchy impact 4.5) and Chop_Perfect (chime, pitched up) fit their jobs.

### Applied (2026-11-11, Studio edits; the place must be saved)
- **Volumes:** Cannon_Boom 0.5 to 0.18, Cannon_Land 0.5 to 0.21, Intro_Teleport 0.6 to 0.25, Intro_CarDrive 0.4 to 0.15. UI_PanelOpen 1.9, PanelClose 1.7, Tab 1.65, ShopBell 1.95 (all were 0.5), UI_Hover 0.3 to 1.25, Enemy_Tick 0.7 to 2.6, Diamond_Tick / Rush_Tick 0.5 to 1.0. Each changed Sound keeps its old value in the attribute `AuditOldVolume`. The UI sounds were brought to about -30 LUFS, a little under the gameplay sounds, not to the -24 median.
- **Start offsets:** a Sound's number attribute `StartSeconds` is copied to `TimePosition` by `AssetRegistry.get`. `LocalSound.PlayInstance` (used by `LocalSound.Play` and the Diamond Rock's `playOnce`) plays from there through `Sound:Play()`, because `PlayLocalSound` may ignore it. Set on Diamond_Appear and Level_Up 0.28, Diamond_Shimmer 0.23, Diamond_Shatter 0.19, UI_Error 0.18, Rock_Rise 0.28, Weather_Sandstorm 0.33, Cannon_Whoosh 0.16. Checked in Play: UI_Error started at 0.18 and ended on time. Sounds played through other paths (HotStreak, the egg tick, 3D sounds a controller plays itself) get the position only if they `:Play()` the AssetRegistry copy.
- **Not changed:** the intro sounds (GoTrain, Dizzy, Gulp), because the intro timeline was timed by eye around them as they are. The clipped files, the silent weathers and the off-name sounds need new audio.
- **Block rounds:** "Blocked!" now plays Train_Vault, and the warning plays Cannon_Whoosh (its peak lands about 0.8 s in, during the cursor pass).

Related: [[Block Rounds]], [[Open Cloud Key]]
