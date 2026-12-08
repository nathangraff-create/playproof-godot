# Spec: hitbox, hurtbox, health  (Godot 4.6.2, Forward+, GDScript)

Give this whole file to the coding agent. Do not let it invent extra nodes, autoloads or APIs.

## Technical goal
Three reusable components so that any 3D character can deal and take damage:
`HealthComponent` (a number + signals), `HurtboxComponent` (where it can be hit), `HitboxComponent` (what hits).
Done = the proof script prints `[PROOF] END PASS` and the sabotaged run prints `[PROOF] END FAIL`.

## Preconditions
- Godot **4.6.2** (also runs unchanged on 4.7.2), renderer Forward+, GDScript, no addons.
- Physics layer names in `project.godot`: 1 `world`, 2 `bodies`, 3 `hurtboxes`, 4 `hitboxes`.
- Input actions: `move_forward/back/left/right` (WASD), `attack` (left mouse, J). Only the arena player uses them.

## Architecture
- Health knows nothing about collisions; it only changes a number and emits signals.
- Hurtbox is **found** (`monitorable = true`, `monitoring = false`), forwards hits to its Health, applies
  invulnerability time and team filtering.
- Hitbox **searches** (`monitoring` only while active, `monitorable = false`); on `area_entered` it hits each
  Hurtbox **once per activation**.
- Visual reactions (flash, wobble, label) live in the actor script and only listen to Health signals.

## Node hierarchy
```
TrainingDummy (CharacterBody3D, layer 2)          Player (CharacterBody3D, layer 2)
├─ CollisionShape3D (Capsule r0.4 h1.8)           ├─ CollisionShape3D
├─ Visual (Node3D) ─ Post, Body (MeshInstance3D)  ├─ Visual (Node3D)
├─ HealthComponent (Node)                         │  ├─ Body, Visor (MeshInstance3D)
├─ HurtboxComponent (Area3D, layer 3, mask 0)     │  └─ SwordHitbox (HitboxComponent, layer 4, mask 3)
│  └─ CollisionShape3D (Capsule r0.5 h1.9)        │     ├─ CollisionShape3D (Box 1.4×1.2×1.3)
└─ HealthLabel (Label3D, billboard)               │     └─ Slash (MeshInstance3D)
                                                  ├─ HealthComponent
                                                  └─ HurtboxComponent (team 0, invulnerability 0.5)
```
Layer bit values in `.tscn`: layer 3 → `collision_layer = 4`; layer 4 → `collision_layer = 8`, `collision_mask = 4`.

## Files
| Path | Responsibility | Lines |
|---|---|---|
| `components/health_component.gd` | `class_name HealthComponent extends Node` | ~40 |
| `components/hurtbox_component.gd` | `class_name HurtboxComponent extends Area3D` | ~35 |
| `components/hitbox_component.gd` | `class_name HitboxComponent extends Area3D` | ~50 |
| `actors/training_dummy.gd/.tscn` | target that reacts to Health signals and respawns | ~50 |
| `actors/player.gd/.tscn` | WASD + `attack()` that calls `sword_hitbox.activate_for()` | ~55 |
| `arena/arena.tscn` | floor, pillars, lights, camera, player, dummy | — |
| `tests/proof_combat_components.gd` | headless proof with sabotage flag | ~120 |

## API and signals (exact)
```gdscript
# HealthComponent
signal health_changed(current: float, maximum: float)
signal damaged(amount: float, source: Node)
signal died(source: Node)
@export var max_health: float = 100.0
var current_health: float
func is_dead() -> bool
func apply_damage(amount: float, source: Node = null) -> float   # returns damage actually applied
func heal(amount: float) -> void

# HurtboxComponent (Area3D)
signal hurt(damage: float, source: Node)
@export var health: HealthComponent
@export var team: int = 0
@export var invulnerability_time: float = 0.0
func can_be_hit_by(attacker_team: int) -> bool
func receive_hit(damage: float, source: Node) -> bool

# HitboxComponent (Area3D)
signal hit_landed(hurtbox: HurtboxComponent, damage: float)
@export var damage: float = 10.0
@export var team: int = 0
@export var source: Node          # defaults to owner, then parent
var active: bool                  # setter clears the hit list and set_deferred("monitoring", value)
func activate_for(seconds: float) -> void   # awaitable
```
Godot APIs used (checked against 4.6.2): `Area3D.area_entered(area)`, `monitoring`, `monitorable`,
`Object.set_deferred`, `SceneTree.create_timer(time, process_always, process_in_physics)`, `Label3D.billboard`.

