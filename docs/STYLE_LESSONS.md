# Lessons and how-to for everybody who draws this game

Read this fully, then the parts of `docs/STYLE_PLAN.md` about your subjects (section 2 "The look" is binding). Add what you learn at the end, under "Lessons", one line each, in your own branch.

## Hard rules

- Work only inside your own worktree. Never touch the old game folder (reading is fine; `star-pirates-test/` there is the approved look).
- Never open a game window on this PC. Godot only with `--headless`. Pictures of the game come only from `tools/capture/sandbox.sh`. Never stop or terminate the sandbox machine: others are using it.
- No downloads, installs, uploads, pushes or publishing. Nothing copied from other works: no straw hats, ninja headbands, laser swords, known names or symbols.
- No rule, balance, layout, collision or id change. Ids, file names and save keys stay. German texts are changed by the orchestrator later, not by you.
- Collision sizes, contact range and hit areas stay; the drawing fits them.
- Project rule: no comments in `.gd`, `.gdshader` and `.sh` code (`tools/check_no_comments.sh`); drawings in `tools/draw` may have them.
- Do not delete files of the old look; the orchestrator cleans up at the end. Delete only what you created.
- Commit often in your branch. Never switch branches, stash or reset.
- If the same check fails three times in different ways, write it down, go on with the next subject and report it.

## Every shell

```bash
cd "<your worktree>" && . tools/draw/env.sh
```
The shell tool forgets folder and variables between calls. Keep commands under 2 minutes or run them in the background. The PC has 12 cores for eight workers, so do not raise `DRAW_JOBS`.

## From drawing to game

1. Write `tools/draw/subjects/<id>.js`. Read `rig.js` (functions `creature, prop, shot, flat, cover, tile, block, picture`), `brush.js` (pens) and the samples: `mage.js` (hero), `skeleton.js`, `goblin.js`, `zombie.js` (robots from `kits/bot.js`), `oak.js`, `boulder.js`, `thicket.js`, `forest_ground.js`. Shared parts go in `tools/draw/kits/<your area>.js`, with names nobody else uses (all kits are loaded for every subject).
2. `tools/draw/make.sh <ids>` draws, imports and builds `assets/drawn/<group>/<id>.webp/.json/.res`. Act on `CUT OFF` and `TOO BIG`.
3. Look at the `.webp` with the Read tool. Look critically: would a person believe an illustrator drew it?
4. `tools/draw/use.sh <scene> <old model> <group>/<id>` switches a scene. Remove any scale on the body node. For enemies and bosses then run `"$GODOT" --headless --path . -s res://tools/raise_bars.gd`.
5. `tools/capture/sandbox.sh "$(pwd -W)" "res://tools/capture/capture_run.tscn --fixed-fps 30 -- map=<map> at=-3,-2 calm crowd" "$LOOK/<name>" 1600x720`, then look at the picture. Read `capture_run.gd` for all shots (boss, strike, effects, hero, preview, traps, ...).
6. `bash tools/run_tests.sh` before you report. `test_drawn` checks drawn meshes. A check about 3D models (triangles, baked maps) may be skipped for drawn ones; a check about rules or fairness must stay.

## How it works

- A drawn thing is an ordinary `Mesh` (`.res`) that faces the camera in its shader; its node needs no script. The root is the foot point. Turning the node only mirrors the picture.
- Creature clips: `walk` (8 frames) is required. Bosses also need `blow`, `charge`, `cast`, 4 frames each: 1 wind-up starts, 2 wind-up held (this is what the player must recognise), 3 the blow, 4 recover. Heroes: `stand, walk, swing, dash, back_stand, back_walk`.
- Robots in the samples look to the left, so they say `faces:'left'`. Draw everything right or left, but say which.
- Sizes in metres come from `upm` (drawing units per metre). Heroes 2.5–2.6 m with hat, normal enemies 1.5–1.8, elites 2.4, mini-bosses 3.4, bosses 4.5. Body without arms, weapons and wings at most 1.3 m wide (normal) or 3.0 m (boss), otherwise it touches without hurting.
- Pixels per metre: heroes 90, creatures 72, scenery 64. No sheet above 2048.
- Props pick variant and mirror from their place in the world. Long things (walls, hedges, logs, bridges) use `block` in exactly the collision size.
- Ground: `drawn_ground.gdshader` with two seamless tiles; copy `drawn_ground_forest.tres`. `as_paths` draws ways, otherwise patches.
- Every map needs `tonemap_mode = 0` and `shadow_enabled = false`, otherwise colours turn dull.

