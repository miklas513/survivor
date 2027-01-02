> **Star Pirates copy:** the sculpted 3D look described here (recipes, baking, `tools/sculpt`, `assets/models`) is gone. Everything visible is drawn, see `docs/STYLE_LESSONS.md`. Rules about sizes, collision, fairness and layouts still hold. The old files are at the git tag `before-cleanup`.

# How to give a map the dark medieval look

For whoever does the next map. Goal: grim, detailed, medieval dark fantasy that reads on a phone. Never cute, never empty, never a flat colour.
Technical contract: `docs/CONTRACTS.md`, "Sculpted models". Finished examples: Cursed Forest, Haunted Castle, Shadow Realm, Forgotten Mine, Frozen Lands, Poison Swamp, Desert Tombs, Inferno.

## Rules that never bend

- No gameplay change: collision shapes, footprints, speeds, reach, damage, spawn and timing stay exactly the same.
- One draw call per creature plus its shadow. One light with shadow. No new lights per object, glow is painted.
- Never open a game window on the owner's PC. Render only in the sandbox VM. Headless runs are fine.
- Never touch the real save: `look.sh` and the capture scenes use their own data folder.
- No comments in code. Every new file needs its `.uid` or `.import` committed. Delete `out/` before you commit.

## Order of work

1. Read the map scene, `data/maps/<map>.tres`, `data/enemies/<map>/`, the boss and the old recipes in `tools/models/`. Write down size, height and colours.
2. Take the BEFORE pictures (same `at`, same shots, keep them).
3. Give every enemy one clear silhouette and one colour before you build anything (table below).
4. Build all bodies, bake as `draft`, look at one line-up. Fix shapes. Then bake in full quality.
5. Ground sheets, then walls and scenery, then cover, then light and fog. Look at the ground without creatures first.
6. At least four rounds in the real game view: calm, crowd, miniboss, boss, effects, hero behind a wall.
7. Tests, `docs/CONTRACTS.md`, `docs/ROADMAP.md`, this guide, full suite, local commit.

## Commands

`tools/capture/look.sh` wraps everything. `RENDER` is the script that renders a scene in the sandbox VM
(`<project> <scene> <output folder> <size>`), `SHOTS` is a folder outside the project.

| Command | What it does |
|---|---|
| `look.sh mesh <names>` | recipe to mesh, about 10 to 30 s each, three at once |
| `look.sh draft <names>` / `bake <names>` | paints the pictures, imports them, puts the material on the mesh |
| `look.sh dress <names>` | only writes the material again (after changing `get_look()`) |
| `look.sh sheets <folder> <sheets>` | ground and wall pictures to `assets/materials/<folder>/` |
| `look.sh stone` | walls and floor cover from `stone_builder.gd` |
| `look.sh run <folder> map=<id> at=<x,z> attack=<kind> <shots>` | game pictures; shot `name` or `name:hero` |
| `look.sh line file=<name> floor=<material> gap=2.6 size=1.3 turns=20,200 <subjects>` | line-up of enemies, bosses, scenery; heroes as `knight:dragon_slayer:epic` |

- Hazard shots: `traps` (second and third nearest spike trap in warning and out; put `at` near three traps), `storm` (full sandstorm over a boss attack).
- Shots: `calm`, `crowd` (64 enemies), `miniboss`, `boss`, `strike` (blow lands), `rage` (rune ring after the rage), `effects` (weapons, flash, bars), `hero`, `scenery` (low camera), `preview`;
  `rubble` (breaks what stands within 9 m of `at`), `rift` (put `at` on a rift). For all maps: `goals` (portal, shrine, chest, crystals, loot; `open=1`, `shrine=power`), `strokes` (weapon effects), `marks` (pets, blasts, ultra shots), `lunge` (boss poses: rest, then wind-up, strike and settling of each kind), `blow` (14 frames of a real `attack=<kind>`).
- Each `run` prints `STAT`: triangles, draw calls and texture memory. Write them down each round.
- Bake at most about ten subjects per call, the sandbox stops after 90 s. Anything over two minutes belongs in the background.
- `godot --headless --path . --check-only --script <file>` finds typing errors before a slow render does.

## What there is to reuse

**Bodies** (`tools/sculpt/parts/`): extend, set variables in `_init()`, override single parts.

