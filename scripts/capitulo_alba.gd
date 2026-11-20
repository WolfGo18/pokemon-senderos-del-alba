extends "res://scripts/mundo.gd"
const P = preload("res://scripts/pokemon_individual.gd")
const Combat = preload("res://scripts/batalla_individual.gd")
const Saves = preload("res://scripts/partida_segura.gd")
var duel: RefCounted
var moves_grid: GridContainer
var hp_bars: Array[ProgressBar] = []
var chapter_ready := false
var read_cache: Dictionary = {}
var file_token := ""
var recovered := false
var quests: Dictionary = {"forest": false, "item": false, "intro": false}
var options: Dictionary = {"volume": -14.0, "fullscreen": false}
var remaining_foes: Array = []
var outcome_text := ""
var transition_delay := 0.0
var walking := false
var action_busy := false
var learnt_modal := false
var npc_name := "Lucía"
var new_game_dialog: ConfirmationDialog

func _save_path() -> String:
	return SAVE_PATH

func _load_data() -> Dictionary:
	if read_cache.is_empty():
		var value := Saves.read(_save_path())
		read_cache = value.data
		recovered = value.recovered
		file_token = Saves.token(_save_path())
	return read_cache

func _ready() -> void:
	super._ready()
	var data := _load_data()
	team.clear()
	storage.clear()
	var ids := {}
	for member in data.get("team", []):
		var p := P.migrate(member, data.get("levels", {}))
		if ids.has(p.id): p.id = Crypto.new().generate_random_bytes(12).hex_encode()
		ids[p.id] = true
		team.append(p)
	for member in data.get("storage", []):
		if member is Dictionary and P.TYPES.has(member.get("name", "")):
			var p := P.migrate(member, data.get("levels", {}))
			if ids.has(p.id): p.id = Crypto.new().generate_random_bytes(12).hex_encode()
			ids[p.id] = true
			storage.append(p)
	active = clampi(active, 0, maxi(0, team.size() - 1))
	quests.merge(data.get("quests", {}), true)
	options.merge(data.get("options", {}), true)
	money = clampi(money, 0, 999999)
	potions = clampi(potions, 0, 999)
	balls = clampi(balls, 0, 999)
	music.volume_db = clampf(float(options.volume), -40, 0)
	music.stream_paused = music.volume_db <= -40
	if options.fullscreen and DisplayServer.get_name() != "headless": DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	if not team.is_empty():
		if team[active].hp == 0:
			for i in range(team.size()):
				if team[i].hp > 0: active = i; break
		if team[active].hp == 0: _heal_team()
		hp = team[active].hp
	# Dos movimientos antiguos se sustituyen por una cuadrícula de hasta cuatro.
	attack_button.hide()
	special_button.hide()
	var column := attack_button.get_parent()
	moves_grid = GridContainer.new()
	moves_grid.columns = 2
	column.add_child(moves_grid)
	column.move_child(moves_grid, 1)
	for i in range(4):
		var button := Button.new()
		button.custom_minimum_size = Vector2(332, 38)
		button.pressed.connect(_move.bind(i))
		moves_grid.add_child(button)
	for i in range(2):
		var bar := ProgressBar.new()
		bar.position = Vector2(30, 95 + i * 31)
		bar.size = Vector2(380, 12)
		bar.show_percentage = false
		# Un Node2D evita que el contenedor cambie las coordenadas.
		var anchor := Node2D.new()
		battle_panel.add_child(anchor)
		anchor.add_child(bar)
		hp_bars.append(bar)
	battle_panel.position = Vector2(110, 90)
	battle_label.custom_minimum_size.y = 170
	battle_label.add_theme_font_size_override("font_size", 18)
	close_button.text = "Continuar"
	chapter_ready = true
	var menu_scroll := ScrollContainer.new()
	menu_scroll.custom_minimum_size = Vector2(640, 400)
	menu_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	menu.remove_child(menu_items)
	menu.add_child(menu_scroll)
	menu_scroll.add_child(menu_items)
	menu_items.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for bar in hp_bars:
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color("63cf91")
		var empty := StyleBoxFlat.new()
		empty.bg_color = Color("0c1724")
		bar.add_theme_stylebox_override("fill", fill)
		bar.add_theme_stylebox_override("background", empty)
	ally_sprite.scale = Vector2(1.6, 1.6)
	enemy_sprite.scale = Vector2(1.6, 1.6)
	new_game_dialog = ConfirmationDialog.new()
	new_game_dialog.title = "Nueva aventura"
	new_game_dialog.dialog_text = "Se archivará la partida actual antes de comenzar una nueva. ¿Continuar?"
	new_game_dialog.confirmed.connect(_new_game)
	add_child(new_game_dialog)
	_layout()
	_update_ui()
	_start_menu()

