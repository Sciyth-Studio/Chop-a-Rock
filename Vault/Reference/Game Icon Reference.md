---
description: 2026-10-31 icon and thumbnail layout references; over-the-shoulder Bacon Hair icon, the plain baseplate + sky background the user loved, and the 1 vs 999,999 split thumbnail
type: reference
---
The user's game icon prompt is `assets/Icons/GameIcon/GameIconPrompt.md`, adapted from their thumbnail prompt. The icon shows the chop and aims to show progression. The Bacon Hair is the hero ([[Bacon Hair In Marketing Art]]).

![[Icon Reference Over Shoulder.png]]
Take the **structure**: the Bacon Hair seen from behind in the bottom-left, large and cropped, winding up to destroy a big target that fills the right side. Floating debris and a target crosshair. Leave out the alien enemy, the purple space background and the sword.

![[Icon Reference Level Gap.png]]
Take the **background**: a plain green studded baseplate and a blue sky. The big size gap between a small start and a huge end is how it sells progression. Leave out the muscle man and the LVL text.

## Background that worked
The user called the icon's background perfect: a great sky and floor, and nothing else behind. The wording that produced it was "The ground is a flat green studded baseplate and the sky is a plain bright blue, like a fresh Roblox baseplate", along with the rule "Background is one simple cue … No scenery, no props, no crowds." Reuse that wording for every icon and thumbnail. The thumbnail prompt's BACKGROUND section is built from it.

## Thumbnail
The thumbnail prompt is `assets/Icons/GameThumbnail/GameThumbnailPrompt.md` (2026-10-31). It is a split-screen "1" vs "999,999": a small plain rock on the left, and on the right a black-purple electric slash cutting a giant obsidian boulder. No character: the contrast between the two rocks is the point.

![[Thumbnail Reference 1 vs 999999.webp]]
Take the **structure**: a diagonal white split line, the weak version small on a green baseplate under a blue sky on the left, the maxed version huge and being sliced on the right with a purple baseplate and a sunset sky, and the numbers in the top corners. Leave out the training dummy and the sword.

## Background plate
The standalone baseplate + sky prompt (no subjects, for use as an image-gen reference) is `assets/Icons/Background/BaseplateBackgroundPrompt.md` (2026-11-15). It has a purple + sunset variant for the maxed side of split thumbnails, with the same camera and horizon height.

Gotcha (2026-11-15): "low round studs" gets you big round LEGO studs with gaps between them. Describe Roblox studs as tiny, shallow, rounded SQUARES packed edge to edge (lighter top-left edge, darker bottom-right edge) and say "NOT LEGO". The first run also had only 3 clouds; ask for about 10 to 14 clouds of mixed sizes.
The accepted plate is `assets/Icons/Background/BaseplateBackground.webp` (2026-11-15, second run): square studs and about 15 clouds. Attach it as the background reference for future icons and thumbnails.

## Idea patterns (roclicks.gg, 2026-11-15)
https://roclicks.gg/resources/thumbnails/idea-patterns lists 30 thumbnail patterns in six groups: progression, contrast/versus, scale, reward/rarity, threat, character/humour. Its rules for picking a set:
- Round 1 covers at least one progression, versus, scale, reward and threat idea.
- Every idea shows a real mechanic; promising things the game lacks gets demoted and players leave.
- Titles are 4 words or fewer.
- No two ideas share a camera and palette, because round 1 tests directions, not variations.
- Round 2 only spins variations off the round-1 winner.
Pattern tips: a collection grid needs one gold hero in the centre; giants need "COLOSSAL, 50x taller"; use one arrow at most; price tags stay smaller than the title.
Round 1 ideas: `assets/Icons/GameThumbnail/ThumbnailIdeas.md`.

## Title logo
The title logo prompt is `assets/Icons/Logo/LogoPrompt.md` (2026-12-01, for the loading screen title, then thumbnails and the store page). The user wants it in the style of the in-game UI icons ([[Game Icon Pack]]), not the game icon, which they may replace. It attaches the style sheet `assets/Icons/Cannon/IconStyleSheet.png` and `Pet_Fox.png`: chunky rounded 3D letters with flat colour shading, white highlight slivers and no outline, "Chop Rocks" in the arm's yellow-orange over "For Animals" in the cash green, the "o" in "Rocks" a flat-style cracked grey rock, the Fox peeking over "Animals", Title Case. The black outline is baked in afterwards with `tools/icons/bake_outline.py`, like every UI icon.

Accepted 2026-12-01 (first run, user: "looks pretty good"): ChatGPT returned it on a transparent background with alpha just under 255, so `tools/loading/logo_cutout.py` uses the icon clean-up ramp (alpha 150-230, islands under 400 px dropped), crops, scales to 1024 wide and bakes a 12 px black outline. Raw `assets/Icons/Logo/Logo_Raw.webp`, final `Logo.png` (1024x453), uploaded as `rbxassetid://78928082633694` and used on the loading screen.

## "For Animals" icons (2026-12-01)
The user is replacing the game icon to show the loop like the top "For Animals" games. Their icons are in `assets/Icons/GameIcon/Inspiration/` (Shoot Arrows For Animals, Throw Food For Animals, Snipe For Animals). What they share:
- **The animal is the hero:** huge, close to the camera, filling the right and upper part of the square and running off the edge, with a big comic reaction (wide eyes, mouth wide open). Blocky, stud-textured creatures, very saturated.
- **The verb comes in from the left:** one big, bright, instantly readable object (arrow, steak, rifle) with a few bold white speed lines behind it, pointing at the animal. No avatar, or only a cropped one.
- **Background:** a green studded baseplate and a blue sky at a low horizon (one has snow instead). Nothing else.
- **No text.**

Our translation (request at the end of `GameIconPrompt.md`): the verb is the solid yellow, dark-outlined chop slash from the squint-proof thumbnail (it survives blurring), hitting a light-grey rock at the bottom centre; the Nine-Tailed Fox bursts up out of the crack as the hero with a rainbow rarity outline; no Bacon Hair. Not run yet.
- **v1** (`assets/Icons/GameIcon/Results/ForAnimals_v1.webp`): the yellow slash plus speed lines from the left made it confusing; the Fox floated beside the rock instead of coming out of it. The user: focus on the rock breaking and the Pet coming out, the slash isn't helping.
- **v2 accepted** (`Results/ForAnimals_v2.webp` + `_prompt.txt`, user: "looks nice"; 512 px upload copy `GameIcon_ForAnimals.png`): two subjects only, a big grey rock filling the bottom half and bursting open like a hatching egg with golden light from the crack, the Nine-Tailed Fox rising out of the crack with its legs still inside and paws up, rainbow outline. No slash, no person, no layout reference. Template: `ForAnimalsIconPrompt.txt` (one self-contained prompt; the user wants a single prompt, not base + request). It replaces the over-the-shoulder Bacon Hair icon.