| Part | Variables | Used by | Meant for |
|---|---|---|---|
| `armored_knight.gd` | steel, trim, cloth, glow, blade, size; `add_head`, `add_horns`, `add_weapons` | haunted armor, executioner, shadow, frost and hell knight, tomb guard | other knights |
| `demon.gd` | skin, limbs, horn, glow, surface, bulk, stoop, wing_span, has_horns; `add_clothes`, `add_chest` | ghoul, gargoyle, void brute, soul eater, fire imp, demon brute, hell lord (own wings, armour, sword) | trolls |
| `wraith.gd` | cloth, shroud, bone, glow, size; `add_face` | ghost, shade, shadow lord, frost wisp | other ghosts |
| `spider.gd` | shell, joint, marking, fang, glow, shell_surface, size; `add_back` | void, crystal and bog spider, crystal queen (with a torso on top) | other crawlers |
| `golem.gd` | rock, shade, pale, core, crystal, glow, growth (moss), size, crystal_length, arm_reach, triangles; `add_chest`, `add_head`, `add_back`, `add_forearm`, `add_rubble` | stone golem, crystal golem, mine warden, sphinx golem, infernal smith | other stone giants |
| `yeti.gd` | fur, under_fur, back_fur, skin, claw, horn, glow, size, triangles, horn_length; `add_clothes`, `add_forearm` | yeti, yeti chief, bog troll (thin wet hair, moss back, club) | other shaggy brutes |
| `rotten_tree.gd` | bark, dark_bark, moss, glow, size, triangles; `add_extras`, `add_hand_extras` | treant, elder treant | charred tree walker |
| `subjects/frost_dragon.gd`, `subjects/hydra.gd` | constants (neck, back, tail, wing points; `NECKS` table) | dragon, hydra | other scaled beasts |
| `mineral.gd` (static) | `add_shard`, `add_growth` (shard, side shards, rock around the root) | crystal cluster, golems, spider, queen | other growths |
| `canine_recipe.gd` | fur, eye, size, bushiness, ruff; `add_extras` | fox, wolf, shadow hound, frost wolf, jackal, hellhound | other dogs |
| `subjects/skeleton.gd` | bone, rag, rust, eye, size; `_add_equipment` | skeleton, champion, warlord | other undead |
| `rift_rim.gd` | glow | both rifts | other ground openings |
| `broken_column.gd` | stone, dark | castle column | other columns |
| `subjects/scarab.gd`, `locust.gd`, `mummy.gd`, `pharaoh.gd` | constants | scarab, locust, mummy, pharaoh | armoured or winged insects, wrapped or crowned undead |
| `subjects/shadow_bat.gd`, `rat.gd`, `toad.gd`, `mosquito.gd` | constants | bat (also cave bat), rat, toad, mosquito | other small beasts |
| `hero_recipe.gd` | see file | heroes | humans |

**Sculpture API:** `paint(surface, colour, relief)`, `melt(radius)` joins pieces softly, `refine(share)` more triangles for heads, `swing_from`, `bend_from`,
`drape_from`, `flap_from`, `bob_with_steps`, `stop_moving`, `place(transform)`, `scale_everything(size)` for the whole body. Shapes: `egg`, `limb`, `path`,
`block`, `boulder` (block with eight random corner cuts), `spar` (six-sided crystal, tip can be broken), `hoop`, `blade`, `skirt`, `carve`. A recipe may have `get_look()` (material values) and `get_shader()` (`creature_spirit`, `scenery_sculpted`).

**Shaders:** `map_floor` (two sheets, wet and blood spots, moonlight patches, mist, hero light), `stonework` (walls and cover: picture with opacity,
relief, glow, metal, damp foot), `creature_spirit` (ghosts, torn, moving hem: `fade_top`, `fade_bottom`, `strands`), `scenery_sculpted` (sculpted obstacles that open up for the hero),
`aura` (rune ring: `aura_elite`, `aura_miniboss`, `aura_rage`), `candle_glow` (also `soul_glow`), `light_shaft`, `danger`, `rift` (swirling hole), `blast` (torn smoke ball for every explosion).
`map_floor` can glow in its deepest cracks: `vein_color`, `vein_strength`. It can hold black ponds: `water_size`, `water_reach`, `water_sky`, `weed_color`; the shape is in `pond_shape.gdshaderinc`, and `StoneBuilder.grows_at_shore` lets cover grow only at the shore. `swamp_pool` is one plane for a round zone with ragged shore, rim and bubbles (mud or venom). `lava_flow` is the same for a long river, `lava_light` its glow on the ground. Effects share `effect_noise.tres`: `rune_ring` (goals, pets, loot, hunter mark), `charge_ring`, `light_beam`, `slash`, `wave`, `lightning`, `spike_effect` (flames, thorns), `halo`. `tools/sculpt/sheets/sheet_cells.gdshaderinc` holds ready picture cells (cracks, bones, skulls, iron, wax) for a new cover sheet.
**Danger zones behind obstacles:** obstacle shaders write stencil 1, creatures write 0, `danger_behind` draws the zone dimmed over stencil 1. A new obstacle shader needs `stencil_mode write, compare_always, 1;`, a new creature shader the same with 0.
**Obstacles that can hide the hero** must include `clear_view.gdshaderinc` and discard on `is_hiding_hero(...)`.

