extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://pruebas/mundo_fixture.gd").new()
	root.add_child(game)
	game._begin()
	game.starter = "Bulbasaur"
	game.team = [{"name": "Bulbasaur", "hp": 30}]
	game.active = 0
	game.hp = 30
	DirAccess.make_dir_recursive_absolute("res://pruebas/capturas")
	for zone in range(5):
		game.area = zone
		game._layout()
		game._update_ui()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://pruebas/capturas/zona_" + str(zone) + ".png")
	game._start_battle()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://pruebas/capturas/combate.png")
	game.music.stop()
	game.effect.stop()
	game.queue_free()
	await process_frame
	quit()
