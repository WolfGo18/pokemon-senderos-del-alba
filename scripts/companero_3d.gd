extends CharacterBody3D
## Follows the trainer's traversed positions, rather than cutting across buildings.
const FIT = preload("res://scripts/modelo_importado.gd")
var target: CharacterBody3D
var visual: Node3D
var animator: AnimationPlayer
var route: Array[Vector3] = []
var last_sample := Vector3.ZERO
var still_time := 0.0
var motion := "idle"
var frozen := false
const CLIPS = {"idle":"model_skeleton|001aidle", "walk":"model_skeleton|001walk", "run":"model_skeleton|001run"}

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = .22
	capsule.height = .7
	shape.shape = capsule
	shape.position.y = .35
	add_child(shape)
	visual = load("res://recursos/externos/bulbasaur/bulbasaur_godot.glb").instantiate()
	add_child(visual)
	# Imported bounds include the extended vine geometry, beyond the visible idle body.
	FIT.fit(visual,2.7)
	animator = FIT.animate(visual,CLIPS.idle)
	for clip in CLIPS.values(): animator.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	last_sample = target.position
	route.append(last_sample)

func _physics_process(delta: float) -> void:
	var sample := target.position
	sample.y = position.y
	if sample.distance_to(last_sample) > .16:
		route.append(sample)
		last_sample = sample
	# Teleports of the player (test/reset) reset the trail too.
	if position.distance_to(target.position) > 25:
		position = target.position
		route.clear()
	var distance := Vector2(position.x-target.position.x,position.z-target.position.z).length()
	while not route.is_empty() and Vector2(position.x-route[0].x,position.z-route[0].z).length() < .18:
		route.pop_front()
	var move := Vector3.ZERO
	if not frozen and not route.is_empty() and (distance > 1.25 or route.size()>12):
		move = route[0] - position
		move.y = 0
		var speed := 5.8 if distance > 3.0 or route.size()>25 else 3.5
		move = move.normalized() * minf(speed,move.length()/maxf(delta,.001))
	velocity.x = move.x
	velocity.z = move.z
	if not is_on_floor(): velocity.y -= 18*delta
	else: velocity.y = 0
	var previous := position
	move_and_slide()
	var actual_speed := Vector2(position.x-previous.x,position.z-previous.z).length()/maxf(delta,.001)
	if actual_speed > .1:
		visual.rotation.y = lerp_angle(visual.rotation.y,atan2(move.x,move.z),minf(10*delta,1))
		still_time = 0
	else: still_time += delta
	var next := "run" if actual_speed > 4 else ("walk" if actual_speed > .1 else "idle")
	if next != motion:
		motion = next
		animator.play(CLIPS[motion],.18)
	# Avoid an unbounded trail while paused or blocked. Keep recent path for recovery.
	if route.size() > 400: route = route.slice(route.size()-400)
	if position.y < -3:
		position = target.position
		route.clear()
