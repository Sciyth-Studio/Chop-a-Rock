---
description: Welcome Back popup (offline Pet earnings, Claim / Claim x3): same 1000x700 size as the Index panel since 2026-12-01, with a spinning starburst behind the cash chest.
type: system
---
# Welcome Back

Shows once per session when the server sets the player attribute `WelcomeBackDue` (`MonetizationConfig.OfflineClaim`), which `OfferService` does after `PedestalService.OfflineEarned` (a real rejoin, or the admin "Simulate Offline Hours" command). Claim takes the cash; Claim x3 is a Robux product. Screen: `Screens/WelcomeBack.luau`; card painting comes from `ShopCards` (green card, purple x3 button), so Edit mode shows unpainted orange.

- **Size (2026-12-01, user):** "the same size as the Index UI". `StarterGui.WelcomeBack.PopRoot.Panel` is 1000x700 like `Index.Panel`; card 948x564. Message 50 px tall at y 18, chest `Icon` 270 px centred at y 212, `Title` (+$) 86 px at y 340, buttons 112 px tall at the bottom. Old 640x500 layout in `ServerStorage.UIBackup["WelcomeBack.BeforeIndexSize"]`.
- **Starburst:** `Card.RaysClip` (full card, `ClipsDescendants`, ZIndex 8) holds `Rays` (580 px, same rays image as the hatch reveal and loading cover). Image, tint, transparency and spin speed are in `WelcomeBackConfig`; the screen spins it on RenderStepped only while open.
- **ZIndex:** the GUI is `Global` ZIndex, so the order is card art 5-8, rays 8, icon shadow 9, icon and text shadows 10, text 11, buttons 12+. A new layer behind the chest must fit that order.

Related: [[Index]], [[Menu Panel Style]], [[Tile Style Reference]], [[Loading Cover]]
