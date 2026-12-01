---
description: Potions (built 2026-11-12, partly played by Claude) - one-size 10 min boosts kept in the bag and drunk from the new Potions tab; only from bosses; PotionService on top of BoostService timers; Bag button back on the hotbar with Pets / Eggs / Potions tabs
type: system
---
# Potions

Design: `PotionPlan.md` (user approved 2026-11-12, "this is perfect as a reward"). User calls: **only from bosses**, **one size** (no Small/Medium/Big), tutorial keeps its auto 2x Strength, the Boss Egg (not built) always gives the boss Pet at ~8% of the Boss Chest.

## How it works
- Five potions in `PotionConfig`: Luck (x2 egg luck), Strength (x2 training), Hatch (eggs hatch 2x as fast), Speed (+8 walk speed), Focus (Perfect zone 1.5x, capped at 17%). Each lasts `Seconds` 600.
- **Bag:** `data.Potions[key] = count`. `PotionService:Grant` / `GrantRandom` / `Drink` / `Clear`. Packet `DrinkPotion(key) -> bool`.
- **Timers:** a drunk potion is a personal boost in `BoostService` under the key `Potion<Key>` (same save, countdown, cap, `BoostEnds<key>` / `BoostPaused<key>` attributes). `BoostService` asks `PotionService:IsPaused` for those keys. Counts down only while: Strength = training, Luck = in a zone (`ZonePresenceService`), Hatch = an egg is hatching (`GeodeService:IsHatching`), Focus = in any chop (rock, Diamond, boss, Guardian), Speed = always.
- **Effects:** Strength adds +1 in `PassService:GetMultiplier("Strength")`. Luck multiplies the luck in `GeodeService.GrantGeodes`. Hatch pulls hatching pads' `ReadyAt` earlier by 1 s per second (`GeodeService:AdvanceHatching`, PotionService tick). Speed is a `WalkSpeedService` bonus (source `Potion`). Focus passes a `perfectScale` into `ChopZones.Classify` on all four chop services, and `ChopBar` draws it from the `BoostEndsPotionFocus` attribute (multiplied with the boss's mad scale).
- **Drops:** a credited boss win gives the Boss Chest roll (potions x3, one of each, or the Boss Egg; [[World Bosses]] Boss Chest) instead of 1 random potion (2026-11-14). A time-out after mad still gives 1 with a 25% chance (`BossAlmostChance`). `PotionConfig.BossWinCount` is unused now.
- **Labels:** potions are added to the bottom-right boost labels (`Screens/BoostPills`) with their own text style (new `Purple` style for Focus).
- **Admin (Shop tab):** Give Potion (x3; Random or a type, alias `potion`), Clear Potions (`nopotions`).
- Not built yet: the Strength potion run-out "Get it forever?" card, analytics events, the Boss Egg (the chest is built).

## Models (2026-11-14)
3D potions for the Boss Chest reveal: `tools/meshlab/models/Potion.luau`, seeds 1-5 = Luck (round flask), Strength (square jug), Hatch (egg bottle), Speed (slim bottle with wings), Focus (cone flask). Each one is `Liquid` (liquid, stopper and wings in vertex colours) and `Glass` (Transparency 0.55 in Studio). Plain UVs, no studs, because studs on round glass look bad.
- **Emblems are textures, not geometry (user 2026-11-14):** "we have icons": they're cut out of the existing `Clean/` icons by `assets/Icons/Potions/Emblems/crop_emblems.py` (`blender -b -P`). It crops a square around the emblem, keys out the liquid colour (sample points per icon, plus extra samples for the Hatch's darker liquid side), keeps what is joined to a centre strip and fills its holes. Each emblem is a 256 px PNG, put on as a `Decal` on the front face of an invisible `Label` part. Ids in `Emblems/assets.json`: Luck 108325248174299, Strength 74308480081351, Hatch 116481110939035, Speed 77518055231894, Focus 79880123188850. The first cuts clipped the Luck and egg outlines. Leave a margin, because the emblem plus its rim runs further down than it looks.
- One FBX for the chest and all five potions: `assets/Decor/BossRewards/BossRewards.fbx`, asset 107230648332387 ("Boss Rewards"). It loaded upright, with no rotated pivot. Templates are in `Assets.Models.Potions.Model_Potion_<Key>`, pivot at the bottom centre.

