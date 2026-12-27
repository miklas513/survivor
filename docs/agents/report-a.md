# Report A — Player, Camera, Touch Input

## Files

- `scripts/player/player.gd`
- `scenes/player/player.tscn`
- `scripts/player/camera_rig.gd`
- `scenes/player/camera_rig.tscn` (created)
- `scripts/ui/touch_controls.gd`
- `scripts/ui/safe_area.gd` (shared mobile layout helper)
- `scenes/ui/touch_controls.tscn`
- `tests/test_player.gd` + `tests/test_player.tscn` (created)
- `tests/test_touch_controls.gd` + `tests/test_touch_controls.tscn` (created)

## What was built

- `CharacterBody3D` player, group `player`, layer 2 / mask 1|3, capsule + head + hat placeholder art.
- Movement from keyboard (`ui_*`) plus `joystick_input`, dash with i-frames and cooldown, `take_damage`
  with 0.5 s i-frames + armor reduction, `heal`, `apply_stat_bonus`, `health_changed` / `died` /
  `dash_state_changed` signals. Travels in XZ, no gravity.
- Camera rig follows the player on XZ with a lerp; `Camera3D` at `(0, 13, 11)`, `-50°`, fov 55.
- Touch controls: re-centering left-half joystick + round `DASH` button, writes `player.joystick_input`.
  Root is in group `touch_controls`; `release()` clears the joystick when the pause menu opens. The
  dynamic center is clamped to the screen, so edge taps cannot push the base off-screen.
- Project stretch aspect is `expand`, so UI fills wide phone screens without black bars.
- `SafeArea` converts the platform safe area from physical screen pixels to viewport insets; the HUD
  shifts its top rows and XP bar out of notches. `calculate_insets()` is pure and covered by tests.

## Commands and status

```bash
godot --headless --path . --import                                   # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_player.tscn
# TEST_PLAYER OK  (damage applied, health_events=1, dash_events=2)  # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_touch_controls.tscn
# TEST_TOUCH_CONTROLS OK  (edge clamp, drag, release, safe-area math)  # exit 0
```

`--fixed-fps 60` is required so physics-frame waits complete inside the 300-frame budget.

## Contract alignment

All previously noted deviations are resolved:

- Player now exposes `pickup_radius_mult` (fraction) and `apply_stat_bonus("pickup_radius", value)` adds
  to it; the XP crystal multiplies `3.5 * pickup_radius_mult`.
- Player also exposes `rare_drop_mult` (fraction) and `apply_stat_bonus("rare_drop", value)` adds to it;
  the Haven fortune upgrade uses this stat.
- `apply_stat_bonus("move_speed", value)` now treats `value` as a fraction (`move_speed *= 1 + value`).
- `apply_stat_bonus("armor", value)` clamps to `0.0..0.6`, and `take_damage` applies armor as a fraction
  (`amount * (1 - armor)`), with the 0.5 s i-frames and dash immunity unchanged.
- `game.tscn` now instances `scenes/player/camera_rig.tscn` instead of defining the camera inline.

## Open issues

- None blocking.
