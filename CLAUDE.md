# Star Pirates (working copy of Project Survivor)

The look is hand-drawn: star pirates with ninja magic. Ids and save keys still use the old fantasy names. Read `docs/STYLE_LESSONS.md` before drawing or changing pictures.

Top-down 2.5D pirate-Survivor-Roguelite (Vampire Survivors / Brotato), Android-first, iOS later.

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

```bash
tools/run_tests.sh
```

Imports the project, smoke-tests the main scene and runs every `tests/*.tscn` in parallel with its own save folder.
Set `GODOT` if the script cannot find Godot, and `PARALLEL_TESTS` to change how many run at once (default 4).
New test scenes are picked up automatically. `--fixed-fps 60` keeps `physics_frame` waits within the 300-frame budget.

Each scene prints a `TEST_<AREA> OK` line on success. `tests/helpers/` holds dummy player/target/pivot doubles.

## Layout

```
scenes/main_menu/ start scene: a town seen from above whose buildings open the other screens
scenes/game/      main game scene (world, spawner, HUD)
scenes/player/    player character scene
scenes/enemies/   enemy scenes
scenes/weapons/   projectile / weapon scenes
scenes/heroes/    character select / unlock screen
scenes/haven/     permanent upgrade screen
scenes/city/      town picture with buildings to tap and upgrade
scenes/market/    material exchange and daily offers
scenes/quests/    quest screen + cursed crystal scene
scenes/settings/  audio settings screen
scenes/ui/        HUD, level-up screen, joystick
scripts/          one folder per domain, mirroring scenes/
data/characters/  CharacterDefinition resources (.tres)
data/quests/      QuestDefinition resources (.tres)
data/upgrades/    UpgradeDefinition resources (.tres) — data-driven upgrades
data/runes/       RuneDefinition resources (.tres), one per kind and tier
data/market/      MarketDefinition and MaterialBundleDefinition resources (.tres): daily offers and prices
data/haven/       PermanentUpgradeDefinition resources (.tres)
data/town/        TownPlaceDefinition resources (.tres), one per building of the start scene
data/city/        CityBuildingDefinition resources (.tres), one per building of the city, with its looks
data/loot/        MaterialLootDefinition (.tres): how much material enemies drop
assets/           meshes, materials, effects, audio
```

## Conventions

- **Data-driven content**: new weapons/upgrades/enemies are added as `Resource` files in `data/`, not hardcoded in scripts.
- **Collision layers**: 1 world, 2 player, 3 enemies, 4 player_projectiles, 5 pickups.
- **Auto-attack**: weapons acquire targets themselves; player only moves and dashes.
- **Art**: every figure, prop, icon and ground is drawn by a script in `tools/draw/subjects/` and built with `tools/draw/make.sh <name>`. No 3D models.
- Keep the vertical slice runnable at all times; no half-finished scenes on `master`.

## Coding rules

Drawn from *Clean Code* (Martin), *TDD* (Beck) and *Refactoring* (Fowler), adapted to GDScript.

### Write clean code

- **No comments in code.** Code must explain itself through names, small functions and named constants. If something seems to need a comment, rename or extract until it does not. Reasons behind a decision go in `docs/` or the commit message.
- **One function, one job.** No boolean flag parameters that switch behaviour; no hidden side effects. With more than 3 parameters, pass an object or `Resource`.
- **One class, one responsibility.** If describing it needs "and" or "or", split it.
- **Extend through data.** New content comes from `data/` resources, not new `if`/`match` branches on type.
- **Guard clauses** instead of deep nesting.
- **No magic numbers.** Use named constants, or resource fields for balancing values.
- **No reaching through objects** (`a.b.c.do_it()`). Ask the direct collaborator, or use a signal.
- **Fail loudly.** GDScript has no exceptions: use `push_error()` with context (where, what, which value). Return empty collections instead of `null`; check lookups that may return `null` right where they happen.
- **Wrap third-party addons and SDKs** in our own adapter. Test the adapter, not the library.
- **Delete dead code.** Git has the history; never leave commented-out code.

### Test first

- **Red, green, refactor.** Write a small failing test in `tests/`, make it pass, then clean up.
- **Start from a test list.** Add new ideas to the list instead of switching task.
- **One red test at a time.**
- **Every bug fix starts with a test that fails because of the bug.**
- **A test that is hard to write is a design signal.** Fix the design, not just the test.
- **Time pressure is no reason to skip tests.**