## Bag button and tabs (Studio)
- `Toolbar.Bar.BagButton`: the old Pets toggle restored from `UIBackup["Toolbar.BeforePetsRight"]`, label "Bag", outlined golden backpack icon, first in the bar (954 wide). `Screens/Toolbar` opens the Pets panel on click (`ToolbarConfig.BagButtonName`); ~ still works. The right-side `PetsButton` menu button is deleted (`MenuButtonConfig`), and `OfferRail.Container` moved back to x -16.
- `Pets.PopRoot.Panel.Tabs`: three 120 px tiles left of the panel (`TabPets`, `TabEggs`, `TabPotions`, each with an `ActiveColor` attribute; idle grey `PetsConfig.IdleTabColor`). `Screens/Pets` swaps the header title and icon, the count line, and the grid: Pets tab = Pets (Equip Best and +1 Slot shown), Eggs tab = eggs, Potions tab = potion cards (`PetStacks.PaintPotion`) whose detail popup shows the effect, "Lasts 10 min" and **Drink!**.
- Backups: `ServerStorage.UIBackup["Toolbar.BeforeBagButton"]` (Toolbar, Pets, MenuButtons, OfferRail).
- Reference: [[Inventory Tabs Reference]].

## Icons
Real set since 2026-11-12, from the user's ChatGPT run of `assets/Icons/Potions/Prompts.md`: sheet `assets/Icons/Potions/PotionSheet.webp`, cut and cleaned into `Clean/` (alpha ramp 150-230, islands under 400 px dropped, split on column gaps, 8% padding, 512 px), outlines baked into `Outlined/` (ids in its `assets.json`): Luck 136122184424656 (round flask, clover), Strength 76548713469285 (square jug, arm), Hatch 102090116512531 (egg bottle), Speed 78675091475510 (winged slim bottle, bolt), Focus 130676061399927 (cone flask, target). The Potions tab uses the Luck one. The Eggs tab uses the pack's `Item/Egg/Egg 1st` (user's pick), outlined, 88606902814397. The old pack-bottle stand-ins (`StandIn/`) are unused.

## Played by Claude 2026-11-12
Bag button opened the panel, the Potions tab showed both potions with counts, clicking a card opened the popup, Drink! drank a Speed potion (walk 105 → 113, count 3 → 2, label "Speed Potion (09:58)"), a Luck potion drunk in the lobby showed "paused". Not played: Strength, Hatch and Focus effects, boss drops, the Eggs tab.

Related: [[Toolbar]], [[World Bosses]], [[Boosts Lead Into Passes]]

**Pause icon (user 2026-11-13):** a paused boost or potion label shows a pause icon instead of the word "paused". `BoostPills.Stack.PillTemplate` has `PauseIcon` (two 8x26 bars, upright since 2026-11-13, with a `UIGradient` and a 2.5 px `UIStroke`) and `PauseIconShadow` (black, 40%, 2,3 offset), just left of the item icon. `Screens/BoostPills` paints the bars in the label's own text style (gradient + stroke from `TextStyleConfig`) and narrows the label by `PauseIconGapPixels` (44) while paused. Falls back to the word if the icon is missing. Backup: `UIBackup["BoostPills.BeforePauseIcon"]`.

**Double Potion icon (2026-11-22, [[Remove Eggs]]):** in Animal mode the Hatch potion is the Double Potion and uses its own icon, `Potions/Outlined/Potion_Double.png` 81564621321647 (gem-cut six-sided bottle, golden liquid, two white paw prints; source `Potions/Clean/Potion_Double.png`, raw `Potions/DoublePotionRaw.webp`). Egg mode keeps the egg bottle. Avoid two round shapes side by side for a 'double' bottle: the twin-flask try looked suggestive. **3D Double Potion (2026-11-22):** `tools/meshlab/models/Potion.luau` seed 6, a six-sided gem bottle built with `S:loft` (flat front face toward -Z, apothem 1.13), gold faceted cap; `Liquid` 96 tris, `Glass` 156. FBX `assets/Decor/BossRewards/DoublePotion.fbx`, asset 103890118525402 ("Double Potion Bottle"). Template `Assets.Models.Potions.Model_Potion_Double` (same setup as Hatch: Glass T 0.55, Label 1.25 at (0, 0.95, -1.16) with the paw emblem `Emblems/Double.png` 106316881789976, cut from the white paw islands of `Clean/Potion_Double.png`), in `AssetRegistry`. `BossChestConfig.PotionModelKeys.Hatch` points to it in Animal mode. Checked side by side with the Hatch bottle in Studio Edit (screenshot); the place was saved (version 1247).
