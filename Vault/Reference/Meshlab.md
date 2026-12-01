---
description: MIT meshlab kit (zriptic/roclicks-skills) in tools/meshlab for code-built stud props; how to run, export and upload them on this machine, and the gotchas found (first used 2026-10-27 for the intro trees)
type: reference
---
# Meshlab

meshlab builds stud-style props as Luau code that writes an EditableMesh. Under Lune it writes an `.obj` file, and headless Blender renders it with Studio-like lighting. Source: `https://github.com/zriptic/roclicks-skills/tree/main/meshlab` (MIT). Copied to `tools/meshlab/` on 2026-10-27 (`out/` is git-ignored). The game's own models go in `tools/meshlab/models/`.

## Running it here
- Lune is installed globally through Aftman (0.11.1; the kit was written against 0.10.5 and the models still build). It isn't in `aftman.toml`.
- Run from `tools/`: `lune run meshlab/run ForestTree 3` writes `tools/meshlab/out/ForestTree_s3.obj`.
- Blender isn't on PATH: use `"/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"`. `render.py` works on 5.2.
- Pass Blender scripts **absolute** paths. With relative paths `render.py` prints "rendered" but no PNG ends up anywhere findable.

## Into Studio (the route used)
1. `blender -b -P tools/meshlab/tools/export_fbx.py -- <out.fbx> <a.obj> [b.obj ...]` packs several OBJs into one FBX, one object per OBJ, with vertex colours kept.
2. `.claude/skills/rock-model/scripts/upload_model.ps1 -Path <fbx> -Name "<Name With Spaces>"` uploads it to the group ([[Open Cloud Key]]).
   **Facing (fixed 2026-10-27):** the OBJ import must use `forward_axis="Z"` so the model's front (-Z) lands on Blender -Y, which the Roblox importer reads as -Z. With `NEGATIVE_Z` (render.py's axes) the intro car came into Roblox turned 180°. The OBJ importer puts the axis change on the object's rotation, not on the vertices, so measure in world space (`matrix_world`) when checking. Assets uploaded before the fix (trees `93515148251335`, car `91666183075378`) face +Z; the car was turned in Studio.
3. `InsertService:LoadAsset(id)` gives one MeshPart per seed at **1 OBJ unit = 1 stud**. No 2x scale here, unlike `rock_builder` exports.
4. MeshPart `Color` white (it multiplies the vertex colours), Plastic plus the stud variant. Studs line up with `Shapes.PITCH = 1.0`.

The kit's own Studio loaders (`StudioBuild`, `MeshDataLoader`) build EditableMeshes at runtime and add no studs. They aren't used here.

## Forest tree
`tools/meshlab/models/ForestTree.luau` is TreeBlob restyled for the intro set: bark (120, 70, 30), greens around (35-55, 150-175, 30-35) with a brighter patch, 8-10 wide, 6 courses of 1.3, a 5.5-7 trunk and about 1.4-1.6k triangles. Seeds 1-4 are asset `93515148251335` (FBX in `assets/Decor/ForestTree/`), with the loaded copy in `ServerStorage.ForestTree_Meshes`. Placed in the intro set 2026-10-27, see [[Intro Cutscene]].

## Intro car
`tools/meshlab/models/IntroCar.luau`, built from a ChatGPT six-view sheet ([[Intro Car Reference]]): the first reference + meshlab test, 2026-10-27. The sheet gave the parts list, colours and placement well. The curves (bubbly fenders, soft hood) became blocks and arches, because the kit only has boxes, lathes and lofts. About 5.9k triangles with `beginBake({ cell = 2.5 })`. The default 0.8-1.2 cell split faces finer and pushed the first pass to 7.5k. Asset `91666183075378`, FBX in `assets/Decor/IntroCar/`. To get one object named `Body`, export a copy of the OBJ named `Body.obj`.

**Studs on round parts look bad** (user, 2026-10-27, on the headlights): lathe/cylinder details get stud UVs that wrap the stud around small curved faces. `IntroCar` has a `plain(fn)` helper that points every UV of what `fn` builds at (0.03, 0.03), a flat spot of the stud tile, so lights, wheels, exhaust and the steering wheel come out plain in the render and under `2022 Stud` in Studio. Use it for any small round detail.

