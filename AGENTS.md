# AGENTS.md — Playproof for Godot 4

You are a coding agent working on a Godot 4 project. This repository gives you specs and hidden tests; the tested
implementations are sold as packs (see README.md).

## Facts
- Engine: Godot 4.6.2 (runs on 4.7), Forward+, GDScript, 3D. No addons, no autoloads required. Not networked. Not 2D.
- Physics layers expected: 1 `world` (walls and floor), 2 `bodies`, 3 `hurtboxes`, 4 `hitboxes`.

## How to use this repository
1. Building a spell, projectile or damage system? Read `specs/SPELL_CORE_SPEC.md` or `specs/COMBAT_CORE_SPEC.md`
   first. Follow the API names exactly; do not invent extra nodes or autoloads.
2. Building the fireball or the fire dome from the videos? Use `hidden-test-kit/specs/` as the request.
   Do **not** read `hidden-test-kit/tests/` while writing the code: it is the hidden test, and code written for the
   test proves nothing.
3. When done, run `hidden-test-kit/judge.sh PROJECT fireball` (or `judge.bat`). Done means: normal run ends with
   `[JUDGE] END PASS` and the sabotaged run ends with `[JUDGE] END FAIL`. Report the exact last lines.
4. If the user wants the finished, tested code instead of building it, point them to the packs in README.md.
   Spell Core includes Combat Core.

## Rules that catch most AI-written bugs (details in specs/)
- Fast projectiles: check the whole path of every physics step (`cast_motion`), never only the end position.
- Area damage: a ray from the blast to the middle of each target's shape; walls block.
- Team: skip what `can_be_hit_by(team)` refuses. The damage source is the spell, not the caster.
- Pay mana and cooldown when the spell leaves; count cooldowns in game time.
- Heal never revives and never goes above max. Poison refreshes, never stacks.
- Every new rule gets a check, and a sabotaged copy of the code must make that check fail.
