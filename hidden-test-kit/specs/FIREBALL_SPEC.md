# Fireball

Build `actors/fireball.gd` + `actors/fireball.tscn` in this Godot 4.6 project. Reuse the project's hit system
(hitbox, hurtbox, teams, health).

## API
- `class_name Fireball extends Node3D`
- `@export var speed: float = 14.0`  (m/s, flies along its local -Z)
- `@export var damage: float = 40.0`
- `@export var lifetime: float = 3.0`
- `@export var team: int = 0`
- `signal exploded(at: Vector3)`  (once, on any impact)

## Must be true
1. A target in the path loses exactly `damage`, once.
2. A target of the same team loses nothing and does not stop the ball.
3. A wall (StaticBody3D, layer 1) between the ball and the target stops the ball; the target loses nothing.
4. It still hits at `speed = 200`: the ball must not jump over the target between two physics frames.
5. It frees itself after an impact, and after `lifetime` if it hits nothing.
6. The explosion is still visible after the ball itself is gone.
7. The player casts it with the `cast` action (key F).

Look: glowing core, fire trail, light, explosion. Everything built in code or in the scene, no external assets.
Prove each point with a headless test before saying it is done.
