---
description: 2026-11-14 HUD redesign - left menu buttons are wide rectangles, Bag moved to the Roblox top bar (TopbarPlus, white backpack icon) beside Settings on the right, icon-only Egg + Pets squares on the right edge, Egg opens a new Growing Eggs panel with Grow All (29 R$ draft), and the x2 Strength offer replaces Index while training
type: decision
updated: 2026-11-14
---
# HUD button redesign

User, 2026-11-14, from screenshots of another game (style only, don't copy that game). Built the same day, Studio + code; the user playtests.

## Left: rectangles
- `MenuButtons.Container`: Shop and Index are 264x96 rectangles (grid cell 264x96, gap 16), icon 84px on the left at x 52, Chrome label left-aligned from x 100. `MenuButtonTemplate` matches.
- `StrengthButton` (clone of Index, hidden, same LayoutOrder 2): rainbow fill (`RarityConfig.Rainbow`, like the old rail button), arm icon, "x2 Strength" title and a `Price` / `PriceShadow` line under it.

## Training offer replaces Index
`MenuButtonConfig.TrainingOffer`, run in `MenuButtons.luau` (checks every 0.5 s, training has no signal). While training and the player doesn't own the 2x Strength pass, Index hides and `StrengthButton` shows:
- no boost running: sells the 15-min boost ("Only R$ 19", `PromptBoost`);
- a boost running: sells the permanent pass ("Forever R$ 249", `PromptPass`). User: "second purchase lets them buy permanent". Fits [[Boosts Lead Into Passes]].
- owns the pass: Index stays.
The Strength boost is off the offer rail, so the left button is the only one (user's call). Later the same day the user asked to delete the unused rail buttons: `OfferRail.Container.Boosts` (x2 Strength and x2 Cash) is gone from Studio (backup `UIBackup.BeforeRectButtons["OfferRail.Boosts"]`), along with the rail-boost code in `OfferRail.luau`, `IsOnRail`, `RailBoostColors` and `RailRainbowBoost`. `OfferRail.Container` moved from x -178 to -146 to fit the narrower right column.

## Right: Egg + Pets squares
- `MenuButtons.RightContainer` 112 wide, cells 112x112. `EggButton` (red 255,40,40, egg icon `88606902814397`, LayoutOrder 1) above `PetsButton` (now orange 255,140,0, LayoutOrder 2). Labels hidden, icons centred at 84px.
- Egg opens `GrowingEggs`; Pets still opens `ActivePets`.

## Bag in the top bar
- The toolbar `BagButton` is deleted; `Toolbar.luau` makes a TopbarPlus icon instead (`ToolbarConfig.BagIcon`), still toggling the Pets inventory; the backquote key still works.
- Icon: the user's white backpack, `assets/Textures/UI/Icons/BackpackWhite.png`, group Image `77111515885046`.
- Bag (order 1) and Settings (order 2, `SettingsConfig.TopbarOrder`) are both `align("Right")` now; Settings was on the left before.

## Growing Eggs panel
- ScreenGui `GrowingEggs` (cloned from SellShop's body and header): 500x420 panel anchored right at x -160, red header matching the Egg button, "Growing Eggs" title, `GrowAllButton` in the header, `List` of `RowTemplate` rows (sunburst `Rays`, egg `Icon` from `ItemIcons` "Geode" with the egg fallback, `Progress` bar copied from the Index), `EmptyLabel` "No eggs growing".
- `Screens/GrowingEggs.luau` + `GrowingEggsConfig`: rows from `HatchPads` data sorted by `ReadyAt`, green bar and time left, gold bar and "Ready!" when done; Grow All greys out when nothing is growing.
- Grow All fires `Packets.GrowAllEggs`. Server (`GeodeService` `onGrowAll`): one egg growing → the existing per-zone Skip Timer product (9 R$) for that pad; two or more → the new **Grow All Eggs** product `3731503926`, **29 R$ (draft, not approved)**, `MonetizationConfig.GrowAll`, which sets every growing pad's `ReadyAt` to now (`GeodeService:GrowAll`). The pad skip prompt code is now the shared `promptSkip`.
- Not done: the timer doesn't pause in the panel while a skip prompt is open (the server pauses it).
- Round 2 (user, 2026-11-14):
  - **Remote open:** each ready row shows a green `OpenButton` (bar shrinks to `BarReadyWidthOffset`); it fires `Packets.OpenHatchPad(padIndex)`, and `GeodeService` `onOpenRemote` runs the normal pad hatch only when that pad is ready (no remote place or skip). The reveal still plays at the pad; away from it, the toolbar's new-Pet popup card shows the result.
  - **Close arrow:** the Pets panel's red `>` `CollapseButton` is copied onto the Growing Eggs panel's left edge.
  - **Pets panel animation:** `ActivePets` had no `PopRoot`, so the UIController never popped it. Both side panels now sit in a full-screen `PopRoot` anchored right-middle (1, 0.5) with a `PopScale`, so they pop out from the right edge. Both panels sit at x -146 beside the 112px button column.
  - **One at a time:** Growing Eggs is now `Modal = false` like ActivePets, and each closes the other on open (`ClosesScreen` in `GrowingEggsConfig` / `ActivePetsConfig`).

## Top bar, round 2 (2026-11-14)
Bag and Settings moved to the **left** side of the top bar, icons bigger (`setImageScale` 0.62, TopbarPlus default 0.5). Settings uses the user's white gear, group Image `129560734755623` (`assets/Textures/UI/Icons/SettingsWhite.png`). Bag order 1, Settings order 2.

Backups: `ServerStorage.UIBackup.BeforeRectButtons` (old MenuButtons and the toolbar BagButton).

Related: [[Tile Style Reference]], [[Inventory Tabs Reference]], [[UI Built In Studio]].