**Surfaces for beasts and cold:** `SCALES` (overlapping, tips point to the `to` end of a limb), `MEMBRANE` (veined wing skin, at least one `cell` thick), `FUR` with relief above 1 (matted dirt), `FIRE` (pale core to dark tip: paint every limb of a tongue with less relief, 1.0, 0.64, 0.28),
`FROSTED` (rock with snow on top, relief = how much), `SNOW` (dirty crust). `foliage` has `snow` and `snow_color` for snow on plants. `BossTelegraphs.spike_mesh` gives a boss its own spike.

**Builders:** `stone_builder.gd` (`add_block` with bevel, `add_card`, `add_flat_card`, `add_cloth`, `add_rod`) for long walls and floor cover;
`plant_builder.gd` for plants. Sculpt compact things (columns, skull heaps), build long things from blocks with a repeating sheet: a 512 picture on a 10 m wall is mush.
`GroundCover.accent` puts one special scene on a third of the chunks.

**Rock recipe** (`Surface.CRAG`): thin dark `core` inside, then many `boulder` slabs of different size around it with 1 to 3 cm of gap, `add_rubble` in the joints. Never `melt`, never round.
Give neighbours a different tone (rock, shade, pale). The surface adds layers, cracks, dust on top and chipped edges; relief above 1 adds moss. Build the back as carefully as the front.

**Crystal recipe** (`Surface.MINERAL` with `spar`): colour about (0.08, 0.30, 0.44) for blue, never brighter. The surface gives every face its own brightness, a dark cloudy foot, pale edges and tip, and glow only in a few flaws.
Always grow it out of rock with `add_growth`, mix lengths 1 : 0.6 : 0.3, tilt every shard differently, break every third one. The old `Surface.CRYSTAL` glows evenly: only for tiny gems and magic.
In walls use a picture cell (`get_ore` in `mine_rock.gdshader`): a ragged pocket with a dark rim, flat on a block with a known turn, plus a few small rods out of it.

## Budgets

- Common enemy 1000 to 1500 triangles, winged or elite up to 1700, champion and miniboss 2000 to 2400, boss 3300 (final boss 4600), column 900, wall 1100, cover chunk 600 (stone) to 1550 (plants).
- Pictures 256² for enemies, 512² for bosses, minibosses and champions, 1024² for ground and wall sheets (at most five per map).
- A crowd picture should stay near 130k + 130k shadow triangles, 140 + 105 draw calls. Texture memory grows about 9 MB per finished map.

## Palette and light

