# Playproof Hidden Test Kit

The exact specs and hidden tests from the Playproof videos where five AI coding agents built the same Godot spell.
Give the spec to your AI. When it says "done", run the hidden test. It finds what the AI's own tests missed.

Free, MIT license. Godot 4.6, GDScript, 3D.

## What is inside
| File | What it is |
|---|---|
| `specs/FIREBALL_SPEC.md` | the fireball request: API and 7 checkable rules |
| `specs/FIRE_DOME_SPEC.md` | a dome of fire around the caster: API and 7 checkable rules |
| `tests/judge_fireball.gd` | hidden test: 238 shots (34 distances × 7 speeds, up to 200 m/s), same team, wall, cleanup, key F |
| `tests/judge_fire_dome.gd` | hidden test: 34 single targets, 8 at once, outside the radius, same team, wall, 10 physics fps, cleanup, key F |
| `tests/judge_adapter.gd` | the only file you edit: how the tests build a ball, a dome and a target in your project |
| `prompts/PROMPTS.md` | the request used in the videos, how to report a failure back, how to write your own rule |
| `judge.bat`, `judge.sh` | run a test twice: normal (must PASS) and sabotaged (must FAIL) |

## Use it in three steps
1. Put the spec in your project folder and give your AI the request from `prompts/PROMPTS.md`.
   **Do not** put `tests/` in the folder yet: an AI that reads the test can write code for the test only.
2. When the AI says it is done, open `tests/judge_adapter.gd` and point it at your project: the scene paths, how to set
   speed, team and damage, and how to read a target's health. Ready as it is for projects that follow the specs and use
   a `training_dummy.tscn` with `HealthComponent` and `HurtboxComponent` (like Playproof Combat Core).
3. Run it:
   - Windows: `judge.bat C:\path\to\your\project fireball`
   - Mac or Linux: `bash judge.sh /path/to/your/project fireball`
   - Use `fire_dome` instead of `fireball` for the dome. Pass Godot as the third argument if it is not on your PATH.

Read the two blocks it prints:
- **normal** must end with `[JUDGE] END PASS`. Any `FAIL` line says which rule broke and how often (`33/34 ok`).
- **sabotage** sets the damage to 0 and must end with `[JUDGE] END FAIL`. If it passes, the test is not testing your
  code: fix the adapter before trusting a PASS.

## Proof that the tests work
Run on the projects from the videos (Godot 4.6.2, `--fixed-fps 60`):

| Project | Normal | Sabotaged |
|---|---|---|
| Fireball, DeepSeek V4.1 Flash | PASS | FAIL |
| Fireball, Claude Opus 5.5 | **FAIL: speed 120, 33/34** (the miss shown in the video) | FAIL |
| Fireball, Tinsel Alpha (2nd try) | **FAIL: no `cast` action on F**, every physics check PASS | FAIL |
| Fire dome, DeepSeek V4.1 Flash | PASS | FAIL |
| Fire dome, Claude Opus 5.5 | PASS | FAIL |
| Playproof Spell Core fireball (its own adapter) | every physics check PASS; F is N/A (it casts on keys 1 to 0) | FAIL |

## Limits
- Rule 6 of the fireball (the explosion stays visible after the ball is gone) is a look: check it with your eyes.
- One run proves one run. Physics bugs can depend on where the frames fall; the tests move the target 10 cm at a time to
  catch most of them, not all.
- 3D only.

## Want the parts the AIs build on?
**Playproof Combat Core** is the hitbox, hurtbox and health system these tests hit, with knockback, damage zones,
health bars, hit feedback and 21 checks of its own. **Playproof Spell Core** adds a fireball, frost nova, chain lightning
and meteor with mana, cooldowns and cast time. Links on the Playproof channel.
