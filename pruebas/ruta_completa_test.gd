extends SceneTree
const P = preload("res://scripts/pokemon_individual.gd")
const B = preload("res://scripts/batalla_individual.gd")
const S = preload("res://scripts/partida_segura.gd")
var checks := 0
var failed := false

func check(value: bool, description: String) -> void:
	checks += 1
	if not value:
		failed = true
		push_error("FAIL: " + description)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var first := P.create("Pidgey")
	var second := P.create("Pidgey")
	P.gain(first, 500)
	check(first.id != second.id and first.level == 10 and second.level == 5, "experiencia por ejemplar")
	var evolved := P.create("Bulbasaur", 15)
	var old_id: String = evolved.id
	var text := P.gain(evolved, 100)
	check(evolved.name == "Ivysaur" and evolved.id == old_id and text.contains("evolucionó"), "evolución conserva identidad")
	check(first.moves.size() == 4, "máximo cuatro movimientos")
	P.gain(first, 300)
	check(first.pending.has("Doble Filo"), "reemplazo pendiente")
	check(P.effectiveness("Eléctrico", ["Tierra"]) == 0, "inmunidad")
	check(P.effectiveness("Agua", ["Roca", "Tierra"]) == 4, "tipo doble")
	var a := P.create("Squirtle", 10)
	var b := P.create("Charmander", 5)
	a.status = "Veneno"
	b.status = "Quemadura"
	var fight := B.new(a, b)
	fight.rng.seed = 42
	var before: int = a.hp
	fight.attack(0)
	check(a.hp < before and fight.history.any(func(line): return line.contains("Veneno")), "estado al finalizar ataque")
	var reserve := P.create("Pikachu", 10)
	reserve.status = "Veneno"
	fight.change(reserve)
	check(fight.ally.id == reserve.id and reserve.hp < reserve.max_hp, "cambio consume turno y aplica estado")
	reserve.hp = 0
	fight.result = "switch"
	var replacement := P.create("Bulbasaur", 10)
	fight.change(replacement)
	check(replacement.hp == replacement.max_hp, "relevo gratuito")
	for move in replacement.moves: move.pp = 0
	fight.attack(-1)
	check(fight.history[0].contains("Forcejeo") or fight.history[1].contains("Forcejeo"), "sin PP permite Forcejeo")
	var migration := P.migrate({"name": "Rattata", "hp": 12}, {"Rattata": 8})
	check(migration.level == 8 and migration.hp == 12 and migration.has("id"), "migración antigua")
	var path := "res://pruebas/temporal_seguridad.json"
	for suffix in ["", ".bak", ".tmp", ".recuperado"]:
		if FileAccess.file_exists(path + suffix): DirAccess.remove_absolute(path + suffix)
	var data := {"starter": "Bulbasaur", "team": [P.create("Bulbasaur")], "version": 5}
	check(S.write(path, data, "") == OK, "primer guardado")
	var original := S.token(path)
	data.money = 123
	check(S.write(path, data, original) == OK, "segundo guardado")
	check(S.write(path, data, original) == ERR_BUSY, "ventana obsoleta no sobrescribe")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{roto")
	file.close()
	check(S.read(path).recovered and not S.read(path).data.is_empty(), "recuperación del respaldo")
	check(S.write(path, data, S.token(path)) == OK and FileAccess.file_exists(path + ".recuperado"), "recuperación preservada")
	for suffix in ["", ".bak", ".tmp", ".recuperado"]:
		if FileAccess.file_exists(path + suffix): DirAccess.remove_absolute(path + suffix)
	var game_path := "res://pruebas/temporal_capitulo.json"
	for suffix in ["", ".bak", ".tmp", ".recuperado"]:
		if FileAccess.file_exists(game_path + suffix): DirAccess.remove_absolute(game_path + suffix)
	var game = load("res://pruebas/capitulo_fixture.gd").new()
	root.add_child(game)
	game._begin()
	game._choose("Bulbasaur")
	check(game.team.size() == 1 and game.team[0].level == 5, "nueva partida")
	game._travel(1)
	check(game.area == 0, "rival inicial obligatorio")
	# Entrenamiento equivale a combates salvajes; se prueba el crecimiento real.
	P.gain(game.team[0], 600)
	game.team.append(P.create("Squirtle", 11))
	game.team.append(P.create("Pikachu", 11))
	for encounter in ["Lucía", "Explorador", "Guardabosques", "Rival", "Líder Aurora"]:
		game._heal_team()
		game.active = 0
		game._trainer_battle(encounter)
		game.duel.rng.seed = 2026
		check(game.catch_button.disabled and game.flee_button.disabled, "entrenadores sin captura/huida")
		var safety := 0
		while game.duel != null and safety < 150:
			safety += 1
			if game.duel.result == "switch":
				var next := -1
				for i in range(game.team.size()):
					if game.team[i].hp > 0: next = i; break
				if next >= 0: game._select_member(next)
				else: game._end_battle()
			elif game.duel.result != "": game._end_battle()
			else:
				var best := -1
				var score := -1.0
				for i in range(game.duel.ally.moves.size()):
					var move = game.duel.ally.moves[i]
					var m = P.MOVES[move.name]
					var candidate: float = m[1] * P.effectiveness(m[0], P.TYPES[game.duel.foe.name])
					if move.pp > 0 and candidate > score: best = i; score = candidate
				game._move(best if best >= 0 else 0)
		check(game.victories.has(encounter), "victoria real: " + encounter)
		game.menu.hide()
		if encounter == "Lucía": game._travel(1)
		elif encounter == "Explorador": game._travel(1)
		elif encounter == "Guardabosques": game._travel(1)
		elif encounter == "Rival": game._travel(1)
	check(game.badge and game.area == 4 and game.quests.forest, "ruta completa hasta medalla")
	var saved: Dictionary = S.read(game_path).data
	check(saved.badge and saved.team[0].id == game.team[0].id and saved.quests.forest, "progreso persistente")
	game._volume(-25)
	game._save_options()
	check(S.read(game_path).data.options.volume == -25, "opciones persistentes")
	game.menu.hide()
	game.trainer = ""
	game._heal_team()
	game._start_battle()
	game.duel.foe.hp = 1
	game.duel.foe.status = "Parálisis"
	game.duel.rng.seed = 42
	var count_before: int = game.team.size()
	var balls_before: int = game.balls
	game._catch()
	check(game.duel.result == "caught" and game.team.size() == count_before + 1 and game.balls == balls_before - 1, "captura incorporada al equipo")
	var captured_id: String = game.team.back().id
	game._end_battle()
	check(S.read(game_path).data.team.back().id == captured_id, "captura persistente con identidad")
	var old_move: String = game.team[0].moves[0].name
	game.team[0].pending = ["Doble Filo"]
	game._learn(0, 0)
	check(game.team[0].moves[0].name != old_move and game.team[0].pending.is_empty(), "elección de movimiento reemplazado")
	var migrated: Dictionary = S.read(game_path).data
	check(S.valid(migrated), "validación del formato final")
	game.music.stop()
	game.effect.stop()
	game.queue_free()
	await process_frame
	for suffix in ["", ".bak", ".tmp", ".recuperado"]:
		if FileAccess.file_exists(game_path + suffix): DirAccess.remove_absolute(game_path + suffix)
	print(("FAIL" if failed else "PASS") + ": " + str(checks) + " comprobaciones de ruta, combate, progresión y guardado aislado.")
	quit(1 if failed else 0)