| | Cursed Forest | Haunted Castle | Shadow Realm | Forgotten Mine | Frozen Lands | Poison Swamp | Desert Tombs | Inferno |
|---|---|---|---|---|---|---|---|---|
| Ground | dark brown, moss | cold grey flagstone, rubble | black cracked crust, grey ash drifts | brown packed earth, gravel, coal | grey wind-blown snow, dead grass, mud | black-brown peat, dull moss, black ponds | grey-brown sand, half-buried carved paving | black cracked lava crust, grey ash with coal |
| Accent | moonlight shafts | candles, dried blood, red cloth | violet veins in the cracks, cold teal soul lanterns | amber lanterns and timber, cold cyan crystal | dark teal ice with a pale rim, torn red banners | glowing venom pools, warm brown mud, pale bone | pale limestone with faded blue script, gold tips, lapis blue | yellow-orange lava, pale stone bridges |
| Sun | (0.78, 0.87, 1) × 1.85, angle −55/−35 | (0.84, 0.88, 1) × 1.85, angle −52/30 | (0.90, 0.88, 1) × 1.8, angle −50/28 | (1, 0.89, 0.74) × 1.45, angle −52/32 | (0.86, 0.91, 1) × 1.6, angle −46/34 | (0.91, 0.94, 0.75) × 1.55, angle −48/−32 | (1, 0.76, 0.52) × 2.3, angle −34/42 | (0.90, 0.88, 0.96) × 1.7, angle −50/−32 |
| Ambient | (0.50, 0.60, 0.80) × 0.62 | (0.52, 0.58, 0.76) × 0.62 | (0.60, 0.57, 0.70) × 0.62 | (0.52, 0.56, 0.70) × 0.55 | (0.56, 0.64, 0.78) × 0.58 | (0.56, 0.63, 0.55) × 0.56 | (0.42, 0.50, 0.74) × 0.60 | (0.60, 0.54, 0.62) × 0.62 |
| Fog, 15 to 42 m, 0.6 | (0.15, 0.20, 0.235) | (0.135, 0.15, 0.20) | (0.10, 0.09, 0.14) | (0.085, 0.066, 0.055) | (0.225, 0.255, 0.295), density 0.68 | (0.150, 0.170, 0.115), density 0.68 | (0.165, 0.118, 0.098), density 0.64 | (0.145, 0.075, 0.056), density 0.62 |

- Shared: filmic tonemap, shadow opacity 0.9, one shadow split, shadow distance 42 m, but 34 m with `directional_shadow_fade_start` 0.9 on Frozen Lands, Shadow Realm and Forgotten Mine: the camera sees 30 m of ground, so only casters outside the picture drop out (10 to 15k triangles).
- Recipe: dark, slightly desaturated ground; enemies one step lighter; the hero lightest and in warm light. One warm accent against cold light.
- Paint ground sheets in linear colour between 0.03 and 0.13. Judge them in the game, not in the picture viewer: light and ambient add a lot.

## Grown-up instead of toy-like

- Human proportions: head about 1/7 of the height, long limbs, visible neck, hands with fingers or claws. Big head and big eyes mean toy.
- Small glowing eyes deep in carved sockets. Teeth and claws thin and pointed.
- Mixed surfaces on every body: metal beside cloth beside skin. Rust, rags, blood, patina. No pure colours, no even colour.
- Broken outline: horns, spikes, torn hems, uneven stones. Nothing perfectly straight, round or mirrored in scenery.
- Glow is rare and small. If everything glows, it is a toy again.
- No flat coloured discs, cones or boxes as effects. Use `aura`, `danger`, a sculpted spike, sculpted rubble.

## Readability

- Every enemy type differs in at least two of: outline, size, brightness, colour. Test it with the `crowd` shot at half size.
- An enemy must not have the colour of its ground (grey gargoyles on grey stone vanished, sandstone with ember cracks works).
- Danger zones stay the brightest thing on screen. Red ground decoration must be darker and never round and bright.
- Cover that does not block stays below 0.75 m, better 0.4 m, and must not look like an obstacle. Obstacles get pale tops.
- The size a player sees must fit the collision: see `_check_is_fair` in `tests/test_models.gd`. Wings do not count as body.

## Mistakes already made

