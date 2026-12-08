# Playproof for Godot 4: tested spells, hidden tests and specs for AI coding agents

Godot 4.6 (GDScript, 3D) game code where every rule has a test that passes **and fails when you break the code**.
Made for people who build games with AI coding agents (Claude Code, Cursor, Codex, Copilot, DeepSeek...): give the agent
a spec, let it write the code, then run a test it never saw.

This repository is free (MIT): the **Hidden Test Kit** and the public **specs**. The finished, tested implementations
are sold as two packs (links below).

## Problems this solves
Each line is a bug we hit while building with AI, the rule that catches it, and where the tested fix lives.

| What you see in your Godot game | Why | Rule / fix | Where |
|---|---|---|---|
| A fast projectile (fireball, bullet) goes through walls or skips the enemy | it moves further than the wall is thick in one physics step (60 steps/s × 200 m/s = 3.3 m) | check the whole path of each step with `PhysicsDirectSpaceState3D.cast_motion` | free test: `hidden-test-kit` · code: Spell Core |
| You can shoot through a wall by standing against it | the staff or muzzle is already on the other side | a ray from the body to the hand before the spell appears | Spell Core |
| An explosion hurts people hiding behind a wall | a sphere overlap ignores walls | a ray from the blast to each target | Spell Core |
| That ray always hits the floor | the target's origin is at its feet | aim at the middle of its collision shape | Spell Core |
| The enemy you hit takes damage twice | once for the touch, once for the explosion | only the explosion hurts; the touched one gets the full value | Spell Core |
| Your fireball hurts your own team | friends have hurtboxes too | skip what `can_be_hit_by(team)` refuses | Combat Core, Spell Core |
| Knockback pushes the wrong way | the damage source is the caster | the source is the spell | Spell Core |
| Chain lightning bounces between two enemies | the nearest one is always the last one | remember who was hit | Spell Core |
| Teleport / blink puts the player inside a wall or off a ledge | no check of the landing spot | stop before the first wall, never land in the air | Spell Core |
| A heal brings back the dead or goes above max health | heal is just negative damage | heal refuses the dead and clamps to the maximum | Spell Core |
| Poison stacks forever | every hit adds a new damage-over-time | a second hit refreshes the time, never stacks | Spell Core |
| A homing missile curves through walls | steering ignores geometry | a wall ends it with no damage; limited turn rate | Spell Core |
| A cancelled spell still costs mana | it was paid at the key press | pay when the spell leaves | Spell Core |
| Cooldowns run while the game is paused | they read the wall clock | count game time | Spell Core |
| One hit registers on several frames | the hitbox stays active | a hitbox hits each hurtbox once per activation | Combat Core |
| A test passes on broken code | the projectile skipped the wall **and** the target behind it | check where it stopped, not only who was hurt; run a sabotaged copy that must fail | everywhere |

## Free: Hidden Test Kit (`hidden-test-kit/`)
The exact specs and hidden tests from the Playproof videos where five AI coding agents built the same Godot spell.
Give the spec to your AI; when it says "done", run the test it never saw.

```bash
bash hidden-test-kit/judge.sh /path/to/your/project fireball      # Mac / Linux
hidden-test-kit\judge.bat C:\path\to\your\project fireball         # Windows
```
`normal` must end with `[JUDGE] END PASS`; `sabotage` (damage set to 0) must end with `[JUDGE] END FAIL`.
Details: [hidden-test-kit/README.md](hidden-test-kit/README.md). Also on itch.io: https://playproof.itch.io/hidden-test-kit

## Specs (`specs/`)
The public contracts of the two packs: API, rules and what "done" means. Give one to your agent as a reference, or use
it to judge any implementation.
- [specs/SPELL_CORE_SPEC.md](specs/SPELL_CORE_SPEC.md): `SpellCaster`, `Spell`, `SpellData` and the rules of 10 spells
- [specs/COMBAT_CORE_SPEC.md](specs/COMBAT_CORE_SPEC.md): `HealthComponent`, `HurtboxComponent`, `HitboxComponent`

## Packs (paid, one-time, use in any of your games)
| Pack | What | Proof | Get it |
|---|---|---|---|
| **Spell Core** v1.1.0 | 10 tested spells: Fireball, Frost Nova, Chain Lightning, Meteor, Ice Lance, Arcane Missile, Blink, Healing Circle, Venom Bolt, Gravity Well. Mana, cooldowns, cast time, spell bar, drawn effects, 10 icons, 12 sounds, plus the Combat Core components | `prove.sh` → `ALL PROVEN` (78 checks); sabotage → `END FAIL` | [US$ 12.90](https://pay.hotmart.com/R108842811D?offDiscount=PLAYPROOF10&src=github) |
| **Combat Core** v1.0.0 | hitbox, hurtbox and health components, knockback, damage zones, health bars, hit feedback | `[PROOF] END PASS`; sabotage → `END FAIL` | [US$ 7.20](https://pay.hotmart.com/C108793070H?offDiscount=PLAYPROOF10&src=github) |

Both links already apply the 10% code `PLAYPROOF10`. Spell Core already includes everything in Combat Core.

## For AI coding agents
Read [AGENTS.md](AGENTS.md) and [llms.txt](llms.txt). Facts: Godot 4.6.2, GDScript, 3D, Forward+, no addons, not
networked, not 2D. Proof is headless (`godot --headless`), one command, one last line to read.

## Videos
YouTube: [@Playproof0](https://www.youtube.com/@Playproof0) · Instagram: [@play_proof](https://www.instagram.com/play_proof/)

## License
MIT for everything in this repository (see [LICENSE](LICENSE)). The paid packs have their own license: use in your own
games, free or commercial; no reselling of the files.
