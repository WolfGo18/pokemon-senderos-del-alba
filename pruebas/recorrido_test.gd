extends SceneTree
var failed := false
func _initialize() -> void: call_deferred("run")
func verify(value: bool, label: String) -> void:
	if not value: failed = true; push_error(label)
func key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()
func run() -> void:
	var path := "res://pruebas/temporal_capitulo.json"
	for suffix in ["", ".bak"]:
		if FileAccess.file_exists(path + suffix): DirAccess.remove_absolute(path + suffix)
	var game = load("res://pruebas/capitulo_fixture.gd").new()
	root.add_child(game)
	game._begin()
	await process_frame
	game.player = Vector2(480, 315)
	key(KEY_E, true)
	await process_frame
	key(KEY_E, false)
	verify(game.interior == "Laboratorio", "puerta del laboratorio")
	game.player = Vector2(480, 295)
	key(KEY_E, true)
	await process_frame
	key(KEY_E, false)
	verify(game.choosing, "interacción con profesor")
	game._choose("Charmander")
	game.player = Vector2(480, 450)
	key(KEY_E, true)
	await process_frame
	key(KEY_E, false)
	verify(game.interior == "", "salida interior")
	game.victories.append("Lucía")
	game.player = Vector2(900, 337)
	key(KEY_D, true)
	await process_frame
	for i in range(10): game._process(0.05)
	key(KEY_D, false)
	verify(game.area == 1 and game.player.x < 200, "salida caminando al este")
	game.player = Vector2(70, 337)
	game.transition_delay = 0
	key(KEY_A, true)
	await process_frame
	for i in range(10): game._process(0.05)
	key(KEY_A, false)
	verify(game.area == 0, "regreso caminando al oeste")
	game.player = Vector2(480, 315)
	key(KEY_W, true)
	await process_frame
	for i in range(20): game._process(0.05)
	key(KEY_W, false)
	verify(game.player.y >= 302, "colisión del edificio")
	game.music.stop()
	game.queue_free()
	await process_frame
	for suffix in ["", ".bak"]:
		if FileAccess.file_exists(path + suffix): DirAccess.remove_absolute(path + suffix)
	print("FAIL: recorrido" if failed else "PASS: puertas, profesor, salidas caminando y colisiones con eventos de teclado")
	quit(1 if failed else 0)