## Lessons

- Large patches with an outline look like a sea map. Keep the ground calm: two close tones and narrow ways; the figures carry the contrast.
- Ground tiles in two strongly different hues fight with the figures. Stay within one family.
- Grass below 1.5 m wide clumps turns to dust on a phone. Few and bigger.
- A figure taller than about 1.8 m in a crowd hides its neighbours. Check the crowd shot.
- Cut feet are the most common error: leave 50 units below the foot point.
- Tangled ropes with tiny detail turn to noise at game size. Few, thick shapes with clear outlines. `thicket.js` still has this fault.
- Body outlines need about 5 to 6 units at 155 units per metre to be visible.
- `kits/forest.js` has helpers for everybody: `foAt` (draw a part around its own joint), `foLimb`, `foWalk`/`foStep` (walking poses), `foBoot`, `foEye`, `foRope`, `foPole`. Draw each part in its own coordinates; posing is then only a table of hands, feet and angles.
- Line weight is the same for all creatures when `lw` is about `upm / 115`.
- Edges are cut at half opacity, so a wide `glow` outside a body becomes a hard coloured blob. Show magic with coloured parts and small stars; keep the blur of eyes below their radius.
- Bosses with 20 frames fit into 2048 with `ppm: 66`. Without weapons a cell of 5 columns may be 407 pixels wide.
- Two enemies from the same kit need a different top and a different weapon size, otherwise they look the same in the crowd.
- Something carried over the shoulder vanishes behind a hood or hat. Held upright beside the body it reads at once.
- `scrap('rubble_<map>', ...)` makes flying pieces for `rubble_mesh` of a breakable (every frame is another piece, `drawn_scrap.gdshader`).
- In `capture_run` the crowd stands still, so all enemies look to the right there. In the game they turn.
- The boss stands partly behind his health bar in `boss` and `strike`; `attack=<kind> blow` shows him closer and frame by frame.
- `mdPath(points)` in `kits/desert.js` turns a few points into a smooth shape (third value = sharp corner); with `mdTube`, `mdLeg`, `mdStep`, `mdGallop`, `mdFlame` a whole creature takes about 30 lines.
- In `cover`, `count / versions` must be at least 1, otherwise that item never appears.
- Small things on the ground must have no ink line: with one they look like things to pick up.
- Big flat decals (bridge, river bank, trap plate) need `sorting_offset = -50` or lower, otherwise they cover shadows and danger zones. Ground covers show through them unless an opaque plane lies just below.
- Dark round dots on yellow look like cheese. Lava needs large, angular plates that overlap.
- Things that rise out of the ground (`gear_tooth`): several small props in a ring under one moving node, not one picture of the whole ring.
- Start tubes and trunks above the foot point and cover their end with a heap, otherwise the round end peeks out below.
- `tools/raise_bars.gd` also rewrites scenes of other areas; restore those before you commit.
- Chrome draws in about 8 seconds with `draw.sh`; use `make.sh` only when the sheet is right.
- Ground covers were painted over danger zones. `tools/build_drawn.gd` now gives them `render_priority = -1`; covers built before that must be built again (`build_drawn.gd -- <cover ids>`).
- (ice, swamp) Never name a top-level constant `R`, `S`, `Q` or `INK` in a subject file: they belong to the brush and the page then draws nothing.
- (ice, swamp) Helpers anyone may use in `kits/ice.js`: `fhBlob(points)` soft outline, `fhShag` ragged fur or moss, `fhTube` even pipe, rope or arm, `fhGait` + `fhLeg` walking legs, `fhEye`, `fhTeeth`, `fhRivets`, `fhSkyHole`, `fhSoft` (line without ink for things nobody can hit). In `kits/swamp.js`: `swMoss`, `swRag`, `swBottle`, `swNozzle`.
- (ice, swamp) Enemies of one level need different main colours, not only different shapes: four navy figures merged into one crowd until the yeti became ginger and the lantern pink.
- (ice, swamp) A blob from only four points looks square. Use seven or more for bubbles and boils.
- (ice, swamp) Closed shapes through `wob` have a small notch at their first point. On very large things (pools) use `sample` alone.
- (ice, swamp) Round obstacles of 1.45 m radius reach about 1.1 m below the foot point in the picture. Draw the base around the foot point, otherwise you bump into nothing.
- (ice, swamp) Boss sheets with 20 pictures need `ppm:64` and at most 7 m x 6 m per picture, otherwise TOO BIG.
- (ice, swamp) The first import in the sandbox can stop after 240 s when all workers start together. Run the same command again, it continues.
- (ice, swamp) `raise_bars.gd` also changes enemies of other levels. Take those files back before you commit.
- (ice, swamp) Pools use `drawn_pool.gdshader` with a picture from `put('pools/<id>')`, own snow and motes `drawn_flake.gdshader`. Both keep `render_priority = -2` or none, so danger zones stay on top.

