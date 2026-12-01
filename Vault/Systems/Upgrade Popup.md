---
description: Card under the teleport bar when an upgrade is ready (aura, training stand, base level, new cannon) with the price and a Shop/Go button that teleports you there; replaces the Upgrade Alerts toast. Built 2026-11-30, drafts.
type: system
updated: 2026-11-30
---
# Upgrade Popup

User, 2026-11-30: "every time a player is ready to upgrade, they receive a UI popup (so progression is simple)". The layout is from their reference, and "the shop button would move you and open the ui". Placement (user, same day): "top center of the screen below the teleport buttons".

![[Upgrade Popup Reference.png]]
Take from it: header title and red X, the item's tile on the left, "You can now buy" over a big coloured item name, a green price, a green Shop button bottom right and a draining timer bar along the bottom. The reference's all-caps text is not copied ([[No All Caps In UI]]).

## What shows
| Kind | When | Title | Name | Button |
|---|---|---|---|---|
| Aura | next aura affordable | New Aura Unlocked! | aura name, `Red` style, icon tinted in the aura colour | Shop → `Teleport("Aura")` |
| Training | next stand affordable | New Stand Unlocked! | "<Stand> Stand", `Strength` style, muscle icon | Go → `Teleport("Base")` |
| Base | next base level affordable | Base Upgrade Ready! | "Base Level N", `Green` style, paw icon | Go → `Teleport("Base")` |
| Cannon | a new cannon unlocks | New Cannon Unlocked! | cannon name, `Orange` style, cannon icon in its colour, price "Free" | Shop → `Teleport("Cannon")` |

- Teleporting onto the Aura or Cannon pad opens that shop (`ShopPad`). Training and base land at `BaseSpawn` by the signs.
- Same trigger rule as [[Upgrade Alerts]]: once per upgrade level per session. The red ! billboards stay, and base upgrades got one over your `BaseUpgradeSign` too.
- One card at a time, queued. A newer card of the same kind replaces a queued one. The timer runs `ShowSeconds` (8), then the next card shows. The X skips to the next card. Shop/Go clears the queue.
- **Held** (not shown, the timer waits) while the tutorial or any hint runs (`TutorialController:IsHinting`; the hint's dim layer sits over the card and eats clicks) and while `ChopBar` or `EnemyFight` is open (boss fights use `ChopBar`). A card that is showing when a hold starts goes back to the front of the queue. Not `BossBar` or `GuardianBar`: those screens are always open.

## Build
- `StarterGui.UpgradePopup` (Studio only, **save the place**): `Container` 600x236 at (0.5, 0, 0, 126) anchored top-centre with `ScreenScale` (`ScalePosition`), built from `WelcomeBack` parts: `Panel` (dark, 4px black stroke, `PopScale`) holds `Header` (`Title`/`TitleShadow`, `CloseButton`), `Tile` (block fill, `Icon`, `IconShadow`), `Lead`, `ItemName`, `Price` (each with a shadow; name and title `TextScaled` with a max), `ShopButton` (block button) and `Timer.Fill`.
- DisplayOrder 0. `TeleportBar` was raised to DisplayOrder 1 so the Shops fan opens over the card.
- `Screens/UpgradePopup.luau` listens to `UpgradeAlertController.Ready` (a Signal of `UpgradePopupConfig.Card`). Colours, texts, icons, timings and the hold list are in `UpgradePopupConfig`. Header magenta and tile colours are painted with `BlockButton.Paint`.
- All text, colours, the 8 s and the icons are drafts.

## Tested 2026-11-30 in Studio Play
Checked by values and screenshots on desktop (1531x801):
- Joining a rich save showed "Base Upgrade Ready! Base Level 5". The Early Forest preset gave Silver and Jade Aura cards, $50k gave "Bronze Stand $8K Go", and admin aura tiers gave Volt, Solar and Golden Aura.
- The card sits under the bar (card y 93-268, bar bottom 84 at that size).
- Real mouse clicks on Shop teleported to the Aura pad (3.3 studs) with the Shop open, twice. One earlier click right after joining hid the card without teleporting, and the cause wasn't found. Before the hint hold, a click under the cannon hint's dim layer also failed.

Not checked: a phone or the device simulator, the hold during a real chop, a real cannon unlock, the X button, and the sound.

Related: [[Upgrade Alerts]], [[Teleport Bar]], [[Tutorial]], [[Release First]]
