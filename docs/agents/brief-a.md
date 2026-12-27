# Brief A — Player, Camera, Touch Input

Project: `/Users/miklas.meinhard/Projects/project-survivor` (Godot 4.7.2, GDScript).
Read `CLAUDE.md` and **`docs/CONTRACTS.md` first** — the contract defines the shared API. Touch only your own files.

## Your files

- `scenes/player/player.tscn`
- `scenes/player/camera_rig.tscn`
- `scripts/player/player.gd`
- `scripts/player/camera_rig.gd`
- `scenes/ui/touch_controls.tscn`
- `scripts/ui/touch_controls.gd`
- `tests/test_player.tscn`

`scenes/weapons/weapon_pivot.tscn` already exists as a placeholder (Agent C replaces it). Instance it as a
child `WeaponPivot` of the player at `position = Vector3(0, 1.2, 0)`.

## Player scene

`CharacterBody3D` named `Player`, group `player`, collision layer 2, mask 1|3.

- `CollisionShape3D` — `CapsuleShape3D` radius 0.4, height 1.7, y 0.85
- `Body` — `CapsuleMesh` radius 0.4 height 1.4, material albedo `#6c4bd8`
- `Head` — `SphereMesh` radius 0.28, y 1.6, skin tone `#e8c39e`
- `Hat` — `CylinderMesh` top_radius 0 bottom_radius 0.42 height 0.6, y 1.95, `#3b2f8f`
- `WeaponPivot` — instance of `res://scenes/weapons/weapon_pivot.tscn`, y 1.2

## Player script

Implement exactly the API from `docs/CONTRACTS.md` (signals, vars, `take_damage`, `heal`, `try_dash`,
`apply_stat_bonus`). Details:

- `@export var move_speed := 6.0`, `max_health := 100.0`, `dash_speed := 18.0`, `dash_duration := 0.15`,
  `dash_cooldown := 1.2`.
- Movement: `Input.get_vector("ui_left","ui_right","ui_up","ui_down")` **plus** `joystick_input`
  (touch controls write it). Clamp length to 1, prefer the joystick when it is non-zero.
  Move in XZ with `move_and_slide()`; no gravity, `velocity.y = 0`.
- Rotate the visual toward the movement direction smoothly (lerp of `rotation.y` / `look_at` on the body).
- Dash: `try_dash()` (and the `dash` action) starts a dash in the current move direction (facing if idle),
  makes the player invulnerable for the duration, then a cooldown. Emit `dash_state_changed(ready)`.
- `take_damage`: ignore while dashing or during 0.5 s i-frames, apply `armor` reduction (clamp 0.6), emit
  `health_changed`, emit `died` at 0 HP (don't free the node — the game decides).
- `apply_stat_bonus("max_health", v)`: `max_health += v`, `health += v`, emit `health_changed`.
  Other keys per the contract table; `armor` clamps to 0.6.
- Must run fine with no HUD/camera present in the tree (defensive lookups only).

## Camera rig

`camera_rig.tscn`: `Node3D` + `Camera3D` child at `(0, 13, 11)`, `rotation_degrees = (-50, 0, 0)`, fov 55,
`current = true`. Script: smoothly follows the node in group `player` (lerp position toward
`player.global_position`, ~6–8 units/s). No collision/occlusion logic needed.

## Touch controls

`CanvasLayer` with a full-rect `Control` (`mouse_filter = 2` / PASS).

- **Joystick** bottom-left: base circle ~180×180 (Panel with `StyleBoxFlat` corner_radius 90, translucent
  white), knob ~70×70. The base is visible permanently at a fixed anchor (e.g. offset 40 px from the
  bottom-left safe area). On touch/drag in the **left half** of the screen, the base re-centers to the
  touch origin and the knob follows (clamped to the radius); the normalized vector is written into
  `player.joystick_input` every frame.
- **Dash button** bottom-right: ~110×110 round button, text `DASH`, translucent, calls
  `player.try_dash()`. Show a cooldown state (modulate alpha) when `dash_state_changed(false)`.
- Mouse must work too: `project.godot` already enables `input_devices/pointing/emulate_touch_from_mouse`.
- Keep the controls off the HUD areas: joystick bottom-left, dash bottom-right, nothing in the top third.

## Test scene `tests/test_player.tscn`

`Node3D` root with a `StaticBody3D` ground (60×1×60 box collider, layer 1), the player instance at origin and
the camera rig. It must run headless for 300 frames without errors.

## Verify and report

```bash
godot --headless --path . --import
godot --headless --path . --quit-after 300 res://tests/test_player.tscn
```

No ERROR lines. Then write `docs/agents/report-a.md`: files, commands + exit status, warnings, deviations.
Do not commit, do not touch files outside your list.
