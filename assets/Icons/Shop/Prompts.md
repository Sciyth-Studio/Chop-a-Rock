# Robux shop icon prompts (ChatGPT)

The game's icons come from the **Free Icon Pack v3.1 (Basic)** by gvesster (`Downloads/Free Icon Pack v3.1 (Basic)`). `assets/Icons/Cannon/IconStyleSheet.png` is eight of them, so ChatGPT copies the pack's style. Every icon here must match it.

- **No baked outline.** The pack's "1st" icons have none. The shop draws its own black outline around every icon with eight `IconOutline` copies, so a baked outline would come out twice as thick.
- **Attach** `assets/Icons/Cannon/IconStyleSheet.png` to every prompt. Some prompts also say to attach a pack icon so the new one matches it.
- **One chat per icon**, so earlier icons don't bleed into the next.
- **Save** each result into `assets/Icons/Shop/` under the filename given. Claude trims, resizes and uploads them under the group.

Shared style block (already pasted into each prompt below):

```
Style to copy from the attached sheet:
- Chunky, toy-like 3D shapes in a three-quarter view from slightly above, drawn as flat vector art.
- Every surface is one flat colour. Side faces are a darker shade of the same colour. One or two crisp, hard-edged white highlight slivers sit on the top edges. No gradients, no texture, no noise.
- No outline, no drop shadow, no glow halo, no text, no background shapes.
- Bright, saturated colours, the same strength as the sheet.
- It must still read clearly when shrunk to 64 x 64 pixels: big simple shapes, few small details.
Output: one icon centred on a transparent background, square 1024 x 1024, filling about 85% of the frame. Only the object, nothing else.
```

## Do these now

### 1. LuckyGeode.png: Lucky Geode

```
Make one new game icon in exactly the same style as the icons in the attached sheet: a lucky geode cracked open.

The geode:
- A chunky round rock split open, seen in three-quarter view from slightly above, the top half tilted back so we look into it.
- The shell is warm grey-brown stone with a few flat facets, with a jagged crack line around the middle.
- The hollow inside is packed with crystals in rainbow colours: red, orange, yellow, green, blue and purple, each crystal one flat colour with a white highlight sliver, pointing inwards and up.
- Two or three small white four-point sparkles float just above the opening. Keep them simple and inside the frame.
- It must look clearly different from the single blue crystal cluster in the sheet: the round stone shell and the rainbow colours are the point.

Style to copy from the attached sheet:
- Chunky, toy-like 3D shapes in a three-quarter view from slightly above, drawn as flat vector art.
- Every surface is one flat colour. Side faces are a darker shade of the same colour. One or two crisp, hard-edged white highlight slivers sit on the top edges. No gradients, no texture, no noise.
- No outline, no drop shadow, no glow halo, no text, no background shapes.
- Bright, saturated colours, the same strength as the sheet.
- It must still read clearly when shrunk to 64 x 64 pixels: big simple shapes, few small details.
Output: one icon centred on a transparent background, square 1024 x 1024, filling about 85% of the frame. Only the object, nothing else.
```

### 2. Cash ladder (cash packs)