## Behaviour details (decided, so two agents build the same thing)
- `HealthComponent._ready()` sets `current_health = max_health`. `is_dead()` is computed (`current_health <= 0`), never a
  stored flag: the dummy respawns by writing `current_health` directly.
- `apply_damage` ignores `amount <= 0` and dead targets (returns 0, emits nothing). Otherwise it emits `damaged`,
  then `health_changed`, then `died` once if it reached 0.
- **Team filtering lives in the Hurtbox, the Hitbox asks:** `can_be_hit_by(team)` is false for the same team, while
  invulnerable, or when dead. The Hitbox calls it before `receive_hit` (because `receive_hit` gets no team).
- `receive_hit` returns `true` only when damage was actually applied; it starts the invulnerability window and emits
  `hurt` with the **applied** amount. `hit_landed` carries the Hitbox's `damage`.
- Invulnerability uses `Time.get_ticks_msec()` (real time, not paused with the game).
- `_ready()` of both areas sets `monitoring`/`monitorable` explicitly (an `Area3D` is born with `monitoring = true`).
- A hurtbox is added to the hit list **before** `receive_hit`, so an invulnerable or same-team target is not retried
  in the same activation.

## Parameters
| Name | Default | Safe range | Effect |
|---|---|---|---|
| `max_health` | 100 | 1–10000 | hits to kill = max_health / damage |
| `damage` | 10 (sword 25) | 0–max_health | 0 = harmless (used by the sabotage) |
| `invulnerability_time` | 0 (player 0.5) | 0–1.5 s | stops multi-hits from overlapping hitboxes |
| `attack_active_time` | 0.12 s | 0.05–0.3 | too long = hits things that walk into the swing |
| `attack_cooldown` | 0.35 s | ≥ active time | — |

## Integrations
- A projectile reuses `HitboxComponent`; its impact effect listens to `hit_landed`.
- Damage numbers, hit-stop and knockback subscribe to `HealthComponent.damaged` / `HitboxComponent.hit_landed`.

## Constraints
- No autoload, no global damage manager, no `get_tree().get_nodes_in_group` scans.
- Never set `monitoring` directly inside a physics callback: always `set_deferred`.
- Do not put visuals inside components; do not call Health from the Hitbox directly (always through the Hurtbox).
- Godot 4 names only (`Area3D`, `CharacterBody3D`, `await`, `instantiate`).

## Acceptance criteria
1. Inactive hitbox overlapping a hurtbox: health unchanged.
2. Active hitbox: exactly one hit per activation even if it stays overlapping for many frames.
2b. Target leaves and re-enters the hitbox during ONE activation: still one hit (`area_entered` fires again on
    re-entry; only the per-activation hit list stops it).
3. Deactivate + activate again: hits again.
4. Same team: no damage.
5. Lethal hit: `died` emitted once, health clamps at 0, later hits ignored.
6. In `arena.tscn`, the player's `attack()` near the dummy brings it from 100 to 75.

## Tests and commands
```
godot --headless --editor --quit --path .                       # first run: builds the class cache
godot --headless --path . --script res://tests/proof_combat_components.gd             # expect END PASS, exit 0
godot --headless --path . --script res://tests/proof_combat_components.gd -- --sabotage # expect END FAIL, exit 1 (sabotage = every hitbox, including the player's sword, deals 0)
```

## Known problems and recovery
- `Identifier "HealthComponent" not declared` on a fresh clone → class cache missing: run the `--editor --quit` line.
- Hits counted twice → hit list not cleared/kept per activation, or two hurtboxes on the same actor.
- "Function blocked during in/out signal" → `monitoring` set directly in a callback; use `set_deferred`.
- Player hits itself → the sword (mask 4) does overlap the player's own hurtbox; only the shared team 0 stops it.
  Check that the SwordHitbox and the player's HurtboxComponent have the same `team`.
