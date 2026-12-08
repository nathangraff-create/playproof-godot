# Spec: spells

## SpellData (Resource, `library/*.tres`)
`display_name`, `icon`, `color`, `scene` · `mana_cost`, `cooldown`, `cast_time` · `damage`, `radius`, `max_range`.

## SpellCaster (Node3D, where spells come out)
- Fields: `spells`, `body`, `health` (optional), `team = 0`, `max_mana = 100`, `mana_per_second = 14`.
- `cast(index, at) -> bool`. `refusal(index)` says why not: `DEAD`, `BUSY`, `COOLDOWN`, `MANA` or `NONE`.
- `target` can change during the cast. The last value counts, limited to `max_range`.
- Mana and cooldown are paid when the spell leaves. `interrupt()` and dying cost nothing.
- Cooldowns use game time: they stop while the game is paused.
- If a wall is between the body and this node, the spell starts at the body.
- Signals: `cast_started`, `cast_released(index, spell)`, `cast_interrupted`, `cast_refused(index, reason)`, `mana_changed`.

## Spell (Node3D)
- `launch(target)` runs once, after the spell is placed in the world.
- `find_targets(center, radius)`: enemies that touch the sphere and have no wall in between, nearest first.
- `find_allies(center, radius)`: the same for friends (same team, the caster too). The dead are included: `heal()` refuses them.
- `hurt(hurtbox, amount) -> bool`: respects team and invulnerability. The damage source is the spell, so knockback
  pushes away from the blast. `spell.caster` is who cast it (check `is_instance_valid`: it may be gone).
- A spell removes itself when it ends.

## The ten spells
| Spell | Rules |
|---|---|
| Fireball | explodes on the first wall or enemy, or at `max_range`. The one it touches takes full damage, once. Others take 100% near the centre down to `edge_damage` at the edge. Flies through friends |
| Frost Nova | around the caster. Damage, then `SlowComponent.apply(slow_to, slow_seconds)` if the target has one |
| Chain Lightning | first target: nearest to the aim, within `aim_help`. Then up to `jumps` more, within `radius`, each with 75% of the last damage. Never the same enemy twice |
| Meteor | marks the ground for `fall_seconds`, hits whoever is still there, then a `DamageZone` burns for `burn_seconds` |
| Ice Lance | flies straight and pierces: up to `pierce + 1` enemies (`pierce = 2`), nearest first, full damage each, never the same one twice. Stops at the first wall or at `max_range`. Checks the whole path of every frame. Flies through friends |
| Arcane Missile | locks the visible enemy nearest to the aim, within `aim_help`. Turns at most `turn_degrees_per_second`. Hits the first enemy it touches, once. A wall ends it with no damage. If the target dies or is gone, it flies straight to `max_range` |
| Blink | moves `caster` toward the aim, up to `max_range`. Stops `margin` before the first wall (a ray at `chest_height`). Never lands in the air: without floor it steps back, then keeps `margin` from the edge. No damage |
| Healing Circle | on the ground at the caster. Pulses `pulses` times, one every `pulse_seconds`. For this spell `damage` is the health given back per pulse, to every friend inside `radius`: same team, the caster too, not behind a wall. Never enemies, never above the maximum, never the dead. Removes itself after the last pulse |
| Venom Bolt | flies like the fireball (stops at walls, flies through friends), no explosion. The one it touches takes `damage` once, then `PoisonComponent`: `poison_damage` every `poison_interval` for `poison_seconds`. A second hit refreshes the time, never stacks |
| Gravity Well | on the ground at the aim. For `pull_seconds` pulls the enemies inside `radius` to its centre at `pull_speed` m/s, never past it; friends never move, enemies behind a wall are not pulled, a `CharacterBody3D` moves with `move_and_collide`. Then `damage` once to every enemy inside |

## SlowComponent (Node, next to the hurtbox)
`speed_scale` is 1.0 when free. The strongest slow wins. A weaker one changes nothing.

## PoisonComponent (Node, next to the hurtbox)
`PoisonComponent.poison(hurtbox, damage, interval, seconds)` adds one, or refreshes the one already there: the time left
starts again, the rhythm of the ticks is kept, so there is never more than one tick per interval. It hurts through
`receive_hit` in its own name (a Node, not a Node3D: no knockback) and removes itself when the time is up or the target dies.

## Proof
`godot --headless --path . --script res://tests/proof_spells.gd` ends with `END PASS`.
The same command with `-- --sabotage` ends with `END FAIL`.
