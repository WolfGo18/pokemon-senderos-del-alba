extends SceneTree
var game: Node3D
var failures := 0
var saw_run := false
func _initialize() -> void: call_deferred("run")
func check(ok: bool, message: String) -> void:
	if ok: print("PASS: ",message)
	else:
		failures += 1
		push_error(message)
func key(code: Key, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()
func frames(n: int) -> void:
	for i in n:
		await physics_frame
		if is_instance_valid(game) and game.companion.motion=="run": saw_run = true
func reach(code: Key, axis: String, limit: float) -> void:
	key(code,true)
	for i in 600:
		await frames(1)
		if game.player.position[axis] <= limit: break
	key(code,false)
	print("RECORRIDO ",game.player.position)
func walk(code: Key, n: int) -> void:
	key(code,true)
	await frames(n)
	key(code,false)
func run() -> void:
	game = load("res://escenas/pueblo_3d.tscn").instantiate()
	root.add_child(game)
	await frames(60)
	var pet = game.companion
	check(pet.animator.has_animation(pet.CLIPS.idle) and pet.animator.has_animation(pet.CLIPS.walk) and pet.animator.has_animation(pet.CLIPS.run),"Animaciones reales de reposo, caminar y correr")
	check(pet.is_on_floor(),"Bulbasaur sobre el suelo")
	var before: Vector3 = pet.position
	await reach(KEY_W,"z",2)
	check(pet.position.distance_to(before)>1,"Sigue al entrenador")
	check(pet.motion=="walk" or pet.motion=="run","Usa animacion de desplazamiento")
	key(KEY_SHIFT,true)
	await reach(KEY_A,"x",-6)
	key(KEY_SHIFT,false)
	check(saw_run,"Corre para alcanzar al entrenador")
	# Approach the house, then walk around its front corner along the same trail.
	await reach(KEY_W,"z",-1.4)
	await reach(KEY_A,"x",-9.2)
	await reach(KEY_W,"z",-4.5)
	await frames(180)
	check(game.player.position.x < -8.7 and game.player.position.z < -3,"Recorrido alcanza el lateral de la casa")
	check(pet.position.distance_to(game.player.position)<1.8,"Llega tras rodear la casa")
	check(pet.motion=="idle","Descansa cuando el entrenador se detiene")
	check(pet.position.y>-.1 and pet.position.y<.3,"Sin hundirse en el terreno")
	game._show_dialog("Pausa de prueba")
	await frames(2)
	before = pet.position
	await frames(30)
	check(pet.position.distance_to(before)<.05,"Respeta los dialogos")
	game._close_dialog()
	# Deterministic presentation, independent of route-test final positions.
	game.player.position = Vector3(0,.1,3.5)
	game.model.rotation.y = 0
	pet.position = Vector3(1,.1,4.4)
	pet.route.clear()
	pet.last_sample = game.player.position
	pet.visual.rotation.y = 0
	game.zoom = 12
	await frames(90)
	if DisplayServer.get_name()!="headless":
		DirAccess.make_dir_recursive_absolute("res://pruebas/capturas_3d")
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://pruebas/capturas_3d/bulbasaur.png")
	game.queue_free()
	await process_frame
	print("COMPANERO_3D: ","PASS" if failures==0 else "FAIL")
	quit(failures)
