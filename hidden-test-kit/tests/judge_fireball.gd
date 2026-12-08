extends SceneTree
## Hidden test for a fireball that follows specs/FIREBALL_SPEC.md. Never show this file to the AI that builds the ball.
## Copy tests/ into your project (res://tests/), edit tests/judge_adapter.gd, then:
##   godot --headless --path YOUR_PROJECT --fixed-fps 60 --script res://tests/judge_fireball.gd
##   ... -- --sabotage     (negative control: damage = 0, the hit checks MUST fail)
const A := preload("res://tests/judge_adapter.gd")
var ok := true
var sab := false

func _initialize() -> void: _run.call_deferred()

func check(n: String, pass_: bool, v: Variant) -> void:
	ok = ok and pass_
	print("[JUDGE] %s: %s %s" % [n, "PASS" if pass_ else "FAIL", str(v)])

func world() -> Node3D:
	var w := Node3D.new()
	root.add_child(w)
	return w

func target(w: Node3D, z: float) -> Node:
	var d := A.make_target()
	w.add_child(d)
	d.global_position = Vector3(0, 0, z)
	return d

func lost(d: Node) -> float: return A.TARGET_HP - A.health(d)

func fire(w: Node3D, speed: float, team := 0) -> Node3D:
	var b := A.make_ball()
	A.setup_ball(b, speed, team, sab)
	b.position = Vector3(0, 1.1, 0)
	w.add_child(b)
	A.launch_ball(b)
	return b

func wait(sec: float) -> void:
	for i in int(sec * 60): await physics_frame

func _run() -> void:
	sab = "--sabotage" in OS.get_cmdline_user_args()
	await wait(0.2)
	# 1 + 4. a target in the path loses exactly DAMAGE, once, at 7 speeds x 34 distances (238 shots)
	for sp in [14.0, 75.0, 90.0, 105.0, 120.0, 150.0, 200.0]:
		var miss := 0
		for k in 34:                       # tunnelling depends on where the frames fall: move the target 10 cm each time
			var w := world(); var d := target(w, -5.0 - k * 0.1)
			await wait(0.1)
			fire(w, sp)
			await wait(0.9)
			if not is_equal_approx(lost(d), A.DAMAGE): miss += 1
			w.queue_free(); await wait(0.1)
		check("speed %d hits once" % sp, miss == 0, "%d/34 ok" % [34 - miss])
	# 2. same team
	var w := world(); var d := target(w, -6)
	A.set_team(d, 0)
	var behind := target(w, -9)
	await wait(0.1); fire(w, 14.0); await wait(1.2)
	check("same team untouched", is_zero_approx(lost(d)), lost(d))
	check("same team does not stop it", is_equal_approx(lost(behind), A.DAMAGE), lost(behind))
	w.queue_free(); await wait(0.1)
	# 3. wall
	w = world(); d = target(w, -6)
	var wall := StaticBody3D.new(); var cs := CollisionShape3D.new(); cs.shape = BoxShape3D.new()
	(cs.shape as BoxShape3D).size = Vector3(4, 4, 0.3); wall.add_child(cs); wall.position = Vector3(0, 1, -3); w.add_child(wall)
	await wait(0.1); fire(w, 14.0); await wait(1.2)
	check("wall stops it", is_zero_approx(lost(d)), lost(d))
	w.queue_free(); await wait(0.1)
	# 5. cleanup
	w = world(); d = target(w, -5); await wait(0.1)
	var b: Variant = fire(w, 14.0)
	await wait(2.5)
	check("gone after impact", not is_instance_valid(b), is_instance_valid(b))
	w.queue_free(); await wait(0.1)
	w = world(); b = fire(w, 14.0); await wait(8.0)
	check("gone after lifetime", not is_instance_valid(b), is_instance_valid(b))
	w.queue_free(); await wait(0.1)
	# 7. input
	check("cast action on F", _has_f(), InputMap.has_action("cast"))
	print("[JUDGE] END %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)

func _has_f() -> bool:
	if not InputMap.has_action("cast"): return false
	for e in InputMap.action_get_events("cast"):
		if e is InputEventKey and (e.physical_keycode == KEY_F or e.keycode == KEY_F): return true
	return false
