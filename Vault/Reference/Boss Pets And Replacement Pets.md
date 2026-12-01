---
description: 2026-11-14 the three Boss Pets (Big Croc, Boulder Crab, Frost Yeti) and the Pufferfish, Woolly Mammoth and Anaconda that replaced the Crab, Yeti and Alligator; sheets, how they're built, ids, config and placement rule.
type: reference
---
# Boss Pets and replacement Pets (2026-11-14)

The Crab (Ocean Common), Yeti (Snow Secret) and Alligator (Swamp Legendary) looked too much like the world bosses, so the user replaced them: **Pufferfish**, **Woolly Mammoth** and **Anaconda** (the user's own pick over an Axolotl). Each boss also got a Boss Pet for the Boss Egg. Prompts: `assets/Pets/BossPets/Prompts.md`. Builds: `assets/Pets/BossPets/BossPets.blend`. The front is the top-left view on every sheet.

![[Boss Pets Lineup.webp]]
![[Big Croc Pet Reference Sheet.webp]]
![[Boulder Crab Pet Reference Sheet.webp]]
![[Frost Yeti Pet Reference Sheet.webp]]
![[Pufferfish Reference Sheet.webp]]
![[Woolly Mammoth Reference Sheet.webp]]
![[Anaconda Reference Sheet.webp]]

## How they're built
- **Boss Pets use the bosses' own method** (user: "the og boss models used different techniques"). `build_boss_pets.py` runs the helpers at the top of `assets/Bosses/build_bosses.py` (everything above `build_croc`). It fuses overlapping primitives by voxel remesh and carves facets. Teeth, horns, spikes and brows are separate crisp hulls, and colours are vertex colours on a white part. One piece per Pet, no rig.
  - Eyes are Bloky's, scaled up evenly the way the bosses' are. They stick out about 0.07 x the scale in front of the face, so brows must reach in front of the eye and sit over its top inner corner, or they hide.
- **Replacements use the animal workflow** (`build_replacements.py`): Bloky's body and eyes copied from the Clownfish (Pufferfish, Anaconda) and the Elephant (Woolly Mammoth, plus its trunk, feet, nails, tail and tuft), and separate coloured parts.
  - Spikes are seated by ray-casting the body from outside and sinking the base until every base point is inside. `BVHTree.FromObject` is in object space, so don't add the object's location.
  - The Anaconda head is Bloky's body stretched (x 0.92, y 1.45, z 0.75; the user allowed it). Its eyes stay normal size.
- **User feedback applied:** Big Croc spikes stay spikes and point outward, with a full row of teeth. The Boulder Crab has no red eye frames. Every spike, tusk and tongue must be flush with the body.

## Size and ids
Boss Pets export at 0.8 studs per Blender unit; the UVs are rebuilt with `tile_studs = 2.5` so the studs match normal Pets. Replacements export at 2.

| Pet | Tris | Size (studs W x H x D) | Model | Icon |
|---|---|---|---|---|
| Big Croc | 568 | 3.9 x 3.4 x 6.8 | 99465099040069 | 119393575405327 |
| Boulder Crab | 432 | 4.6 x 3.7 x 5.3 | 140546696772822 | 95863499235356 |
| Frost Yeti | 556 | 5.5 x 4.6 x 3.7 | 125573914989730 | 74259957373431 |
| Pufferfish | 498 | 2.6 x 2.3 x 2.6 | 98155810906270 | 121349202813877 |
| Woolly Mammoth | 988 | 3.2 x 2.6 x 3.2 | 115680103637745 | 75556132992747 |
| Anaconda | 1628 | 4.6 x 2.4 x 5.6 | 133357554194526 | 133691402769930 |

Loaded as `Model_Pet_<Key>` in `ReplicatedStorage.Assets.Models.Pets` with `AssetRegistry` entries. Parts are Plastic with `Animal Stud`, eyes and pupils SmoothPlastic, `WoollyMammoth_Ice` and `Anaconda_Glow` Neon, and `Pufferfish_Mouth` SmoothPlastic. Boss Pet bodies are white and use vertex colours, so their icon specs carry `vertexColors: true`.

## Config
- Keys `Pufferfish`, `WoollyMammoth` and `Anaconda` took the old slots' rarity, $/s, geode weights and Index places. The Ocean zone enemy is now the Pufferfish.
- `PetKeyMigration` moves `Crab`, `Yeti` and `Alligator` (and the old `Drip` and `Starry`) straight to the new keys.
- The old `Model_Pet_Crab/Yeti/Alligator` models and registry entries were left in place.
- **Boss Pets** `BigCroc`, `BoulderCrab` and `FrostYeti` are Secret with `Exclusive = true` (can't be sold), and `IncomeRule = "BestTimes"` at 1.5x your best normal Pet (user, 2026-11-14).
  - The user added that only one can be placed: `BossPet = true`, which `PedestalService/Placement` enforces in `Place`, `EquipBest` and `Sanitize`.
## Boss Eggs (2026-11-14)
- The user chose to reuse zone eggs over new designs. Each egg is a zone egg's FBX with its vertex colours swapped for the boss palette, matched on exact source colours.
  - **Big Croc Egg** = Mud Egg: croc green body, dark green cap and stems, lime cattails.
  - **Boulder Crab Egg** = Barnacle Egg: grey body, red barnacles.
  - **Frost Yeti Egg** = Icicle Egg: pale blue body, navy band, white icicles.
- Files are `assets/Eggs/Boss<Key>/Boss<Key>.fbx`.
- Models are `Model_Egg_Boss<Key>` in `Assets.Models.Eggs`, same as the zone eggs (one white `Body`, Plastic, `Animal Stud`): BigCroc 103305253063098, BoulderCrab 90891235063813, FrostYeti 134252414321543. Icons: 100031289625570, 90970003159433, 96285128535692.
- **Config:** `GeodeConfig.Geodes.Boss<Key>` is added after the Lucky / Falling / second-look loop, so these eggs get none of those variants.
  - `BossEgg = true` keeps them out of `GeodeOrder.Sorted` (egg stands, admin list, `ForStrength`), but they still show in the hotbar egg stacks through `GeodeOrder.All`.
  - Each holds only its Boss Pet. Hatch time is 300 s, with `TabName` set to the boss's home zone (Swamp, Ocean, Snow) so that zone's skip-hatch product works.
  - The Boss Chest grants them through `GeodeService:GrantGeodes`.
- **Pufferfish Guardian sounds:** `SFX_Guardian_Pufferfish_Call` and `_Hurt` both point at the existing bubble instance (`SFX_Guardian_Crab_Hurt`), the user's pick.

Not playtested. Related: [[Animal Pets]], [[Boss Sheets]], [[Item Icons]]