func _start_menu() -> void:
	if not chapter_ready: return
	_clear_menu("Pokémon · Senderos del Alba")
	_text("CAPÍTULO 1 · La señal del bosque\nExplora los senderos, ayuda al guardabosques y consigue la Medalla Alba.")
	if recovered: _text("Se recuperó una copia de respaldo válida de tu partida.")
	if starter == "" and FileAccess.file_exists(_save_path()):
		_text("No se pudo leer tu partida ni su respaldo. Los archivos se conservaron.")
		file_token = "NO_SOBRESCRIBIR"
	_button("Continuar" if starter != "" else "Comenzar", _begin)
	if starter != "" or FileAccess.file_exists(_save_path()): _button("Nueva aventura…", func(): new_game_dialog.popup_centered())
	_button("Opciones", _options)
	menu.get_ok_button().text = "Cerrar"

func _begin() -> void:
	started = true
	menu.hide()
	message = _current_goal()
	_update_ui()

func _new_game() -> void:
	if file_token == "NO_SOBRESCRIBIR": file_token = Saves.token(_save_path())
	if Saves.token(_save_path()) != file_token:
		_text("La partida cambió en otra ventana. Vuelve a abrir el juego.")
		return
	if FileAccess.file_exists(_save_path()):
		var archive := _save_path() + ".archivo-" + str(Time.get_unix_time_from_system()).replace(".", "-")
		if DirAccess.copy_absolute(_save_path(), archive) != OK:
			_text("No se pudo archivar. Se conserva la partida actual.")
			return
	starter = ""
	team.clear()
	storage.clear()
	active = 0
	area = 0
	interior = ""
	player = Vector2(460, 440)
	quests = {"forest": false, "item": false, "intro": false}
	seen.clear()
	owned.clear()
	victories.clear()
	badge = false
	money = 500
	potions = 5
	balls = 10
	_layout()
	_begin()

func _current_goal() -> String:
	if starter == "": return "Ve al laboratorio central. E en la puerta y después junto al profesor para elegir tu inicial."
	if not victories.has("Lucía"): return "Tu rival Lucía te espera en Pueblo Alba. Habla con ella (E) antes de salir hacia el este."
	if not quests.forest: return "Sigue el camino al este hasta Bosque Brisa. El guardabosques necesita tu ayuda."
	if not victories.has("Rival"): return "El bosque está a salvo. Sigue al este y desafía a Lucía en Ruta 2."
	if not badge: return "En Ciudad Aurora, entra en el gimnasio central y desafía a la líder."
	return "¡Campeón del Gimnasio Aurora! Primera medalla conseguida. Puedes completar tu Pokédex y entrenar."

func _update_ui() -> void:
	if not chapter_ready:
		super._update_ui()
		return
	info.text = message
	choices.visible = choosing
	status.text = AREAS[area] + (" · " + interior if interior != "" else "") + "   |   $" + str(money) + "   |   Equipo " + str(team.size()) + "/6" + ("   ★ Medalla Alba" if badge else "") + "\nWASD: caminar · E: hablar · T: equipo · M: mochila · J: misión · Esc: opciones · F5: guardar"
	travel.hide()
	queue_redraw()

func _process(delta: float) -> void:
	if not chapter_ready: return
	var old := player
	super._process(delta)
	walking = old.distance_to(player) > 0.1
	transition_delay = maxf(0, transition_delay - delta)
	if started and duel == null and not menu.visible and not team_dialog.visible and not choosing:
		player.y = maxf(player.y, 150)
		if interior == "" and transition_delay == 0 and player.y > 305 and player.y < 370:
			if player.x >= 925: _travel(1)
			elif player.x <= 35: _travel(-1)