## Flat pictures: icons, menus, rooms, town

- Names of helper functions in `tools/draw/kits/` are global. Give them a prefix (`ic`, `sc`, `tw`) and never declare a `const` with the name of a rig function (`block`, `line`, `at`): the whole subject then fails with "already declared".
- Hero and pet portraits are not drawn a second time: `icons_heroes.js` runs the code of the figures and cuts out the head. Redraw it with `tools/draw/draw.sh icons_heroes` whenever a figure changes.
- Brush marks on cloth and wood behind text must be few and weak (alpha up to 0.13). Stronger marks look like scratches once a nine-patch stretches them.
- Rooms: details belong to the edges and the top. Cards cover the middle, so it stays a calm wall.
- The masks of town and city come from the same drawing as the picture (`scMask`), without the shadows on the ground. Change a building and its mask follows.
- `city.js` warns with `CUT` when a building leaves its area. A warning about a shadow of a few pixels is harmless, one about a wall is not.
- Smoke points in `data/city/*.tres` and `main_menu.tscn` are fixed: draw the mouth of a chimney exactly there.
- `tools/capture/capture_menus.tscn` shows every menu, the HUD and the end screens with a filled save: `tools/capture/sandbox.sh <project> "res://tools/capture/capture_menus.tscn --fixed-fps 30 -- sizes town heroes" <folder>`. Without names it draws all, without `sizes` only 1600x720. Take at most four pages per call with `sizes`, the sandbox stops after 110 seconds.
- The words STAR PIRATES are painted into `assets/menu/splash.png` and `assets/menu/title.webp` (`brand.js`).
- The boss bar is thin and slightly see-through on purpose, so that heads stay visible. Its frame is scaled by `pixels_per_unit` in `hud_theme.tres`; keep `border` and `overhang` in the same ratio.
- `brand.js` writes the two SVG files to `assets/brand_*.svg`; move them to `icon.svg` and `assets/ui/gear.svg` afterwards.
- Heroes: copy the pattern of `subjects/knight.js`; `kits/hero.js` has the poses, arms, legs, gear and back view. A hero file only says how the clothes, head, hat and weapon look.
- `tools/draw/overview.sh <png> bare|gear <ids>` lays all layers over each other for every frame and shows black shapes at phone size. Look at it before the game picture: gaps under hats and hidden weapons show at once.
- A glow outside the outline is cut off hard in the game (cut-out edges). Glow only inside an outlined shape; for shining things use a light colour with a strong outline.
- The shoulder is the centre of every blow: if the weapon ends near the feet, the picture is cut. Keep the weapon tip less than 60 units below the foot point.
- A straight cloth edge below the eyes reads as a grinning mouth. Give masks a different colour than the skin and lines that run down, not across.
- In perl or sed scripts for drawings, `$1` and `${...}` inside double quotes are eaten by the shell. Put such edits in a file.
- Layers of one figure (hat, gear) are only 4 mm apart in depth. They all need exactly the same upright plane; `place_upright` takes it from the camera direction, not from the direction to the figure.
- Colours handed to a drawn shader through vertices must be `srgb_to_linear()`, otherwise they look washed out.
- Figures look around by themselves when their node turns (`creature_body.gd`), also without `walk()` or `stand_still()`.
- `capture_run` shots for figures: `heroes` (all poses and gear), `wardrobe:<hero>` (all sets and rarities), `companions`, `preview:<hero>` with `rarity=legendary set=guardian` before it.
- The hero preview is 2.7 m wide. In the stand pose nothing may reach further than 1.35 m to the side.
- Dark figures on dark ground need a pale torn-paper edge: wrap the whole figure in `rimmed(g, width, colour, f)` from `kits/shadow.js`. They stay readable even under the darkness of the shadow realm.
- `kits/mine.js` has general parts: `pipe` (tube with even ink), `drill`, `shard` (crystal), `rock`, `lampEye`, `keg`, `skyHole` (hole in the ground with sky below), `lampPool` (painted lamp light).
- Random details inside a shape must use `qq()`/`Q()` (still in all frames). `rr()` changes with every living line and makes stars and spots flicker.
- Bosses whose cell is wider than 512 pixels do not fit 20 frames into 2048: use `ppm:62` and keep lunges from reaching far to one side (small `bx`).
- Blurred light (`shadowBlur`) is cut off at half transparency on creatures and props. Draw flames and lights as solid shapes.
- Two `flat` pictures on top of each other need `sorting_offset` on the upper node, otherwise the larger one covers it.
- Block sides must paint beyond their left and right edge, otherwise light gaps show at the corners.
- Variants made with `DEF` do not move parts that are drawn with `translate`; use `g.transform` for whole figures.
- The sandbox needs more than 4 minutes for its first import of a worktree; the first capture may come back empty. Just run it again.