## Cash chest
`tools/meshlab/models/CashChest.luau` (2026-10-30), modelled from the `Cash5` shop icon (`assets/Icons/Shop/Cash5.png`) to replace the Free Gift box ([[Free Gift]]). Red body with gold corner posts, base band and top rim frame, lock plate, lid at 108° with gold edges and hasp, a dark-green cash bed under five layers of banded bundles (fixed-seed random), coins (`plain` lathes) and bills on the ground. 6.4 x 4.4 x 3.8 body, ~8.6 tall, ~2.5k triangles. Asset `117179658787849` ("Cash Chest"), FBX in `assets/Decor/CashChest/`.
Gotcha: a solid body box or a full-size rim slab caps the opening. The top rim must be four strips, and the solid body must stop under the cash bed.

## Zone eggs
2026-11-05, the user's call over Blender ([[Egg Lineups]]). `tools/meshlab/models/EggShell.luau` holds the shared faceted shell and helpers (`Cap`, `Disc`, `Turned`, `plain`), and each egg is `Egg<Look>.luau`. Keep to 800 triangles: `Disc` costs about 32 and a cap with 7 drips about 500.
- Drips as uneven cap columns came out as spikes and folded faces. Separate tapered pieces that flare into a plain cap read as drips.
- All 20 built 2026-11-05, 216-804 triangles. `VolcanoCrater` has a `Glow` part for Neon, so it exports as `Body` + `Glow`.
- **Rune egg (user, 2026-11-05):** "use actual runes", so `RuinsRune` is painted with all 24 Elder Futhark letters in three rows, Algiz on the front. Strokes are sized by the shell's circumference at each height so they don't stretch. A newly uploaded texture shows blank for a few seconds in Studio.
- **Imported pivot gotcha:** a part from `LoadAsset` keeps a rotated `PivotOffset` from the FBX, and `Model.WorldPivot` doesn't clear it once there's a `PrimaryPart`. The template looks upright but tips over on the first `PivotTo`. Set `part.PivotOffset = part.CFrame:Inverse() * CFrame.new()` and check a moved copy's `UpVector`.
- **Painted eggs (user, 2026-11-05):** raised details looked wrong, so the Ember's cracks, the Crater's jagged edge, the runes and the tiki face are body textures from `Egg.BuildPainted` (U around the shell, V up it). `tools/meshlab/tools/paint_eggs.py` paints them all into `assets/Eggs/<Look>/<Look>_body.png` (`blender -b -P`). Set as `TextureID` on a white part with no `MaterialVariant`, which would replace the texture. So **studs are baked in** (user: every egg has studs, like the Pillar egg): the `Animal Stud` tile every 0.5 studs, laid out per shell facet to match the plain eggs. Current textures: JungleTiki 106308747378978, VolcanoEmber 80821514966851, VolcanoCrater 99384015881545, RuinsRune 73782441570540. Painted parts don't glow; they're only bright colours. `MESHLAB_PAINT=<png>` previews a texture in `render.py`. Solid-colour parts such as the palm leaves use a row of the texture (`solid(fn, v)`), not vertex colours.
- `Egg.Stripe` follows the 12-sided shell only roughly, so a low strip sinks into it at the facet corners; about 0.13 height clears it.
- `run.luau` leaves old part OBJs in `out/<Name>/`, so a model that drops a part still exports the stale one. Delete it first.
- No Python on PATH on this machine: run helper scripts with `blender -b -P`.
- Faceted parts need `S:loft`; `S:lathe` shades smooth.
- Preview with `MESHLAB_NOSTUD=1`. `render.py`'s stud map shows one big square per cell, which isn't how `Animal Stud` looks.

## Zone decor
14 props in the JungleTree style ([[Decor In ForestTree Style]], [[Decor Lineups]]): `tools/meshlab/models/Decor*.luau`, seed 1, 240-2.1k triangles each. They are Pine, SnowPine, Bush, JungleBush, Stump, Mushroom, Cactus, PricklyPear, JungleTree, LeafPlant, Kelp, Coral, Starfish, SnowPile. `DecorSnowPine` and `DecorJungleBush` are wrappers that pass `opts` to `DecorPine` / `DecorBush`. All are in one `assets/Decor/ZoneDecor/ZoneDecor.fbx`, current asset `88340003908610` ("Zone Decor v3", 2026-10-28). Earlier uploads were v1 `101703227545289` (first pass), v2 `123819425751797` (contrast recolour), and the lone JungleTree `128488033006874`.