func _travel(direction: int) -> void:
	if interior != "" or duel != null: return
	var target := area + direction
	transition_delay = 0.7
	if target < 0 or target > 4: return
	if starter == "" or (area == 0 and direction > 0 and not victories.has("Lucía")):
		message = _current_goal()
	elif area == 2 and direction > 0 and not quests.forest:
		message = "Ayuda al guardabosques antes de abandonar el bosque."
	elif area == 3 and direction > 0 and not victories.has("Rival"):
		message = "Lucía te espera para comprobar tu progreso. Habla con ella."
	else:
		area = target
		player = Vector2(70 if direction > 0 else 890, 337)
		_layout()
		_save()
		message = AREAS[area] + ". " + _current_goal()
	_update_ui()

func _unhandled_key_input(event: InputEvent) -> void:
	if not chapter_ready or not event.is_pressed() or event.is_echo(): return
	if duel != null or menu.visible or team_dialog.visible or choosing: return
	if event.physical_keycode == KEY_J: _objective(); return
	if event.physical_keycode == KEY_M: _bag(); return
	if event.physical_keycode == KEY_E and interior == "":
		if area == 2 and player.distance_to(Vector2(320, 420)) < 45 and not quests.item:
			quests.item = true
			potions += 2
			_save()
			message = "Encontraste dos pociones junto al sendero."
			_update_ui()
			return
		if player.distance_to(Vector2(630, 390)) < 55:
			_npc()
			return
	super._unhandled_key_input(event)

func _npc() -> void:
	if starter == "": message = "Lucía: ¡El profesor te espera en el laboratorio!"; _update_ui(); return
	if area == 4: message = "Ciudadano: Aurora te espera dentro del gimnasio central."; _update_ui(); return
	var title: String = ["Lucía", "Explorador", "Guardabosques", "Rival"][area]
	_clear_menu(title)
	if victories.has(title):
		_text("¡Buen combate! Tu equipo está creciendo. Puedo ofrecerte una revancha.")
	else:
		_text(["Lucía: ¡Probemos nuestros primeros Pokémon! Después podrás salir por el camino del este.", "Explorador: Aprende a elegir movimientos según los tipos. ¿Practicamos?", "Guardabosques: Encontré un emisor que inquieta a los Pokémon. Ayúdame a calmarlos con un combate; después retiraré el dispositivo.", "Lucía: ¡Has llegado lejos! Antes de Aurora, veamos cuánto aprendimos."][area])
	_button("Combatir", _trainer_battle.bind(title))

func _trainer_battle(name: String) -> void:
	menu.hide()
	trainer = name
	_start_battle()

func _service() -> void:
	if interior in ["Casa", "Centro Pokémon"]:
		_heal_team()
		_save()
		_clear_menu("Centro Pokémon" if interior != "Casa" else "Descanso en casa")
		_text("Tu equipo recuperó salud, estados y todos sus PP.")
		_button("Abrir PC", _pc)
	elif interior == "Gimnasio Aurora":
		_clear_menu("Aurora · Líder del gimnasio")
		_text("La señal del bosque ya no perturba a los Pokémon.\nAhora demuéstrame lo que has aprendido sobre tu equipo.")
		if victories.has("Rival"):
			_button("Desafiar a Aurora", _trainer_battle.bind("Líder Aurora"))
		else: _text("Primero vence a Lucía en Ruta 2.")
	else: super._service()

func _heal_team() -> void:
	for p in team: P.heal(p)
	if not team.is_empty(): hp = team[active].hp

func _choose(name: String) -> void:
	starter = name
	team = [P.create(name, 5)]
	active = 0
	hp = team[0].hp
	choosing = false
	_register(name, true)
	quests.intro = true
	_save()
	message = "¡" + name + " se une a ti! Sal del laboratorio y habla con Lucía."
	_update_ui()

