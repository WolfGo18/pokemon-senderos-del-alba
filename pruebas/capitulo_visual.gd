extends SceneTree
const P = preload("res://scripts/pokemon_individual.gd")
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var game = load("res://pruebas/capitulo_fixture.gd").new()
	root.add_child(game)
	game.music.stop()
	DirAccess.make_dir_recursive_absolute("res://pruebas/capturas_capitulo")
	await snap("inicio")
	game._begin()
	game.starter = "Bulbasaur"
	game.team = [P.create("Bulbasaur", 12), P.create("Squirtle", 8)]
	game.active = 0
	game.hp = game.team[0].hp
	for zone in range(5):
		game.area = zone
		game._layout()
		game._update_ui()
		await snap("mapa_" + str(zone))
	game.interior = "Gimnasio Aurora"
	game.player = Vector2(480, 390)
	game._layout()
	await snap("interior")
	game._trainer_battle("Líder Aurora")
	await snap("combate")
	game._show_team()
	await snap("equipo")
	game.team_dialog.hide()
	game.effect.stop()
	game.music.stop()
	game.queue_free()
	await create_timer(0.1).timeout
	quit()
func snap(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://pruebas/capturas_capitulo/" + name + ".png")
