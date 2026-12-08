extends RefCounted
## The ONLY file you edit: it tells the hidden tests how to build things in YOUR project.
## Ready for Playproof Combat Core (and the starter in the videos). Other projects: change the paths and names below.

const DAMAGE := 40.0        # the damage you asked for in the spec
const TARGET_HP := 100.0    # a fresh target's health

# --- fireball (specs/FIREBALL_SPEC.md) ---
static func make_ball() -> Node3D:
	return load("res://actors/fireball.tscn").instantiate()

static func setup_ball(ball: Node3D, speed: float, team: int, sabotage: bool) -> void:
	ball.speed = speed
	ball.team = team
	if sabotage: ball.damage = 0.0      # negative control: every hit check must FAIL

## Called right after the ball enters the tree. The ball must fly along -Z from where it is.
static func launch_ball(_ball: Node3D) -> void:
	pass

# --- fire dome (specs/FIRE_DOME_SPEC.md) ---
static func make_dome() -> Node3D:
	return load("res://actors/fire_dome.tscn").instantiate()

static func setup_dome(dome: Node3D, team: int, sabotage: bool) -> void:
	dome.team = team
	if sabotage: dome.damage = 0.0

# --- targets ---
static func make_target() -> Node3D:
	return load("res://actors/training_dummy.tscn").instantiate()

static func health(target: Node) -> float:
	return target.get_node("HealthComponent").current_health

static func set_team(target: Node, team: int) -> void:
	target.get_node("HurtboxComponent").team = team
