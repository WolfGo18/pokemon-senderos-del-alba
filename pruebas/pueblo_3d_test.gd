extends SceneTree
var game: Node3D
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, message: String) -> void:
	if value: print("PASS: ",message)
	else:
		push_error(message)
		failures += 1

func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func frames(count: int) -> void:
	for i in count: await physics_frame

func run() -> void:
	game = load("res://escenas/pueblo_3d.tscn").instantiate()
	root.add_child(game)
	await frames(40)
	check(game.player.is_on_floor(),"El entrenador pisa el suelo")
	check(game.limbs.size()==4 and game.limbs.all(func(n): return is_instance_valid(n)),"Cuatro articulaciones importadas de Blender")
	var start: Vector3 = game.player.position
	key(KEY_D,true)
	await frames(30)
	key(KEY_D,false)
	check(game.player.position.x > start.x + 1,"Teclado mueve al entrenador")
	check(absf(game.limbs[0].rotation.x)>.01,"Animacion de caminar activa")
	game.player.position = Vector3(-6,.1,-.8)
	await frames(5)
	key(KEY_W,true)
	await frames(60)
	key(KEY_W,false)
	check(game.player.position.z > -1.65,"La casa bloquea el paso")
	check(game._nearby()=="Tu casa","Interaccion frente a la puerta")
	key(KEY_E,true)
	key(KEY_E,false)
	await frames(3)
	check(game.paused and game.dialog.visible,"E abre el dialogo")
	key(KEY_ESCAPE,true)
	key(KEY_ESCAPE,false)
	await frames(3)
	check(not game.paused,"Esc cierra el dialogo")
	game.player.position = Vector3(13.4,.1,2)
	key(KEY_D,true)
	await frames(60)
	key(KEY_D,false)
	check(game.player.position.x < 14,"Limite del mapa mantiene al jugador dentro")
	game.player.position = Vector3(0,.1,4.8)
	await frames(40)
	if DisplayServer.get_name() != "headless":
		DirAccess.make_dir_recursive_absolute("res://pruebas/capturas_3d")
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://pruebas/capturas_3d/pueblo.png")
		key(KEY_V,true)
		key(KEY_V,false)
		await create_timer(2).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://pruebas/capturas_3d/vista_aerea.png")
		check(game.overview,"Vista aerea con V")
	game.queue_free()
	await process_frame
	print("PUEBLO_3D: ","PASS" if failures==0 else "FAIL")
	quit(failures)