- After `carve` the paint is still `VOID`. Always `paint` again, or the next piece is black.
- `SKIN` with relief 0.7 or more looks like wool in game light. Bare skin 0.4, pale faces 0.12.
- `STONE` grows moss on top with relief above 0.35. Use 0.35 for creatures, about 0.6 for columns.
- Godot wants front faces clockwise. Walls that look hollow have the wrong winding.
- Dark, even, straight joints look like a comic outline. Thin joints, bent lines, joint colour close to the stone.
- Thin rings and chains (below about 1.5 cells) break apart. Make them thicker or leave them out. Pieces with a thin offset from the chest sink in once `bulk` grows.
- `get_look()` applies to the body only, not to gear. A brighter body picture must not burn out the steel.
- A full hit flash on a 10 m wall blinds the player. `stonework` uses 40 %.
- Additive light turns pink on violet ground. Give candle light a yellow tone.
- `material_override` on `Body` hides the baked material: leave it empty.
- Bent bodies need the joint depth in `swing_from`, or arms leave the shoulder.
- A dithered fade shows a dot pattern close up. Tear the edge with noise instead.
- Bright flat cards on the ground (cracks, magic circles) look like stickers. Put them into the ground shader or keep them darker than the ground light.
- `limb` has round ends: a barrel or drum becomes an egg. Make the limb longer and cut it flat with `carve`; the cut takes the current paint.
- Things are seen from above. Put the sign that matters (skull, lamp, eyes) on top, not only on the sides.
- Crystals in one bright colour with even glow look like plastic, rock with `melt` and rounded blocks looks like rubber muscles. Use the two recipes above. Fine speckles turn into salt and pepper at 256²; pink skin on violet light looks like rubber too, mix it towards brown.
- Low `shade` with high `shine` in `map_floor` gives camouflage spots on brown ground. Keep them within about 0.7 to 1.1.
- Snow painted as white burns out. Keep it at 0.19 to 0.25 linear, with drifts, mud and grass showing through.
- Skin thinner than one `cell` breaks into crumbs, eats the triangle budget and ruins the rest of the body.
- A bake that ends without a message hangs in the shader: too many pieces lie close together. Raise `MOST_NEAR` in `sculpt_field.gdshaderinc`.
- Noise in a repeating sheet needs whole-number factors per axis, else seams appear on the ground.
- Broad pale reflections on water turn into camouflage. Water stays black: thin ripple lines, a pale scum edge, a few leaves.
- Regular ripples and a yellow rim turn mud into a beach; even footprints look like coffee beans.
- A pale chin under a wide mouth makes a beast grin, a glowing mouth makes a pumpkin. Dark chin, dark mouth, corners down.

## How to judge a render

Look at the picture at half size first: do I find the hero in one second, can I name every enemy type, is the danger clear? Then at full size: is there an empty
or perfectly even area, does anything repeat in rows, does anything look like plastic? Then compare with BEFORE. Name three faults per round and fix them.

## Lessons per map

**Cursed Forest and heroes**
- Helped: one recipe language for all bodies, two ground sheets mixed by noise, light around the hero, brighter material for heroes than for enemies. Cost time: bald spots behind hair, gloves flickering inside sleeves, too many pale stumps, danger zones hidden by plants. Next time: bake drafts first, check backs and heads from above, decide colours for the whole crowd at once.
- Second pass on the ground: leaves of 5 cm are 3 pixels and turn into blur. Readable detail is 15 to 30 cm (oak leaves, stones, roots 10 cm thick), each with a dark contact edge. `shade` 0.42 and mist made the dark blobs: 0.78 and thin mist cured them, a narrow `growth_from` to `growth_to` with `growth_edge` 0.24 gives torn moss edges. Cost time: moss from cells looks like cobbles or lizard skin (use layered noise and blades), pale roots everywhere look like bones. Goblin skin is sallow ochre: green skin turns mint in moonlight.

**Haunted Castle**
- Helped: shared bodies with variables (ten creatures from four parts and the skeleton), all bodies in one draft bake, the wall sheet with a strip of extras (cloth, crack, bones, carpet) for a whole map in one material. Cost time: ground first far too bright and violet, wrong winding of the blocks, gargoyles invisible on stone, a woolly ghoul. Next time: set light and fog before you paint the ground, start with the crowd colours, write the test entry together with the recipe. Breakable wall: a glowing line is cartoon lightning. A crack follows the joints in steps, is almost black, has pale chipped edges and missing stones, and only the deepest holes glow dimly. Below 6 cm width it vanishes at game distance.

**Shadow Realm**
- Helped: all bodies came from shared parts, one new part (spider); bone against dark fur, brown skin and grey steel kept the crowd apart without violet; darkness lights up danger zones by itself. Cost time: ash ground first too pale and patchy, glow discs under the lanterns far too large and green, everything violet again through veil and rim light, crack cards like sticks. Next time: start accents at a third of the strength you think, use the accent colour in one or two places only, look at `rage`, `rubble` and the effects of the map in the first round.

**Forgotten Mine**
- Helped: one golem part gave three enemies; each golem got its own rock (pale limestone, coal, iron red) that exists nowhere in the scenery; wall frames, rails and lamps from `add_rod` in one material. Cost time: the explosive barrel (four tries: egg shape, hollow top, lost skulls), crystals and golems built twice (first plastic and rubber), camouflage spots on the ground, `add_rod` was inside out. Next time: judge gameplay objects from the real camera first, pick enemy colours after the wall and ground colour are fixed, use the rock and crystal recipe from the first draft on, and look at the back in the line-up (`turns=20,200`).

