---
description: 2026-11-21 the Chop a Rock theme for the Claude desktop app, a top-down tile-mosaic Fox and boulder that gets chopped on each commit; lives in .claude/skills/chop-a-rock-theme and loads only in sessions of this project
type: reference
---
# Claude theme mod

A Claude Code mod (plugin of function hooks) that themes the Claude desktop and mobile apps for this project only. It's in `.claude/skills/chop-a-rock-theme/`; a plugin in the project's skills folder loads in every session opened here and nowhere else. `CLAUDE_CODE_PLUGIN_DIRS` can't do project-only, since it's read from user settings alone.

- **Colours** (`hooks/register.tsx`): dark mode uses the stud menu-panel greys (44,44,46 cards), light mode a pale baseplate grey. Accent is Geode-stand sky blue, then chop green, gold warning, pure red danger and Robux purple. The user said the greys don't need warming.
- **Backdrop** (`hooks/scene.ts`): remade 2026-11-21 in the style of the Dragon Hoard theme from the StealTreasureFromDragons project (16 px square tiles with mono glyphs like `$ % X : t S`, seen from above). A tiled meadow (bright grass in light mode, night green in dark) with shimmering grass tufts, flowers and pebbles; a blocky grey boulder with a moss cap and cracks; the Fox from above in its game colours (255,115,15 orange, white muzzle and tail tip, black ear tips and paws; see [[Fox Reference]]) facing the rock, wagging its tail. Both cast a tile shadow. The tiles come from shapes (rock polygon, fox ellipses, tail curve), so change those numbers to reshape them.
- **Placement**: the group sits at `translate(180px, 330px)` in the 1600x1000 drawing, left of centre, the same spot as the dragon. The old halftone sun pinned in px is gone.
- **Chop on commit**: a successful `git commit` run by any of Claude's shell tools sets `chopping` in `$.state` for 4.5 s; the cracks flash gold, the rock shakes, shards fly out in six directions, green `$` tiles rise and the Fox hops. Commits made outside Claude aren't seen.
- **Checks**: `claude plugin validate <folder>`; write state with `$.state.get/set` (the validator refuses passing `$` into `update()`); a types contract may export only types. To look at it without the app, import `scene()` with `node --experimental-strip-types` and screenshot the SVG with headless Edge (`msedge --headless=new --screenshot=...`); the browser pane can't screenshot local files.
- Not committed (shared repo); `.claude-plugin/types/` and `tsconfig.json` are engine-generated and git-ignored.
