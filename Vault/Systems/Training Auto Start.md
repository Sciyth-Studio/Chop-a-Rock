---
description: Walk-to-start was turned OFF 2026-12-01 (user found it annoying); the Train prompt starts training again. Pushing the stick or WASD still stops it (2026-11-17, for phone players).
type: system
updated: 2026-12-01
---
# Training Auto Start

User 2026-11-17: the hint said "Press Space to stop training" on every platform, so phone players had no way to read it. They asked for training to start and stop by walking.

- **Start:** `TrainingService` checks every `TrainingConfig.AutoCheckSeconds` (0.2 s). If a player who isn't training comes within `AutoStartStuds` (4.5, flat distance) of the board on a plot they own, it calls `startTraining`, which does the usual snap and freeze. Public boards with no plot never auto-start; their prompt still works.
- **Arming:** a player can only auto-start after being further than `AutoRearmStuds` (9) from their board. Every stop disarms them, and so does a missing character, which covers respawning. `BaseSpawn` is 5 studs from the board, so spawning or teleporting home never starts training on its own; the 4.5 radius was picked for that reason.
- **Stop:** `TrainingController` watches move input on Heartbeat. It uses the ControlModule's move vector if `PlayerModule` exists and falls back to `Humanoid.MoveDirection`, since this place has no `PlayerModule` in PlayerScripts. Move input at or above `StopMoveThreshold` (0.5) sends `TrainingStopRequest`, but only after the input was let go once since training started, so holding forward into the board doesn't stop it at once. Space, B and the "Stop" touch button still work.
- **Hint:** `TrainingHint` sets its `Hint` label from `TrainingConfig.HintText`, "Walk away to stop" (4 words, every platform).
- **Off switch:** `TrainingConfig.AutoStart = false` turns off auto-start. The prompt is still there either way.

Playtested by Claude 2026-11-17 in Studio (server teleports and keyboard input): standing at the spawn distance didn't start, walking out past 9 and back to 4 started training, S stopped it, and Space stopped it without a restart while standing still. Not tried on a phone or with a controller stick.

## 2026-12-01: walk-to-start off
User: "me changing training to be a walk near instead of a press to start is actually annoying, i want that changed back". `TrainingConfig.AutoStart = false`, so the "Train" prompt starts training again. The user chose to keep walk-to-stop, Space, A/B and the Stop button, and the "Walk away to stop" hint. The tutorial train step ("Break the boards!") does not depend on auto start.