func _start_battle() -> void:
	if not chapter_ready or team.is_empty() or (interior != "" and trainer == "") or duel != null: return
	if team[active].hp <= 0:
		for i in range(team.size()):
			if team[i].hp > 0: active = i; break
		if team[active].hp <= 0: _defeat(); return
	remaining_foes.clear()
	if trainer != "":
		var rival: String = {"Bulbasaur": "Charmander", "Charmander": "Squirtle", "Squirtle": "Bulbasaur"}[starter]
		var rosters := {"Lucía": [[rival, 4]], "Explorador": [["Rattata", 6]], "Guardabosques": [["Weedle", 6], ["Zubat", 7]], "Rival": [["Pidgey", 8], [rival, 9]], "Líder Aurora": [["Geodude", 10], ["Pikachu", 11]]}
		for entry in rosters.get(trainer, [["Pidgey", 5]]):
			var foe := P.create(entry[0], entry[1])
			if trainer == "Lucía": foe.moves = [{"name": "Placaje", "pp": 35}]
			remaining_foes.append(foe)
	else:
		var pools := [["Pidgey", "Rattata"], ["Caterpie", "Weedle", "Spearow"], ["Pikachu", "Oddish", "Bellsprout", "Zubat"], ["Geodude", "Sandshrew", "Nidoran"], ["Bulbasaur", "Charmander", "Squirtle"]]
		remaining_foes.append(P.create(pools[area].pick_random(), randi_range(3 + area, 5 + area)))
	_next_foe()

func _next_foe() -> void:
	duel = Combat.new(team[active], remaining_foes.pop_front(), trainer == "")
	battle = duel
	_register(duel.foe.name, false)
	battle_panel.show()
	outcome_text = "¡" + (trainer + " envía a " if trainer != "" else "Apareció ") + str(duel.foe.name) + "!"
	_render_battle()

func _render_battle() -> void:
	if duel == null: return
	var a: Dictionary = duel.ally
	var b: Dictionary = duel.foe
	var ended: bool = duel.result in ["win", "caught", "fled"] or (duel.result == "switch" and not _has_reserve())
	var can_act: bool = duel.result == "" and not action_busy
	battle_label.text = str(b.name) + " · Nv. " + str(b.level) + " · " + str(b.hp) + "/" + str(b.max_hp) + " PS · " + str(b.status) + "\n" + str(a.name) + " · Nv. " + str(a.level) + " · " + str(a.hp) + "/" + str(a.max_hp) + " PS · " + str(a.status) + "\n\n\n" + outcome_text
	attack_button.hide()
	special_button.hide()
	var any_pp := false
	for move in a.moves: any_pp = any_pp or move.pp > 0
	for i in range(4):
		var button: Button = moves_grid.get_child(i)
		button.visible = not ended and duel.result != "switch" and (i < a.moves.size() or (i == 0 and not any_pp))
		if i < a.moves.size():
			var move: Dictionary = a.moves[i]
			button.text = str(move.name) + " · " + str(P.MOVES[move.name][0]) + " · PP " + str(move.pp)
			button.disabled = not can_act or move.pp <= 0
		if not any_pp and i == 0:
			button.text = "Forcejeo · daño de retroceso"
			button.disabled = not can_act
	catch_button.visible = not ended and duel.result != "switch"
	catch_button.text = "Poké Ball · " + str(balls) + (" · Envío al PC" if team.size() == 6 else "")
	catch_button.disabled = not can_act or balls == 0 or trainer != ""
	flee_button.visible = catch_button.visible
	flee_button.disabled = not can_act or trainer != ""
	potion_button.visible = catch_button.visible
	potion_button.text = "Poción (+20 PS) · " + str(potions)
	potion_button.disabled = not can_act or potions == 0 or a.hp == a.max_hp
	switch_button.visible = not ended and _has_reserve()
	switch_button.disabled = action_busy
	close_button.visible = ended
	close_button.disabled = action_busy
	if duel.result == "switch" and _has_reserve():
		battle_label.text += "\nElige otro Pokémon para continuar."
	ally_sprite.texture = textures.get(a.name)
	enemy_sprite.texture = textures.get(b.name)
	for i in range(2):
		var p: Dictionary = b if i == 0 else a
		hp_bars[i].max_value = p.max_hp
		hp_bars[i].value = p.hp
	_update_ui()

