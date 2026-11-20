extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://pruebas/mundo_fixture.gd").new()
	root.add_child(game)
	game._begin()
	game.area = 0
	game._layout()
	assert(game.obstacles.size() == 3)
	game.interior = "Laboratorio"
	game._layout()
	assert(game.obstacles.size() == 1)
	game.starter = ""
	game._service()
	assert(game.choosing)
	game._choose("Squirtle")
	assert(game.team[0].name == "Squirtle")
	game.interior = "Centro Pokémon"
	game.team[0].hp = 1
	game.team[0].pp = 0
	game._service()
	assert(game.team[0].hp == 30 and game.team[0].pp == 15)
	game.interior = ""
	game.area = 2
	game._layout()
	assert(game.obstacles[0].position.x == 80)
	game.music.stop()
	game.effect.stop()
	game.queue_free()
	await process_frame
	print("PASS: menú, escenarios, laboratorio, inicial y curación interior")
	quit()