### Refactor in small steps

- **Refactor first, then build the feature** if the code is not ready for the change. Do not mix the two in one step.
- **Run the checks after every small change**, so a failure always points to the last step. Commit after each green step.
- **Boy Scout Rule.** Leave the code you touch a little cleaner; keep unrelated cleanups out of the change.
- **Rule of Three.** Refactor duplication on its third occurrence.
- **YAGNI.** Build nothing for hypothetical requirements; optimise only measured hotspots.

When rules compete: tests pass, then no duplication, then clear intent, then fewest classes and functions.

## Design & planning

- `docs/GAME_DESIGN.md` — full game design document (world, systems, content, phases, 0.1 scope).
- `docs/ROADMAP.md` — persistent prioritized backlog derived from the GDD; check here for what to build next.
- Read both before starting new feature work.

## Git workflow

- **Never work on `master` directly.** Create a new branch for every change, named `feat/`, `fix/`, `chore/` or `docs/` plus a short topic.
- **Open a pull request for every branch** once the work is done.
- **Merge it automatically if it is clean:** all test scenes and the CI pipeline pass, there are no conflicts with `master` and no open review comments. Otherwise leave it open and say what blocks it.
- Delete the branch after the merge.
- **Use `tools/ship.sh "<title>" "<description>"`** for all of this once the work is committed. It runs the tests, pushes, opens the pull request, waits for CI, takes over its formatting fixes, merges if clean and deletes the branch. If it prints `NOT MERGED`, fix the reason and run it again.
- It needs the GitHub CLI: `winget install GitHub.cli`, then `gh auth login` once.

## Pipelines

- **Every pull request** (`ci.yml`): formats the code with `gdformat` and commits the fix to the branch, after all tests pass on the formatted code (`gdformat` can break code, for example around `== not is_x`), then runs `gdlint`, the no-comments check, `shellcheck`, `actionlint`, all test scenes, and starts a real exported Linux build.
- **Every merge to `master`** (`build.yml`): repeats the checks and builds Android, Windows, Linux and macOS versions, then starts the macOS build on a real Mac. They are on the workflow run page for 30 days.
- **Every `v*` tag**: publishes the four builds as a GitHub release. Only create a tag when the owner asks for a release.
- **Branch protection:** `master` only takes pull requests whose Lint, Tests and Exported build checks passed on an up-to-date branch, also from the owner. The check names are set on GitHub, so renaming a job in `checks.yml` blocks every merge until they are changed there too. GitHub does not check the commit that `ci.yml` pushes itself, so `ship.sh` adds an empty commit after it.
- **Crash reports:** `build.yml` puts the repository variable `SENTRY_DSN` into every build, with the run number as release. Without it the builds send nothing and the run shows a warning. Never put the address into `project.godot`.
- **Android signing:** `tools/setup_android_signing.sh` creates the permanent key once, keeps it in `~/survivor-android-key` and stores it as GitHub secrets. Never replace it: phones only accept updates signed with the same key. Without it, builds get a throwaway test key and `v*` tags fail.
- **Android version:** the version code is the run number of `build.yml`, so it always rises; never rename that workflow, as the count would restart. On a `v1.2.3` tag the version name comes from the tag.
- **macOS version:** Sentry needs macOS 12 or newer, so the preset sets that minimum.
- **macOS signing:** the app is signed ad hoc, not notarized by Apple, so a Mac asks once under System Settings > Privacy & Security > Open Anyway.
- **Android size:** the APK holds only the 64-bit engine, compressed. Phones with a 32-bit system cannot install it.
- The Android build is an APK. The Play Store needs an app bundle (AAB), which is not set up.
- Tool versions are pinned in `tools/requirements.txt` and the workflows; Dependabot proposes updates monthly.

## Project rules

- **Ask Miklas, the owner, before any special decision.** Stop and ask instead of guessing when a choice changes the game design or balance, costs money, publishes something, deletes data or saves, adds a new dependency or service, or is hard to undo. Give the options and a recommendation. Decide routine details yourself.
- Keep the repo minimal — no unused scaffold folders.
- No project journal for this repo (explicitly excluded by the owner).
- Shared interfaces are defined in `docs/CONTRACTS.md`. Read it before touching scripts that other agents own.