func _move(index: int) -> void:
	if action_busy or duel == null: return
	var any_pp := false
	for move in duel.ally.moves: any_pp = any_pp or move.pp > 0
	duel.attack(index if any_pp else -1)
	_after_action()

func _after_action() -> void:
	outcome_text = "\n".join(duel.history.filter(func(s): return s != ""))
	hp = team[active].hp
	_render_battle()
	if DisplayServer.get_name() != "headless":
		action_busy = true
		_render_battle()
		effect.play()
		var tween := create_tween()
		tween.tween_property(enemy_sprite, "modulate", Color(1, 0.5, 0.5), 0.1)
		tween.tween_property(enemy_sprite, "modulate", Color.WHITE, 0.15)
		tween.tween_callback(func(): action_busy = false; if duel != null: _render_battle())

func _catch() -> void:
	if action_busy or duel == null or duel.result != "" or balls <= 0 or trainer != "": return
	balls -= 1
	duel.capture()
	if duel.result == "caught":
		if team.size() < 6: team.append(duel.foe)
		else: storage.append(duel.foe)
		_register(duel.foe.name, true)
	_after_action()

func _potion() -> void:
	if not action_busy and duel != null and potions > 0 and duel.potion():
		potions -= 1
		_after_action()

func _flee() -> void:
	if action_busy or duel == null: return
	duel.flee()
	_after_action()

func _end_battle() -> void:
	if duel == null or action_busy: return
	if duel.result == "switch":
		if _has_reserve(): return
		_defeat()
		return
	if duel.result not in ["win", "caught", "fled"]: return
	var reward := ""
	if duel.result == "win":
		reward = P.gain(team[active], 70 + int(duel.foe.level) * 12)
		_register(team[active].name, true)
		if not remaining_foes.is_empty():
			if team[active].hp == 0:
				for i in range(team.size()):
					if team[i].hp > 0: active = i; break
			if team[active].hp == 0: _defeat(); return
			_next_foe()
			outcome_text = reward + "\n" + outcome_text
			_render_battle()
			return
		money += 200 if trainer != "" else 30
		if trainer != "":
			if not victories.has(trainer): victories.append(trainer)
			if trainer == "Guardabosques" and not quests.forest:
				quests.forest = true
				potions += 3
				balls += 5
				reward += "\nEl guardabosques retiró el emisor. Recibiste 3 pociones y 5 Poké Balls."
			if trainer == "Líder Aurora":
				badge = true
				reward += "\n¡Medalla Alba! Aurora te reconoce como entrenador. Capítulo 1 completado."
	var was_evolution: bool = reward.contains("evolucionó")
	duel = null
	battle = null
	trainer = ""
	battle_panel.hide()
	grass_distance = 0
	player = Vector2(670, 390) if interior == "" else Vector2(480, 390)
	_save()
	message = (reward + "\n" if reward != "" else "") + _current_goal()
	_update_ui()
	if was_evolution:
		_clear_menu("¡Evolución!")
		var portrait := TextureRect.new()
		portrait.texture = textures.get(_active_name())
		portrait.custom_minimum_size = Vector2(160, 160)
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		menu_items.add_child(portrait)
		_text(reward)
	elif badge and reward.contains("Medalla"):
		_clear_menu("★ Medalla Alba ★")
		_text("¡Completaste el primer capítulo!\nEl bosque vuelve a estar tranquilo y Aurora te entregó tu primera medalla.\n\nPuedes seguir capturando, entrenando y buscando especies.\nGracias por jugar a Senderos del Alba.")

func _defeat() -> void:
	duel = null
	battle = null
	trainer = ""
	remaining_foes.clear()
	battle_panel.hide()
	_heal_team()
	area = 0
	interior = "Centro Pokémon"
	outside = Vector2(785, 315)
	player = Vector2(480, 390)
	_layout()
	_save()
	message = "Tu equipo fue atendido en Pueblo Alba. No perdiste Pokémon ni dinero."
	_update_ui()