History (all 2026-10-28):
- Palms went into the jungle first. They were wrong: palms are beach trees and no zone is a beach. They were replaced by `DecorJungleTree` (buttress roots, three layered canopy pads, vines), which the user liked a lot.
- The user then had every prop restyled to match it: crossed-box courses in alternating shades, chunky banded trunks and stems, root fins on the pine and stump.
- Greens on green floors sit close to the floor colour (user): forest pine and bush near 39,70,45, and jungle tree, leaf plant and JungleBush near 50,130,40. Cactus, kelp and snow pine aren't on green floors.
- Coral tips step in twice in the branch's own pink. The user disliked both wider light-pink caps and a lighter tip colour.

**Zone decor 6-10 (2026-10-29):** 16 more meshes in the same style, from lineups C and D ([[Decor Lineups]]):
- Cattails, LilyPads, DeadTree, CharredTree, Acacia, GrassTuft, TermiteMound and SwampBush.
- Bamboo, BambooShoot, MossyStone, Vent, Pillar, StatueHead, RuneStone and AshPile.

How they're made:
- Wrappers pass `opts` to an existing model: CharredTree to `DecorDeadTree` (`charred`), BambooShoot to `DecorBamboo` (`shoot`), AshPile to `DecorSnowPile` (`ash`), and SwampBush to `DecorBush` (`leaf` and `patch` colours).
- Each is 170-1.9k triangles at seed 1.
- They're in `assets/Decor/ZoneDecor610/ZoneDecor610.fbx`, asset `89550547800266` ("Zone Decor 6-10 v3", after a colour pass against the zone floors; v1 `80448302229768`, v2 `120346108987631`). The OBJs were copied to plain names (`Cattails.obj`) before export, so the MeshParts load with template names.
- The `Vent` template carries a `SmokeAttachment` at its top, with a grey `Smoke` ParticleEmitter and an orange `LavaGlow` PointLight.

`DecorShowcase` has a plate for each new zone: Swamp, Savanna, Bamboo, Volcano, Ruins at z 0 / 34 / 68 / 102 / 136. Not placed in the zones yet. The contact sheet is `tools/meshlab/out/DecorSheet610.png`. **Colour pass (2026-10-29, user: "doublecheck the colors against the zones"):** each zone's props were placed on its real floor and terrace in Studio and captured. Fixes:
- Swamp: lily pads and cattail greens toned down near the floor (64, 98, 46), and the dead tree's bark muddied (100, 74, 50).
- Savanna: the acacia went dark olive (72, 102, 40), because it rendered neon lime. The grass tuft went amber (212, 152, 56); gold vanished into the gold floor, and cream did too.
- Bamboo: the moss went near the sage floor (126, 162, 80).
- Volcano: the vent (90, 85, 82) and charred tree (80, 74, 72) were lifted off the near-black floor. They had matched it exactly. Warm tints came out rusty pink, so these are near neutral. The ash went darker and warmer (100, 96, 94), because light grey read as snow under the blue ambient.
- Ruins: the pillar and statue went sandstone (222, 192, 132), since pale grey-beige matched the grey-green floor.

**Ruins props (2026-11-04):** `DecorArchway`, `DecorRuinedWall` and `DecorFallenColumn`, 364-520 triangles, approved from renders with no reference sheet. They use the Pillar's sandstone and moss. Now in "Zone Decor v4" (below); earlier uploads `108093359564035`, `118089555396904`, `78072844359013`. Templates `Archway`, `RuinedWall` and `FallenColumn` in `ReplicatedStorage.Assets.Models.Decor`. Moss on a stepped model has to read the real block tops, or it floats (`topAt` in `DecorRuinedWall`). Not added to `DecorShowcase`.

**Z-fighting gotcha (2026-11-04, user: "mad z fighting"):** overlapping boxes must not share a face plane. That includes the `cross` helper's `h + 0.02` trick, whose tops sit only 0.01 apart, and it shows badly on props scaled 10x. Fixed for every `Decor*` model in `Shapes:bevelBox`: `run.luau` sets `Shapes.stagger` for those models, so each box narrows by up to 0.3 and grows up to 0.18 at its top on a 7-step cycle (parts under 0.35 wide aren't narrowed, or vines turn choppy). Bottoms stay put. A bigger cycle with smaller steps scanned worse. All 32 in-use meshes are in asset `137566390322257` ("Zone Decor v4", FBX in `assets/Decor/ZoneDecorFixed/`), with old templates in `ServerStorage.DecorTemplatesBackup_BeforeV4`. Overlaps within 0.02 went from about 5,900 pairs to 569, not sorted into visible and hidden; Bamboo (108), SnowPine (48), Kelp (41) and LilyPads (38) have the most left. If flicker stays on one of those, fix that model by hand. Not added to Palm or RuneStone.

