# Project Survivor — Shadows of the Forgotten Realm

Top-down 3D Fantasy-Survivor-Roguelite (Vampire Survivors / Brotato), Android-first, iOS later.

## Stack

- **Godot 4.7.2** (stable, installed via `brew install --cask godot`, binary: `godot`)
- **GDScript** only — no C#
- Renderer: **Mobile**, MSAA 2x, landscape, 1280x720 viewport (stretch `canvas_items`)

## Run / Verify

```bash
godot --path .                 # open in editor / run project
godot --headless --path . --import        # validate assets + scripts parse
godot --headless --path . --quit-after 300 # smoke test main scene (~5s of frames)
```

Always run the two headless commands after changing scenes or scripts. They exit non-zero on parse/load errors.

### Tests

`--fixed-fps 60` is required so `physics_frame` waits complete within the 300-frame budget:

```bash
for t in test_player test_enemies test_wave_manager test_weapons test_fireball test_orbit_blades test_enemy_variety test_elites test_boss test_miniboss test_pause_menu test_ui test_game_over test_save_manager test_gold_rewards test_main_menu test_haven test_heroes test_quests test_settings test_audio test_touch_controls test_upgrade_effects game_smoke; do
  godot --headless --fixed-fps 60 --path . --quit-after 300 "res://tests/$t.tscn"
done
```

Each scene prints a `TEST_<AREA> OK` line on success. `tests/helpers/` holds dummy player/target/pivot doubles.

## Layout

```
scenes/main_menu/ start scene (gold, best level, play, heroes, quests, settings)
scenes/game/      main game scene (world, spawner, HUD)
scenes/player/    player character scene
scenes/enemies/   enemy scenes
scenes/weapons/   projectile / weapon scenes
scenes/heroes/    character select / unlock screen
scenes/haven/     permanent upgrade screen
scenes/quests/    quest screen + cursed crystal scene
scenes/settings/  audio settings screen
scenes/ui/        HUD, level-up screen, joystick
scripts/          one folder per domain, mirroring scenes/
data/characters/  CharacterDefinition resources (.tres)
data/quests/      QuestDefinition resources (.tres)
data/upgrades/    UpgradeDefinition resources (.tres) — data-driven upgrades
data/haven/       PermanentUpgradeDefinition resources (.tres)
assets/           meshes, materials, effects, audio
```

## Conventions

- **Data-driven content**: new weapons/upgrades/enemies are added as `Resource` files in `data/`, not hardcoded in scripts.
- **Collision layers**: 1 world, 2 player, 3 enemies, 4 player_projectiles, 5 pickups.
- **Auto-attack**: weapons acquire targets themselves; player only moves and dashes.
- **Placeholder art**: Godot primitives (capsule/box/sphere) with flat colored materials until real low-poly assets exist.
- Keep the vertical slice runnable at all times; no half-finished scenes on `main`.

## Design & planning

- `docs/GAME_DESIGN.md` — full game design document (world, systems, content, phases, 0.1 scope).
- `docs/ROADMAP.md` — persistent prioritized backlog derived from the GDD; check here for what to build next.
- Read both before starting new feature work.

## Project rules

- Do not commit or push without explicit permission.
- Keep the repo minimal — no unused scaffold folders.
- No project journal for this repo (explicitly excluded by the owner).
- Shared interfaces are defined in `docs/CONTRACTS.md`. Read it before touching scripts that other agents own.
