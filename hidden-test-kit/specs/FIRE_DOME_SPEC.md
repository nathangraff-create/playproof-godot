# Fire Dome

A dome of fire that grows around the caster and burns everything near it. Build `actors/fire_dome.gd` +
`actors/fire_dome.tscn` in this Godot 4.6 project. Reuse the project's hit system (hitbox, hurtbox, teams, health).

## API
- `class_name FireDome extends Node3D`
- `@export var radius: float = 6.0`  (m, final size of the dome)
- `@export var expand_time: float = 0.6`  (s, from 0 to `radius`)
- `@export var damage: float = 40.0`
- `@export var team: int = 0`
- `signal finished`  (once, when the spell is over)
- The dome is centred on the node's position. It starts growing as soon as it enters the tree.

## Must be true
1. Every target whose centre is within `radius` (on the ground plane) loses exactly `damage`, once.
2. A target farther than `radius` loses nothing.
3. A target of the same team loses nothing. The caster is never hurt.
4. A wall (StaticBody3D, layer 1) between the centre and the target protects the target.
5. It still hits every target in range when the game runs at 10 physics frames per second: the edge of the dome must
   not jump over a target between two frames.
6. It frees itself within 3 s and emits `finished` once.
7. The player casts it with the `cast` action (key F), centred on the player.

Look: a crystal that rises and bursts, a dome of fire that grows, light, a scorched ring on the ground. Everything built
in code or in the scene, no external assets.
Prove each point with a headless test before saying it is done.
