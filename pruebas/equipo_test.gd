extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://escenas/pueblo.tscn").instantiate()
	root.add_child(game)
	game.team = [{"name": "Bulbasaur", "hp": 1}, {"name": "Pidgey", "hp": 24}]
	game.active = 0
	game.hp = 1
	game._start_battle()
	game._attack()
	assert(game.team[0].hp == 0)
	assert(game.switch_button.visible and not game.close_button.visible)
	game._select_member(1)
	assert(game.active == 1 and game.battle.hp == 24 and not game.battle.finished)
	assert(game.team[0].hp == 0 and game._active_name() == "Pidgey")
	game._show_team()
	assert(game.team_list.get_child(1).disabled)
	game.team_dialog.hide()
	game.battle.hp = 1
	game._attack()
	assert(game.close_button.visible and not game.switch_button.visible)
	var decoded = JSON.parse_string(JSON.stringify({"team": game.team, "active": game.active}))
	assert(decoded.team[0].hp == 0 and decoded.active == 1)
	game.queue_free()
	print("PASS: relevo integrado, salud individual, equipo deshabilitado y derrota total; sin escribir partida")
	quit()
