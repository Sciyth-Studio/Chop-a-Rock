---
description: 2026-11-15 the user's Bacon Hair renders and the combined reference sheet to attach with the baseplate plate for consistent avatars in icons and thumbnails
type: reference
---
# Bacon Hair Sheet

The user's eight Bacon Hair renders are in `assets/Icons/BaconHair/Renders/` (BaconHair_01 to _08). `assets/Icons/BaconHair/BaconHairSheet.png` (2100x1640, white) combines six of them: front, three-quarter, back, cheering jump, and two smirk-face poses. It's rebuilt by a short Pillow script: trim each render, fit it to a 700x820 cell, 3x2 grid.

Attach it together with `assets/Icons/Background/BaseplateBackground.webp` ([[Game Icon Reference]]) so the Bacon Hair looks the same every time ([[Bacon Hair In Marketing Art]]).

Left out of the sheet:
- _06: flat cartoon render with a thick outline and orange hair, a different style.
- _07: over-sharpened, painterly, with no face.

What the renders show: an open black jacket over a blue motorcycle T-shirt, dark green jeans, and white sneakers with black sides. The arms end in rounded C-shaped Roblox hands. Since 2026-11-15, `GameThumbnailPrompt.md` describes him from this sheet (it used to say plain black hoodie and no hands). `GameIconPrompt.md` still has the old wording; it made the approved icon, so it was left alone.


## Face sheet
The user's eight cartoon faces (mostly high-energy) are in `assets/Icons/BaconHair/Faces/` (Face_01 to _08). `assets/Icons/BaconHair/FaceSheet.png` (1680x1040) shows them in a 4x2 grid with grey numbers. Thumbnail requests pick a face by number, and the prompt prints it flat on his head in place of the Roblox smile.

| # | Expression |
|---|---|
| 1 | excited yell, small dot eyes, huge open mouth with tongue |
| 2 | evil, scheming grin, angled eyes |
| 3 | shocked scream, big round eyes |
| 4 | stunned, eyes looking different ways, mouth open |
| 5 | about to cry, tears, wobbly mouth |
| 6 | angry shout, frowning brows |
| 7 | furious, gritted teeth |
| 8 | terrified gasp, shaking eyes |

Attach for an avatar thumbnail: BaconHairSheet, one face from Faces/, BaseplateBackground, and for a chop `ChopPose/ChopPoseSheet.webp` (2026-11-15: three panels, wind-up, impact and follow-through; the face on it is wrong and ignored, and panel 1 has the cleanest blade hand).

## First pipeline test (2026-11-15)
The golden rock reaction (idea 6, face 3) worked first try: `assets/Icons/GameThumbnail/Results/06_GoldenRock_v1.webp`. The inputs were the four parts in `assets/Icons/GameThumbnail/Pack/`: the character sheet, the face sheet, the baseplate plate, and the rules plus request pasted as one message (`Test_GoldenRock.txt`). The outfit, C-shaped hands, face decal and square studs all matched. The golden rock came out faceted, which actually matches the game's boulders ([[Boulder Reference]]). The user doesn't mind exactly how rocks look in thumbnails (the game icon's rock isn't on-model either), so no rock reference is attached. What matters is that the rock, egg and animal read as separate objects. The user thinks the bottleneck is now ideas, not the pipeline, and is collecting thumbnails from successful simulators for inspiration.
