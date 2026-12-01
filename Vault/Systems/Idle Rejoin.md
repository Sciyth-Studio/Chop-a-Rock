---
description: Idle players are rejoined to the same server at 18 min idle so Roblox's 20 min idle kick never fires; IdleService, IdleController, IdleConfig.
type: project
updated: 2026-12-01
---
# Idle Rejoin

Built 2026-12-01, approved by the user ("yes" to the proposal). Roblox disconnects a player after 20 minutes with no input, and no API turns that off. Offline and pad income make AFK players likely, so the game rejoins them first ([[Launch Checklist]] item "Stop the 20-minute idle kick").

- **Client (`IdleController`):** `LocalPlayer.Idled` fires about 2 min into idling with the idle time so far. The controller schedules a request at `IdleConfig.RejoinAfterSeconds` (18 min, draft) from the start of idling. Any `InputBegan` or `InputChanged` cancels it. It sends `Packets.IdleRejoin` once.
- **Server (`IdleService`):** checks that data is loaded, ends chops, fights and training through `TeleportService:EndActivities`, requests a save, then calls `TeleportAsync` into the same server (`TeleportOptions.ServerInstanceId = game.JobId`). If that throws or `TeleportInitFailed` fires, it tries once more into any public server. In a private server it goes straight to a public server, because Roblox can't teleport into a private server by its id.
- **Arrival:** the teleport data carries `IdleRejoin = true` (only trusted when `SourcePlaceId` is this place). Once the data loads, after 8 s, the player gets an Info notification "You were idle, so we rejoined you!" (draft wording).
- **Analytics:** each rejoin starts a new session, so AFK players show up as several short sessions in Creator Hub playtime.

## Testing
- Teleports don't run in Studio. There the service only warns `Idle rejoin requested by <name>; teleports don't run in Studio`.
- Checked in Studio 2026-12-01: a request fired from the client reached the server and logged that warning. The 18-minute client timer and the real rejoin aren't tested; they need the published game (leave a client idle for 18 min).
