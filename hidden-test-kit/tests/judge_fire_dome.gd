extends SceneTree
## Hidden test for a fire dome that follows specs/FIRE_DOME_SPEC.md. Never show this file to the AI that builds the dome.
##   godot --headless --path YOUR_PROJECT --fixed-fps 60 --script res://tests/judge_fire_dome.gd [-- --sabotage]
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

func target(w: Node3D, dist: float, ang: float) -> Node:
	var d := A.make_target()
	w.add_child(d)
	d.global_position = Vector3(cos(ang) * dist, 0, sin(ang) * dist)
	return d

func lost(d: Node) -> float: return A.TARGET_HP - A.health(d)

func cast(w: Node3D, team := 0) -> Node3D:
	var s := A.make_dome()
	A.setup_dome(s, team, sab)
	s.position = Vector3.ZERO
	w.add_child(s)
	return s

func wait(sec: float) -> void:
	for i in int(ceil(sec * Engine.physics_ticks_per_second)): await physics_frame

func _run() -> void:
	sab = "--sabotage" in OS.get_cmdline_user_args()
	await wait(0.2)
	var want: float = A.DAMAGE
	# 1. inside the radius: 34 distances x angles, one target alone each time
	var miss := 0
	for k in 34:
		var w := world(); var d := target(w, 0.8 + k * 0.15, k * 0.7)
		await wait(0.1); cast(w); await wait(1.5)
		if not is_equal_approx(lost(d), want): miss += 1
		w.queue_free(); await wait(0.1)
	check("inside radius loses damage once", miss == 0, "%d/34 ok" % [34 - miss])
	# 1b. many targets at once (each hit once, nobody twice)
	var w := world(); var many := []
	for k in 8: many.append(target(w, 1.5 + k * 0.55, k * 0.785))
	await wait(0.1); cast(w); await wait(1.5)
	var got := many.map(func(d): return lost(d))
	check("8 targets at once, each once", got.all(func(x): return is_equal_approx(x, want)), got)
	w.queue_free(); await wait(0.1)
	# 2. outside the radius
	w = world(); var far := []
	for k in 6: far.append(target(w, 7.0 + k * 0.4, k * 1.05))
	await wait(0.1); cast(w); await wait(1.5)
	got = far.map(func(d): return lost(d))
	check("outside radius untouched", got.all(func(x): return is_zero_approx(x)), got)
	w.queue_free(); await wait(0.1)
	# 3. same team
	w = world(); var ally := target(w, 3.0, 0.0); A.set_team(ally, 0)
	var foe := target(w, 3.0, PI)
	await wait(0.1); cast(w, 0); await wait(1.5)
	check("same team untouched", is_zero_approx(lost(ally)), lost(ally))
	check("enemy next to ally still hit", is_equal_approx(lost(foe), want), lost(foe))
	w.queue_free(); await wait(0.1)
	# 4. wall between centre and target
	w = world(); var hid := target(w, 4.0, 0.0)
	var wall := StaticBody3D.new(); var cs := CollisionShape3D.new(); cs.shape = BoxShape3D.new()
	(cs.shape as BoxShape3D).size = Vector3(0.3, 4, 4); wall.add_child(cs); wall.position = Vector3(2.0, 1, 0); w.add_child(wall)
	var open := target(w, 4.0, PI)
	await wait(0.1); cast(w); await wait(1.5)
	check("wall protects target", is_zero_approx(lost(hid)), lost(hid))
	check("target without wall hit", is_equal_approx(lost(open), want), lost(open))
	w.queue_free(); await wait(0.1)
	# 5. slow physics: 10 frames per second, the edge must not skip anyone
	Engine.physics_ticks_per_second = 10
	miss = 0
	for k in 12:
		w = world(); var d := target(w, 0.8 + k * 0.42, k * 0.9)
		await wait(0.2); cast(w); await wait(1.5)
		if not is_equal_approx(lost(d), want): miss += 1
		w.queue_free(); await wait(0.2)
	check("10 fps: still hits", miss == 0, "%d/12 ok" % [12 - miss])
	Engine.physics_ticks_per_second = 60
	# 6. frees itself within 3 s, finished once
	w = world(); var s := cast(w); var n := [0]
	s.finished.connect(func(): n[0] += 1)
	await wait(3.0)
	check("gone within 3 s", not is_instance_valid(s), is_instance_valid(s))
	check("finished emitted once", n[0] == 1, n[0])
	w.queue_free(); await wait(0.1)
	# 7. input
	var f := false
	if InputMap.has_action("cast"):
		for e in InputMap.action_get_events("cast"):
			if e is InputEventKey and (e.physical_keycode == KEY_F or e.keycode == KEY_F): f = true
	check("cast action on F", f, InputMap.has_action("cast"))
	print("[JUDGE] END %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)