func _show_team() -> void:
	for child in team_list.get_children(): team_list.remove_child(child); child.queue_free()
	var label := Label.new()
	label.text = "Equipo · elegir compañero" if duel == null else "Cambiar consume turno; relevar a un debilitado no."
	team_list.add_child(label)
	for i in range(team.size()):
		var p: Dictionary = team[i]
		var row := HBoxContainer.new()
		team_list.add_child(row)
		var button := Button.new()
		button.text = str(p.name) + " Nv." + str(p.level) + " · PS " + str(p.hp) + "/" + str(p.max_hp) + " " + str(p.status) + (" · ACTIVO" if i == active else "")
		button.disabled = i == active or p.hp <= 0
		button.pressed.connect(_select_member.bind(i))
		row.add_child(button)
		if duel == null:
			var detail := Button.new()
			detail.text = "Ficha" + (" · aprender" if not p.pending.is_empty() else "")
			detail.pressed.connect(_details.bind(i))
			row.add_child(detail)
	team_dialog.popup_centered()

func _select_member(index: int) -> void:
	if index == active or team[index].hp <= 0 or action_busy: return
	team_dialog.hide()
	if duel != null:
		if duel.result not in ["", "switch"]: return
		duel.change(team[index])
		active = index
		_after_action()
	else:
		active = index
		hp = team[index].hp
		_save()
	_update_ui()

func _details(index: int) -> void:
	team_dialog.hide()
	var p: Dictionary = team[index]
	_clear_menu(str(p.name) + " · Nv." + str(p.level))
	_text("Tipos: " + "/".join(P.TYPES[p.name]) + " · EXP " + str(p.xp) + "\nPS " + str(p.hp) + "/" + str(p.max_hp) + " · Ataque " + str(p.attack) + " · Defensa " + str(p.defense) + "\nAt. especial " + str(p.sp_attack) + " · Def. especial " + str(p.sp_defense) + " · Velocidad " + str(p.speed))
	for move in p.moves: _text(str(move.name) + " · PP " + str(move.pp) + "/" + str(P.MOVES[move.name][3]))
	if not p.pending.is_empty():
		_text("Quiere aprender " + str(p.pending[0]) + ". Elige qué movimiento reemplazar:")
		for i in range(p.moves.size()): _button(str(p.moves[i].name), _learn.bind(index, i))
		_button("No aprender", _learn.bind(index, -1))

func _learn(index: int, slot: int) -> void:
	var p: Dictionary = team[index]
	if p.pending.is_empty(): return
	var name: String = p.pending.pop_front()
	if slot >= 0: p.moves[slot] = {"name": name, "pp": P.MOVES[name][3]}
	_save()
	_details(index)

func _objective() -> void:
	if not chapter_ready: return
	_clear_menu("Diario · La señal del bosque")
	_text(_current_goal())
	for entry in [[starter != "", "Elegir inicial"], [victories.has("Lucía"), "Primer combate con Lucía"], [quests.forest, "Ayudar al guardabosques"], [victories.has("Rival"), "Vencer a Lucía en Ruta 2"], [badge, "Conseguir la Medalla Alba"]]:
		_text(("✓ " if entry[0] else "○ ") + entry[1])
	_button("Ver Pokédex", _dex)

func _bag() -> void:
	_clear_menu("Mochila")
	_text("Poké Balls: " + str(balls) + " · Pociones: " + str(potions) + "\nLas Poké Balls se usan durante encuentros salvajes.")
	for i in range(team.size()):
		_button("Poción para " + str(team[i].name) + " · PS " + str(team[i].hp), _field_potion.bind(i))

func _field_potion(index: int) -> void:
	var p: Dictionary = team[index]
	if potions > 0 and p.hp > 0 and p.hp < p.max_hp:
		p.hp = mini(p.max_hp, p.hp + 20)
		potions -= 1
		_save()
	_bag()

func _options() -> void:
	if not chapter_ready: return
	_clear_menu("Opciones")
	_text("Camina hacia las salidas del este/oeste para viajar.\nE: puertas y personajes · T: equipo · M: mochila · J: diario")
	_button("Pantalla completa / ventana", _fullscreen)
	var slider := HSlider.new()
	slider.min_value = -40
	slider.max_value = 0
	slider.value = music.volume_db
	slider.value_changed.connect(_volume)
	menu_items.add_child(slider)
	_text("Volumen · izquierda: silencio")
	_button("Guardar opciones", _save_options)
	_button("Guardar partida", _save)
	_button("Volver", _begin)

