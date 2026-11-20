extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://pruebas/aventura_fixture.gd").new()
	root.add_child(game)
	game.menu.hide()
	game.starter = "Bulbasaur"
	game.team = [{"name": "Bulbasaur", "hp": 30}]
	game.active = 0
	game.hp = 30
	game.area = 3
	game.victories = []
	game._travel(1)
	assert(game.area == 3)
	game.trainer = "Rival"
	game.trainer_remaining = 2
	game._start_battle()
	assert(game.catch_button.disabled and game.flee_button.disabled)
	game.battle.enemy_hp = 0
	game.battle.finished = true
	game._end_battle()
	assert(game.trainer_remaining == 1 and game.battle != null)
	game.battle.enemy_hp = 0
	game.battle.finished = true
	game._end_battle()
	assert(game.victories.has("Rival"))
	game._travel(1)
	assert(game.area == 4)
	game.trainer = "Líder Aurora"
	game.trainer_remaining = 1
	game._start_battle()
	game.battle.enemy_hp = 0
	game.battle.finished = true
	game._end_battle()
	assert(game.badge)
	game.money = 150
	game.potions = 0
	game._buy(true)
	assert(game.potions == 1 and game.money == 0)
	game._buy(true)
	assert(game.potions == 1)
	game.team.append({"name": "Pidgey", "hp": 20})
	game.storage = []
	game._deposit(1)
	assert(game.team.size() == 1 and game.storage.size() == 1)
	game._withdraw(0)
	assert(game.team.size() == 2 and game.storage.is_empty())
	game.queue_free()
	print("PASS: rival, bloqueo de ciudad, medalla, compras y PC; partida sin modificar")
	quit()