### Effects, pickups, danger zones

- Shots: draw them flying to the right; `drawn_shot` turns them and mirrors them when they fly left. The foot may lie outside the picture, then two pictures can share one root and never shift against each other (chest and lid, gate and whirl). `layer: -1.5` puts a shot behind a prop.
- Player magic: wrap the drawing in `fxRim(g, [[CY, 5]], f)`; ultra weapons get a second gold rim.
- Effects that scripts colour are painted in key colours (red = colour, black = shade, green = accent, blue = ink) and decoded by `brush_mask.gdshaderinc`. One picture serves every colour.
- Ground light in warm orange looks like a danger zone. Keep lamps pale yellow, small and without a rim.
- Equal circles in a row look like a string of beads. Mix large and small ones and let them overlap by half.
- In a shared shader include a local variable must not have the name of a uniform of the file that includes it: the game then fails only on the graphics card, the headless tests stay green. Always look for `ERROR` in the output of a capture.
- Varyings cannot be set in helper functions; return the value and assign it in `vertex()`.
- Many short effects at once: one MultiMesh (`death_puffs.gd`) is one draw.
- `tools/capture/capture_effects.tscn` with `blasts waves things ultras candles` shows each effect frame by frame on any map.
- A test scene run by hand needs `--quit-after 300`, otherwise it never ends.