func _volume(value: float) -> void:
	music.volume_db = value
	music.stream_paused = value <= -40
	options.volume = value

func _fullscreen() -> void:
	super._fullscreen()
	options.fullscreen = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN

func _save_options() -> void:
	_save()
	menu.hide()

func _save() -> void:
	if not chapter_ready or starter == "" or duel != null: return
	if file_token == "NO_SOBRESCRIBIR":
		message = "La partida anterior está dañada. Reinicia y elige Nueva aventura para archivarla antes de crear otra."
		_update_ui()
		return
	var location := outside if interior != "" else player
	var data := {"version": 5, "starter": starter, "team": team, "storage": storage, "active": active, "area": area, "x": location.x, "y": location.y, "money": money, "balls": balls, "potions": potions, "seen": seen, "owned": owned, "victories": victories, "badge": badge, "quests": quests, "options": options}
	var error: Error = Saves.write(_save_path(), data, file_token)
	if error == OK:
		file_token = Saves.token(_save_path())
		message = "Partida guardada con respaldo."
	elif error == ERR_BUSY:
		message = "Otra ventana cambió la partida. Cierra esta ventana y abre la más reciente para continuar sin sobrescribirla."
	else:
		message = "No se pudo guardar. Tu respaldo anterior se conserva."
	_update_ui()

func _draw() -> void:
	super._draw()
	if not chapter_ready or interior != "": return
	if area > 0:
		draw_string(ThemeDB.fallback_font, Vector2(30, 300), "← " + AREAS[area - 1], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("243d46"))
	if area < 4:
		draw_string(ThemeDB.fallback_font, Vector2(750, 300), AREAS[area + 1] + " →", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("243d46"))
	var names := ["Lucía", "Explorador", "Guardabosques", "Lucía", "Ciudadano"]
	draw_string(ThemeDB.fallback_font, Vector2(588, 365), names[area], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("243d46"))
	if area == 2 and not quests.item:
		draw_circle(Vector2(320, 420), 8, Color("f6d071"))
		draw_string(ThemeDB.fallback_font, Vector2(310, 405), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
	# Flores y bordes de sendero diferencian los exteriores sin bloquear caminos.
	for x in range(60, 920, 75):
		draw_line(Vector2(x, 309), Vector2(x + 25, 309), Color("b5a077"), 2)
		if area in [0, 1, 4]:
			draw_circle(Vector2(x, 460), 3, Color("fff0a0"))
			draw_circle(Vector2(x + 5, 463), 3, Color("e88491"))

func _building(rect: Rect2, label: String, roof: Color) -> void:
	draw_rect(Rect2(rect.position + Vector2(5, 8), rect.size), Color(0, 0, 0, 0.18))
	super._building(rect, label, roof)
	for y in range(int(rect.position.y) + 8, int(rect.position.y) + 50, 12):
		draw_line(Vector2(rect.position.x, y), Vector2(rect.end.x, y), roof.darkened(0.15), 2)
	draw_rect(Rect2(rect.position + Vector2(0, 55), Vector2(rect.size.x, 7)), roof.darkened(0.2))
	draw_line(rect.position + Vector2(37, 75), rect.position + Vector2(37, 105), Color("f3edcf"), 3)
	draw_line(rect.position + Vector2(20, 90), rect.position + Vector2(55, 90), Color("f3edcf"), 3)
	draw_circle(Vector2(rect.get_center().x + 9, rect.end.y - 15), 2, Color("e4ca85"))
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(14, 33), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color.WHITE)

func _text(value: String) -> void:
	var label := Label.new()
	label.text = value
	label.custom_minimum_size.x = 610
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	menu_items.add_child(label)

func _person(pos: Vector2, shirt: Color) -> void:
	if walking and pos.distance_to(player) < 1:
		pos.y += sin(animation * 16) * 2
	super._person(pos, shirt)