`Lighting` ColorCorrection Saturation 0.4 makes mid greens come out neon ([[Why The Game Looks Blue]]). Judge decor colours on the zone floor in Studio, not in the Blender renders.

The statue head took two tries: tipped 70° its face didn't read, so it now leans 38° and tilts 12° up, with a bigger brow and nose.

Swapping a restyle onto placed copies: record each copy's scale as old height / old template height, `ApplyMesh` the new mesh, set `Size = newTemplate.Size * scale`, reset `PivotOffset` to the bottom, `PivotTo` the old pivot, then re-check the terrace and floor edges (11 props needed nudging).

`Workspace.DecorShowcase` (EditorOnly, x -280) shows each zone's props on a plate in that zone's terrace colour. Templates are MeshParts in `ReplicatedStorage.Assets.Models.Decor` (the unused old Palm is still there), set to Color white, Plastic, `2022 Stud`, Anchored, with `PivotOffset` at the bottom centre. They're placed as `Workspace.Zones.<Zone>.Decor` and `FloorDecor` ([[Zone Line]]). `CollisionFidelity` can't be set from `execute_luau` (it stays Default).

Its AO bake darkens vertex colours by up to 25%. Leave it off for buildings ([[Flat Shading On Buildings]]).

- **Import pivot gotcha (2026-11-12, IceSpike):** a model built around a MeshPart from `InsertService:LoadAsset` can get a rotated `PivotOffset` from the import (here -90/0/180), so `PivotTo` lays it on its side even though the MeshPart's own CFrame looks upright. After loading, set the MeshPart's CFrame and then `PivotOffset = CFrame.new(0, -heightAboveGround, 0)` with no rotation, and check with a `PivotTo` placement, not just the part.
- **Crystals like the Diamond Rock spires:** six-sided loft rings `{-1.5, r}`, `{h*0.7, r}`, `{h, 0.03r}`, plain UVs, one flat colour per crystal (the user dropped white tips: "the blue tips should match the crystal they're attached to"). Base chunks: 5-segment lathe closed at the top (last ring radius 0) with a per-side `radiusFn` bump. A 6-segment lathe without the bumps reads as hex nuts.

Related: [[Keep Decor Simple]], [[Studs On Models By Default]], [[Tintable Mesh Textures]]

## Base plot
`tools/meshlab/models/BasePlot.luau` (2026-11-09) is the base plot as code, ported box for box from the Blender `plot_builder.py`, with 8 pen/floor lengths for [[Base Upgrades]]. It's flat, with no bake, and every piece is its own part. Seed 0 exports white meshes, every level suffixed `_L1`-`_L8`; seeds 1-8 preview one level. Asset `87595413069764`, see [[Bases]]. LoadAsset kept the OBJ origin, so the parts landed at plot-local positions with no offset. `render.py` has no top-down view, so a copy with a `high` direction (0.55, 0.9, 1.6) was used for previews. It needs `textures/` next to it.

## Boss Chest (2026-11-14)
`tools/meshlab/models/BossChest.luau`, Body + Lid parts. The first version z-fought badly and was solid: posts, the base band and the lid parts shared outer face planes. **Rule for trimmed boxes:** give every overlapping piece its own outset (differences of 0.04 or more), narrow stacked straps a little each step so their sides never line up, and hide bottoms and tops inside a neighbour rather than leaving them flush. A chest that opens needs real walls and a floor, not a solid block with a dark slab on top. A helper `span(builder, x0, x1, y0, y1, z0, z1, color)` (min/max per axis) makes the outsets easy to read. See [[World Bosses]].

## Boss Arena props (2026-11-11)
Eight models from `assets/Arena/LineupA/B.webp`, see [[Boss Arena]]: built big at world size need **no `beginBake`** (the AO bake splits faces into cells, so a 70-stud tower hit 20.7k triangles; without it 1.7k). `render.py` has a `top` view now (direction 0.02, 0.35, 1.0) for flat props like the hand emblem. A crossed-box disc needs about 12 rotated boxes (`ArenaParts` `kit.disc`) or its edge zigzags; four boxes read as a star at 40 studs.