**Frozen Lands**
- Helped: dark dirty snow first, then every creature got a dark belly side against it; own yeti part; wings raised into a V, so the dragon fills the screen from above; lakes darker than everything else with a pale rim. Cost time: a hanging bake (see mistakes), thin wing skin, lakes like a swimming pool, snow blocks like sugar cubes, grass cards like fallen leaves, danger marks frozen at zero in the capture tool (fixed). Next time: look at big wings and necks from the game camera first, use few thick blades per grass card, keep snow or moss off most stones so that they stay stones.

**Poison Swamp**
- Helped: colours fixed first and no enemy green (rust, crimson, ivory, slate, bleached wood); every hydra head has its own height, direction and red crest; pools told apart by three signals: brightness, colour, surface; bodies of 1300 to 1700 triangles and wrecks without shadow kept the crowd under 130k. Cost time: water. Many mid-size blobs of one size with hard two-tone edges are camouflage fabric, whatever they show. Cure: one wide noise (`water_size` 165 m) for few connected channels, four soft steps (land, wet mud, shallow, black), a cool sky tone in the water only, duckweed as faint specks, no outline. Also mud like sand and spore pods like candy. Next time: look at the empty ground at half size first and ask "which fabric is this?"; let the liquid of a zone start at the zone radius and bulge only outwards; keep a hazard at least two steps brighter than anything harmless, give the boss its own spike early.

**Desert Tombs**
- Helped: a low red-gold sun with strong blue ambient gives long cold shadows, so the ground needs no pattern; colours nobody else on sand has (lapis, teal-black, ox blood, black, linen); walls, obelisk, trap and cover from one limestone sheet with a script cell. Cost time: brown on brown. Warm light tints everything, so paint sand and stone almost grey (saturation 0.5) and blue twice as strong as you think. Low stones turned into wooden crates through a joint across the middle and a brown `damp_color`. Next time: put joints of the wall sheet at 1/4 and 3/4 of its height, one block = one stone; judge a hazard in all its states with `traps`; blow sand in thin straight streaks (bent noise looks like wood grain); a killed bake leaves `render.lock` behind, remove it only if no render runs.

**Inferno**
- Helped: cool light on black ground, so lava is the only warm surface; three signal colours fixed first (yellow-orange lava, pale bridge, red danger zone) and checked in `strike` over the river; crowd in sulphur, ash flesh, rust, bone with blue fire and steel; an additive glow strip beside the river instead of lights. Cost time: a cell pattern with a tone per cell is garden paving, and cells below the vein limit glow as whole red tiles: cracks only, one tone. Lava with even cells looked like the danger zone: stretch the plates along the flow, black plates, yellow heat. Fire in one flat `GLOW` colour is plastic: use `FLAME` on a few thick tongues, or two dark tones for small flames. Next time: big cover pieces belong to the chunk corners; try many `layout_seed`s with a throwaway script so that ladders and beams do not lie across a river like a bridge. `BARK` below relief 0.35 has no moss.

**Shared objects and effects**
- Helped: one noise picture and few shaders with one colour each; thin rune lines on a dark band stand out on snow, moss, ash and lava alike, a wide glow only on black. Beams stay faint below 5 m, so they do not hide their object.
- Colour language: red with filled cracks hurts the hero, pale grey hurts only enemies, runes with an empty middle are a goal. A red shrine colour broke it and is bone white now.
- Cost time: effects mixed towards white turned salmon (use colour × 1.15), gold with `METAL` turned skin-coloured (use `BONE` and dark gaps), `flap_from` on a part across x = 0 tears it into a sheet (give the middle `swing_from`).
- Next time: put an effect's outer edge exactly on the real radius and let noise eat only inwards. A filled zone hid the barrel in it. Clear only the box of the object (`object_size`): clearing all of stencil 1 cut holes for carpets and planks as well.

## Still old

Nothing in a run. The turning stand in `scenes/ui/hero_preview.tscn` (menu) is still a plain cylinder. Boss motion: name the parts in the recipe (`strike_with_arm`, `strike_with_wing`), pose them in `get_strikes()`, then only `dress`. Hands that touch another part in the rest pose fuse with it and tear when raised: keep a gap. Feet that move with a part need an angle against the drop of the body. A body lean over 34° hides the face from the game camera; a sword raised beyond -115° vanishes behind the body.
