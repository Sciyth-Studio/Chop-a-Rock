---
description: Pet size tiers (built 2026-10-28, 10x ladder 2026-12-01) - Tiny, Normal, Big, Giant, Huge, Colossal, Mega, Titan rolled on every grant, luck pushes only the sizes above Normal, looks only (no $/s), soft stud caps per place, size labels.
type: system
---
# Pet sizes

Decided by the user 2026-10-28. Every number is a draft in `PetSizeConfig`.

## Rules
- Tiers, odds and model scale (user approved 2026-12-02 after asking for 20x, "10x isnt big enough"; kids like huge): Tiny 15% x0.75, Normal 54% x1, Big 18% x1.5, Giant 8% x2, Huge 3.5% x3, Colossal 1.1% x5, Mega 0.3% x10, Titan 0.1% x20. History: x0.75-x2 (2026-10-29), x10 top (2026-12-01). Keys kept so saved Pets and the tutorial first Pet (`TutorialConfig.FirstPetSize = "Huge"`, now x3) need no migration.
- Soft caps (`PetSizeConfig.Caps`, `PetSize.Fit` / `CappedScale`): a Pet grows at its full size scale until its longest side reaches `KneeStuds`, then eases toward `MaxStuds` and never passes it, so a Titan always looks bigger than a Mega. Measured on the real model, so big species (Big Croc, Dragon) hit the cap earlier. Since 2026-12-02 (user approved the 40/24/40 ceilings): pen 24 → 40 studs (pen is 56 wide, 52+ deep; a square-ish 40-stud Titan turned 45° can poke a couple of studs past the box corners); held over the head 12 → 24; drop and geode reveal 24 → 40. A Normal Pet is about 6 studs in the pen, in the hand and as a rock drop, about 3 in the hatch pad reveal. Uncapped, a Titan Big Croc would be 270 studs.
- Pen: each Pet hops inside the pen box minus `max(PenMarginStuds, half its footprint diagonal)`, so a Titan barely moves and stays inside the box (except the corner case above); its Pick Up prompt range grows by half of how much the size made it longer (`SizeGrowth` attribute on the pen model).
- Rock drops (`HatchController/AnimalReveal`) are built at `PetConfig.ToolScale` x size since 2026-12-02 (user: "match hand scale"), so a dropped Pet looks the size it will be in your hand; before, drops were half that and a Giant on the ground looked like a Normal in hand. The shuffle look-alikes use the same scale.
- Pen Pick Up prompt $/s uses `PetModifier.Rate` (2026-12-02): it passed the raw saved `Income`, which is nil for most Pets, so every prompt read $0/s.
- UI previews (Pets panel, Sell Shop, Index, toolbar) fit the model to the frame, so size shows only as the label and the name prefix. Confetti fires for Huge and up (`ConfettiConfig.HatchSizes`).
- Looks only: size never changes $/s, sell value, Equip Best or the [[Balance Model]].
- Luck raises only the sizes bigger than Normal (Scale > 1): `PetSize.Chances(luck)` multiplies them by the hatch luck (`GeodeService/Luck.Total`, the same number geode odds use), capped so together they reach at most `MaxBigShare` (75%). Tiny and Normal shrink together to make room, so luck makes Tiny rarer too (same chances on the 2026-12-02 ladder: luck 2 gives Tiny 8.3%, Normal 29.7%, Titan 0.2%; the cap is reached at luck 2.42: Tiny 5.4%, Normal 19.6%, Titan 0.24%). Only geode cracks pass luck. Geode Fall, admin, purchase and pending grants roll at luck 1.
- Exclusive Pets (Champ, Kingy) are always Normal, like modifiers.

## Where things live
- Shared: `Config/PetSizeConfig` (order, weights, scales, the `TextStyle` per tier, the `Size` attribute name), `PetSize` (Get, IsShown, Scale, Chances, Roll, Name = "Huge Zappy Bloky").
- Data: `Pet.Size` (nil = Normal). `PetService.add` rolls it; `PetService:SetSize` is the admin path (fires `ModifierChanged` so pedestals rebuild).
- Scaling: `PedestalService/Display` scales `PlacedPet` by `PetScale x size` and rebuilds it when the size changes; `PetService/Tools` scales the held tool by `ToolScale x size` and moves the grip with it.
- `GeodeHatched` carries the size (after the modifier string).
- UI: `HatchReveal.Content.Body.SizeLabel` (Trait copy at y 548, under the preview) and `SellShop` `CardTemplate.SizeLabel` (Modifier copy at y 36, top of the preview) show the tier name in its text style (all plain Chrome, never coloured; user 2026-10-29); hidden for Normal. Tool names, the pedestal prompt, the pedestal title and Pets panel rows use the prefixed name. Since 2026-11-05 the pedestal info billboard sits `PedestalConfig.InfoGapStuds` above the Pet's measured top (bounding box), so it fits every animal and size.
- Admin: Pets tab "Held Pet: Set Size" (alias `size`).

Related: [[Pedestals]], [[Weather]], [[Geode Shop]], [[Sell Shop]]

## Tested 2026-10-28
Play with the worktree scripts pushed into Studio: `Chances` at luck 1 gave exactly 70/20/7/2.5/0.5 and 100k rolls matched; luck 2 gives Normal 40%, luck 4 and up hits the 75% cap (Normal 25%). Admin Grant Random Pet + Set Size Enormous + Equip Best: the pedestal `PlacedPet` scaled 4.00 (2 x 2), title "Enormous Bloky", seen on screen. The HatchReveal screen module drawn with a Giant Zappy Nesty showed "Giant" in orange under the preview (seen). Not checked: a real geode crack end to end (a `GeodeHatched` fired from the Studio server context didn't open the reveal), the held tool and grip, the Sell Shop card label, the info billboard lift after it dropped from 6 to 4.5 studs per scale.

**Names reworked 2026-10-29 (user):** after a short-lived L/XL/XXL/XXXL rename, the user picked Tiny, Normal, Big, Giant, Huge, Colossal and added Tiny below Normal. The update wasn't published yet, so the keys changed too (no migration). Old test keys (`Large`, `Enormous`) fall back to Normal. The test notes above use the old names.

**Pedestal sign (user, 2026-10-29):** size sits on its own line above the Pet name, the same way weather modifiers do. The title shows only the Pet name. `PedestalInfo` (Studio, `Assets.VFX.Pedestal`) grew from 4.4 to 5.4 studs tall and gained a `Size` label (a Modifier copy) on the top row: rows are Size, Modifier, Title, Detail. With no modifier, the size moves down into the Modifier row so it sits right above the name. All tiers use the plain Chrome style (white, black outline): the user doesn't want sizes coloured (2026-10-29). `PedestalConfig.InfoHeightStuds` went from 7.5 to 8, so the name and $/s stay where they were. Tool names, the pedestal prompt and the Pets panel still use the prefixed name ("Colossal Bloky").