Five steps that grow with the pack. Step 2 is the green cash stack already in the sheet (the game's Money icon, `Currency/Cash/256px/Green Cash 1st 256px.png` in the pack), so it needs no prompt. Steps 1, 3, 4 and 5 must look like the same set as that stack: same green bills, same orange paper band.

Attach the sheet **and** `Downloads/Free Icon Pack v3.1 (Basic)/Currency/Cash/256px/Green Cash 1st 256px.png` to each.

#### Cash1.png: one bill

```
Make one new game icon in exactly the same style as the icons in the attached sheet: a single banknote.

It is one bill taken from the green cash stack in the attached images: the same green, the same paper pattern, no band. It is slightly curled, lying at an angle in three-quarter view, so it reads as a 3D object and not a flat rectangle. It is clearly the smallest amount of money in a set.

Style to copy from the attached sheet:
- Chunky, toy-like 3D shapes in a three-quarter view from slightly above, drawn as flat vector art.
- Every surface is one flat colour. Side faces are a darker shade of the same colour. One or two crisp, hard-edged white highlight slivers sit on the top edges. No gradients, no texture, no noise.
- No outline, no drop shadow, no glow halo, no text, no background shapes.
- Bright, saturated colours, the same strength as the sheet.
- It must still read clearly when shrunk to 64 x 64 pixels: big simple shapes, few small details.
Output: one icon centred on a transparent background, square 1024 x 1024, filling about 85% of the frame. Only the object, nothing else.
```

#### Cash3.png: a pile

```
Make one new game icon in exactly the same style as the icons in the attached sheet: a pile of cash.

Four or five of the banded green cash stacks from the attached images heaped into a small pyramid, a couple of them tilted, with two or three loose bills on the sides. Same green, same orange band. It should look clearly bigger and richer than one stack.

Style to copy from the attached sheet:
- Chunky, toy-like 3D shapes in a three-quarter view from slightly above, drawn as flat vector art.
- Every surface is one flat colour. Side faces are a darker shade of the same colour. One or two crisp, hard-edged white highlight slivers sit on the top edges. No gradients, no texture, no noise.
- No outline, no drop shadow, no glow halo, no text, no background shapes.
- Bright, saturated colours, the same strength as the sheet.
- It must still read clearly when shrunk to 64 x 64 pixels: big simple shapes, few small details.
Output: one icon centred on a transparent background, square 1024 x 1024, filling about 85% of the frame. Only the object, nothing else.
```

#### Cash4.png: a money bag

```
Make one new game icon in exactly the same style as the icons in the attached sheet: a big money sack.

A fat, round cloth sack in warm tan, tied at the top with an orange rope, a big green dollar sign on its front as a flat shape (no letters or other text). A couple of the banded green cash stacks from the attached images poke out of the opening and one leans against the bottom. Bigger and richer than a pile of cash.

Style to copy from the attached sheet:
- Chunky, toy-like 3D shapes in a three-quarter view from slightly above, drawn as flat vector art.
- Every surface is one flat colour. Side faces are a darker shade of the same colour. One or two crisp, hard-edged white highlight slivers sit on the top edges. No gradients, no texture, no noise.
- No outline, no drop shadow, no glow halo, no text, no background shapes.
- Bright, saturated colours, the same strength as the sheet.
- It must still read clearly when shrunk to 64 x 64 pixels: big simple shapes, few small details.
Output: one icon centred on a transparent background, square 1024 x 1024, filling about 85% of the frame. Only the object, nothing else.
```

#### Cash5.png: a treasure chest of cash (also "Welcome back / Claim x3")

Also attach `Downloads/Free Icon Pack v3.1 (Basic)/Item/Chest/256px/Chest 1st 256px.png`, so the chest matches the pack's own chest.

```
Make one new game icon in exactly the same style as the icons in the attached sheet: a treasure chest overflowing with cash.

Use the attached red-and-gold chest as the chest, with its lid flipped open. It is stuffed so full of the banded green cash stacks from the attached images that they spill over the front edge, with a few loose green bills and two or three gold coins. This is the biggest, richest step of a set of cash icons.

Style to copy from the attached sheet:
- Chunky, toy-like 3D shapes in a three-quarter view from slightly above, drawn as flat vector art.
- Every surface is one flat colour. Side faces are a darker shade of the same colour. One or two crisp, hard-edged white highlight slivers sit on the top edges. No gradients, no texture, no noise.
- No outline, no drop shadow, no glow halo, no text, no background shapes.
- Bright, saturated colours, the same strength as the sheet.
- It must still read clearly when shrunk to 64 x 64 pixels: big simple shapes, few small details.
Output: one icon centred on a transparent background, square 1024 x 1024, filling about 85% of the frame. Only the object, nothing else.
```

### 3. AutoOpen.png: Auto Open

The pack has an "Auto Open" icon (`Main/Rebirth and Auto Open/256px/Auto Open 1st 256px.png`), but it is the game's Rebirth arrows in green. Next to Rebirth it would read as "rebirth" again, so this one shows a geode.

```
Make one new game icon in exactly the same style as the icons in the attached sheet: an auto-opening geode.

A chunky round grey-brown stone geode, with a glowing crack across its front showing purple and blue crystals inside. Two thick curved arrows circle around it like a "repeat" symbol: one green, one white-blue, in the same chunky, faceted style as the red-and-white arrows in the sheet. The arrows wrap the geode without hiding the crack.

Style to copy from the attached sheet:
- Chunky, toy-like 3D shapes in a three-quarter view from slightly above, drawn as flat vector art.
- Every surface is one flat colour. Side faces are a darker shade of the same colour. One or two crisp, hard-edged white highlight slivers sit on the top edges. No gradients, no texture, no noise.
- No outline, no drop shadow, no glow halo, no text, no background shapes.
- Bright, saturated colours, the same strength as the sheet.
- It must still read clearly when shrunk to 64 x 64 pixels: big simple shapes, few small details.
Output: one icon centred on a transparent background, square 1024 x 1024, filling about 85% of the frame. Only the object, nothing else.
```

### 4. LuckyEgg.png: Lucky Egg (2026-11-05, replaces LuckyGeode.png)

Geodes became eggs, so the Lucky card, the starter pack tile, the gift picker and the offer rail need an egg. Attach the sheet only. Claude uploads it over `IconConfig.LuckyGeode` (the key keeps its old name).

```
Make one new game icon in exactly the same style as the icons in the attached sheet: a lucky golden egg.

The egg:
- One chunky egg standing upright, slightly wider at the bottom, seen in three-quarter view from slightly above.
- The shell is bright gold, with the side away from the light a darker gold, and one or two crisp white highlight slivers on the upper left of the shell.
- A big green four-leaf clover sits flat on the front of the shell like a badge, each leaf one flat green with a darker green edge on the lower side.
- A few small raised round bumps dot the shell, like toy building studs, in the same gold. Keep them few and simple.
- Two or three small white four-point sparkles float just beside the top of the egg. Keep them simple and inside the frame.
- It must not be cracked or open, and it must look clearly different from a plain coin or a trophy: the egg shape and the clover are the point.

Style to copy from the attached sheet:
- Chunky, toy-like 3D shapes in a three-quarter view from slightly above, drawn as flat vector art.
- Every surface is one flat colour. Side faces are a darker shade of the same colour. One or two crisp, hard-edged white highlight slivers sit on the top edges. No gradients, no texture, no noise.
- No outline, no drop shadow, no glow halo, no text, no background shapes.
- Bright, saturated colours, the same strength as the sheet.
- It must still read clearly when shrunk to 64 x 64 pixels: big simple shapes, few small details.
Output: one icon centred on a transparent background, square 1024 x 1024, filling about 85% of the frame. Only the object, nothing else.
```

## Animal mode icons (2026-11-22, Remove Eggs step 6)

Two new Robux products that borrow icons today: Double Animals uses the Pet icon (Bloky) and Lucky Chop uses the same clover as the 2x Luck pass. Same rules as above: one chat per icon, attach `assets/Icons/Cannon/IconStyleSheet.png`, save into this folder under the filename given.

### DoubleAnimals.png: Double Animals

Used on the Double Animals and Server Double Animals cards and their timer pills. Attach the sheet **and** `assets/Icons/Pet_Fox.png` and `assets/Icons/Pet_Bunny.png` (the first animals players find).

```
Make one new game icon in exactly the same style as the icons in the attached sheet: two animals popping out of one cracked rock.

The icon:
- A chunky grey stone rock in the lower half, split open down the middle by a jagged crack, the two halves leaning apart.
- Out of the gap, side by side, pop the heads and front paws of two cute blocky animals: the orange fox from the second attached image on the left and the white bunny from the third attached image on the right, both looking happy. Copy their colours and their chunky blocky shapes, simplified to fit the icon style.
- The point is "two animals from one rock", so both animals must be clearly visible and about the same size. No third animal.
- Two or three small white four-point sparkles just above them, inside the frame.

Style to copy from the attached sheet:
- Chunky, toy-like 3D shapes in a three-quarter view from slightly above, drawn as flat vector art.
- Every surface is one flat colour. Side faces are a darker shade of the same colour. One or two crisp, hard-edged white highlight slivers sit on the top edges. No gradients, no texture, no noise.
- No outline, no drop shadow, no glow halo, no text, no background shapes.
- Bright, saturated colours, the same strength as the sheet.
- It must still read clearly when shrunk to 64 x 64 pixels: big simple shapes, few small details.
Output: one icon centred on a transparent background, square 1024 x 1024, filling about 85% of the frame. Only the object, nothing else.
```

### LuckyChop.png: Lucky Chop

Used on the Lucky Chop shop card and as the pass's Roblox Store icon. It must not look like the plain clover of the 2x Luck pass. Attach the sheet **and** `assets/Icons/Luck/Clover.png` so the clover matches.

```
Make one new game icon in exactly the same style as the icons in the attached sheet: a lucky karate chop splitting a rock.

The icon:
- A chunky grey stone block, split cleanly in two by a straight diagonal cut, the two halves sliding slightly apart.
- Above the cut, a chunky cartoon hand in a karate-chop pose (flat open hand, fingers together, seen edge-on), skin-tone yellow like a toy figure's hand, coming down into the cut.
- In front of the rock, lower left, a big bright green four-leaf clover matching the second attached image, about a third of the icon's width, slightly overlapping the rock.
- One gold four-point star flash where the hand meets the cut, to show a perfect hit.

Style to copy from the attached sheet:
- Chunky, toy-like 3D shapes in a three-quarter view from slightly above, drawn as flat vector art.
- Every surface is one flat colour. Side faces are a darker shade of the same colour. One or two crisp, hard-edged white highlight slivers sit on the top edges. No gradients, no texture, no noise.
- No outline, no drop shadow, no glow halo, no text, no background shapes.
- Bright, saturated colours, the same strength as the sheet.
- It must still read clearly when shrunk to 64 x 64 pixels: big simple shapes, few small details.
Output: one icon centred on a transparent background, square 1024 x 1024, filling about 85% of the frame. Only the object, nothing else.
```

If the hand makes it too busy at 64 px, re-run it with: "Same icon, but leave out the hand: just the split rock, the star flash and the clover."

## Probably not needed

### Server badge

The pack's `Nature/Planet/256px/Green Planet 1st 256px.png` (a small Earth with clouds) already is a globe badge in the exact style. Claude can prepare and upload it like the others. Only run this if it reads badly as a small corner badge.

#### ServerBadge.png

```
Make one new game icon in exactly the same style as the icons in the attached sheet: a small "whole server" badge.

A chunky round globe: blue oceans, bright green continents as a few big simple shapes, and two small white puffy clouds. A thick gold ring goes around it like a badge rim. It will sit small in the corner of other icons, so keep it extremely simple and bold.

Style to copy from the attached sheet:
- Chunky, toy-like 3D shapes in a three-quarter view from slightly above, drawn as flat vector art.
- Every surface is one flat colour. Side faces are a darker shade of the same colour. One or two crisp, hard-edged white highlight slivers sit on the top edges. No gradients, no texture, no noise.
- No outline, no drop shadow, no glow halo, no text, no background shapes.
- Bright, saturated colours, the same strength as the sheet.
- It must still read clearly when shrunk to 64 x 64 pixels: big simple shapes, few small details.
Output: one icon centred on a transparent background, square 1024 x 1024, filling about 85% of the frame. Only the object, nothing else.
```

### Crown, gift, clock, backpack, skip

No prompt needed. They come from the same pack as the sheet, so they already match it exactly. They are in this folder as `Crown.png`, `Gift.png` (Red Gift), `Clock.png` (Golden Clock), `Backpack.png` (Golden Backpack) and `Skip.png`, the no-outline "1st" versions, converted to RGBA. 256 px is the pack's largest size. Upscaling would only blur them, and the shop shows icons at 150 px or less.

## Licence

The pack allows commercial use and editing within our own project. It does not allow reselling the icons or putting them in an asset pack (`Downloads/Free Icon Pack v3.1 (Basic)/License.txt`). Crediting @gvesster is optional.
