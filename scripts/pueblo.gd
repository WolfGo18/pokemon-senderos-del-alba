extends Node2D

const SAVE_PATH = "user://partida.json"
var player := Vector2(460, 440)
var starter := ""
var choosing := false
const Battle = preload("res://scripts/combate.gd")
const GRASS = Rect2(700, 370, 210, 110)
var battle: RefCounted
var battle_panel: PanelContainer
var battle_label: Label
var attack_button: Button
var flee_button: Button
var close_button: Button
var hp := 30
var team: Array = []
var balls := 10
var catch_button: Button
var team_dialog: AcceptDialog
var team_list: VBoxContainer
var switch_button: Button
var active := 0
var grass_distance := 0.0
var message := "Visita al profesor en el laboratorio. Acércate a su puerta y pulsa E."
var panel: PanelContainer
var info: Label
var status: Label
var choices: HBoxContainer
var obstacles: Array[Rect2] = [Rect2(80, 120, 200, 150), Rect2(365, 100, 230, 170), Rect2(690, 120, 190, 150), Rect2(100, 370, 170, 110)]

func _ready() -> void:
	_build_ui()
	_build_battle_ui()
	if true:
		var data = _load_data()
		if data is Dictionary and data.get("starter", "") in ["Bulbasaur", "Charmander", "Squirtle"]:
			starter = data.starter
			balls = clampi(int(data.get("balls", 10)), 0, 999)
			for member in data.get("team", []):
				if member is Dictionary and member.get("name", "") in ["Bulbasaur", "Charmander", "Squirtle", "Pidgey", "Rattata"] and team.size() < 6:
					team.append({"name": member.name, "hp": clampi(int(member.get("hp", 30)), 0, 30)})
			if team.is_empty():
				team.append({"name": starter, "hp": 30})
			active = clampi(int(data.get("active", 0)), 0, team.size() - 1)
			if int(team[active].hp) == 0:
				for i in range(team.size()):
					if int(team[i].hp) > 0:
						active = i
						break
			if int(team[active].hp) == 0:
				for member in team:
					member.hp = 30
			hp = int(team[active].hp)
			message = "¡Bienvenido de nuevo! Tu compañero " + starter + " te está esperando."
	_update_ui()

func _build_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var title := Label.new()
	title.text = "POKÉMON  /  SENDEROS DEL ALBA"
	title.position = Vector2(28, 16)
	title.add_theme_font_size_override("font_size", 25)
	canvas.add_child(title)
	team_dialog = AcceptDialog.new()
	team_dialog.title = "Equipo Pokémon"
	team_dialog.min_size = Vector2i(530, 330)
	team_list = VBoxContainer.new()
	team_list.add_theme_constant_override("separation", 10)
	team_dialog.add_child(team_list)
	canvas.add_child(team_dialog)
	status = Label.new()
	status.position = Vector2(28, 52)
	canvas.add_child(status)
	panel = PanelContainer.new()
	panel.position = Vector2(24, 510)
	panel.size = Vector2(912, 112)
	canvas.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	margin.add_child(column)
	info = Label.new()
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size.x = 850
	column.add_child(info)
	choices = HBoxContainer.new()
	choices.add_theme_constant_override("separation", 16)
	column.add_child(choices)
	for name in ["Bulbasaur", "Charmander", "Squirtle"]:
		var button := Button.new()
		button.text = name
		button.custom_minimum_size = Vector2(260, 36)
		button.pressed.connect(_choose.bind(name))
		choices.add_child(button)

func _load_data() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH): return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	return data if data is Dictionary else {}

func _update_ui() -> void:
	info.text = message
	choices.visible = choosing
	status.text = "Flechas / WASD: caminar   E: hablar   T: equipo   F5: guardar\nCompañero: " + _active_name() + "   ·   Poké Balls: " + str(balls) + "   ·   Equipo: " + str(team.size()) + "/6"
	queue_redraw()

func _process(delta: float) -> void:
	if choosing or battle != null or team_dialog.visible:
		return
	var direction := Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)), float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)))
	var movement := direction.normalized() * 170.0 * delta
	var previous := player
	for step in [Vector2(movement.x, 0), Vector2(0, movement.y)]:
		var next: Vector2 = player + step
		var blocked := false
		for obstacle in obstacles:
			if obstacle.grow(12).has_point(next):
				blocked = true
		if not blocked:
			player = next.clamp(Vector2(30, 96), Vector2(930, 490))
	if GRASS.has_point(player) and starter != "":
		grass_distance += previous.distance_to(player)
		if grass_distance >= 100.0:
			grass_distance = 0.0
			_start_battle()
	else:
		grass_distance = 0.0
	queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	if battle != null:
		return
	if not event.is_pressed() or event.is_echo():
		return
	if event.physical_keycode == KEY_ESCAPE and choosing:
		choosing = false
		message = "Puedes volver al laboratorio cuando estés listo."
	elif event.physical_keycode == KEY_F5:
		_save()
	elif event.physical_keycode == KEY_T and not choosing:
		_show_team()
	elif event.physical_keycode == KEY_E and not choosing:
		if player.distance_to(Vector2(480, 292)) < 65:
			if starter == "":
				choosing = true
				message = "Profesor: ¡Tu aventura comienza hoy! Elige a tu primer Pokémon."
			else:
				message = "Profesor: Busca Pokémon en la hierba alta al sureste. ¡Cuida a " + starter + "!"
		elif player.distance_to(Vector2(780, 290)) < 65:
			hp = 30
			for member in team:
				member.hp = 30
				member.pp = 15
			balls = maxi(balls, 10)
			_save()
			message = "Equipo curado. Reposición gratuita de Poké Balls hasta 10 en este prototipo."
		elif player.distance_to(Vector2(190, 292)) < 65:
			message = "Tu casa: una nueva aventura te espera en Pueblo Alba."
		elif player.distance_to(Vector2(630, 390)) < 55:
			message = "Lucía: ¡Yo también quiero ser entrenadora! Ve al laboratorio para elegir tu Pokémon."
		else:
			message = "Acércate a una puerta o a Lucía para hablar. El laboratorio está en el centro."
	_update_ui()

func _choose(name: String) -> void:
	starter = name
	active = 0
	hp = 30
	team = [{"name": name, "hp": 30}]
	choosing = false
	_save()

func _save() -> void:
	if starter == "":
		message = "Elige primero a tu compañero en el laboratorio."
	else:
		var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		if file:
			file.store_string(JSON.stringify({"starter": starter, "version": 3, "team": team, "balls": balls, "active": active}))
			message = "Equipo, salud y Poké Balls guardados. T: consultar equipo."
		else:
			message = "No se pudo guardar la partida. Inténtalo de nuevo."
	_update_ui()

func _draw() -> void:
	draw_rect(Rect2(16, 88, 928, 412), Color("7ebc86"))
	draw_rect(GRASS, Color("39845a"))
	draw_string(ThemeDB.fallback_font, Vector2(706, 365), "HIERBA ALTA · Pokémon", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("183d33"))
	for x in range(35, 940, 37):
		for y in range(105, 500, 32):
			draw_line(Vector2(x, y), Vector2(x + 3, y - 5), Color("6aa974"), 2)
	draw_rect(Rect2(280, 280, 650, 64), Color("dfcc9b"))
	draw_rect(Rect2(435, 270, 80, 230), Color("dfcc9b"))
	_building(obstacles[0], "TU CASA", Color("527cad"))
	_building(obstacles[1], "LABORATORIO", Color("62758b"))
	_building(obstacles[2], "CENTRO POKÉMON", Color("c6636a"))
	draw_rect(obstacles[3], Color("548f72"))
	for x in range(120, 260, 30):
		draw_circle(Vector2(x, 405), 19, Color("36765c"))
	_person(Vector2(630, 390), Color("a860bc"))
	_person(player, Color("dc5360"))
	if starter != "":
		var colors := {"Bulbasaur": Color("68b57e"), "Charmander": Color("eea457"), "Squirtle": Color("6aafd4"), "Pidgey": Color("c0a072"), "Rattata": Color("a878ba")}
		var color: Color = colors.get(_active_name(), Color.WHITE)
		draw_circle(player + Vector2(-22, 15), 9, color)
		draw_circle(player + Vector2(-24, 12), 2, Color("233047"))

func _building(rect: Rect2, label: String, roof: Color) -> void:
	draw_rect(rect, Color("f0e3c5"))
	draw_rect(Rect2(rect.position, Vector2(rect.size.x, 55)), roof)
	var door := Vector2(rect.get_center().x - 16, rect.end.y - 38)
	draw_rect(Rect2(door, Vector2(32, 38)), Color("39495d"))
	draw_rect(Rect2(rect.position + Vector2(20, 75), Vector2(35, 30)), Color("8fcbd7"))
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(14, 33), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color.WHITE)

func _person(pos: Vector2, shirt: Color) -> void:
	draw_ellipse_shadow(pos)
	draw_rect(Rect2(pos + Vector2(-8, -3), Vector2(16, 18)), shirt)
	draw_circle(pos + Vector2(0, -10), 9, Color("f2d0aa"))
	draw_rect(Rect2(pos + Vector2(-10, -19), Vector2(20, 7)), shirt)
	draw_line(pos + Vector2(-5, 15), pos + Vector2(-5, 20), Color("283c58"), 5)
	draw_line(pos + Vector2(5, 15), pos + Vector2(5, 20), Color("283c58"), 5)

func draw_ellipse_shadow(pos: Vector2) -> void:
	draw_circle(pos + Vector2(0, 15), 12, Color(0, 0, 0, 0.12))

func _build_battle_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	battle_panel = PanelContainer.new()
	battle_panel.position = Vector2(110, 155)
	battle_panel.size = Vector2(740, 320)
	layer.add_child(battle_panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 25)
	battle_panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)
	battle_label = Label.new()
	battle_label.custom_minimum_size = Vector2(680, 160)
	battle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	battle_label.add_theme_font_size_override("font_size", 21)
	column.add_child(battle_label)
	attack_button = Button.new()
	attack_button.text = "Luchar · Placaje"
	attack_button.pressed.connect(_attack)
	column.add_child(attack_button)
	catch_button = Button.new()
	catch_button.pressed.connect(_catch)
	column.add_child(catch_button)
	flee_button = Button.new()
	flee_button.text = "Huir"
	flee_button.pressed.connect(_flee)
	column.add_child(flee_button)
	switch_button = Button.new()
	switch_button.text = "Cambiar Pokémon"
	switch_button.pressed.connect(_show_team)
	column.add_child(switch_button)
	close_button = Button.new()
	close_button.text = "Volver al pueblo"
	close_button.pressed.connect(_end_battle)
	column.add_child(close_button)
	battle_panel.hide()

func _start_battle() -> void:
	battle = Battle.new()
	battle.hp = hp
	battle.enemy = ["Pidgey", "Rattata"].pick_random()
	battle_panel.show()
	_refresh_battle("¡Un " + battle.enemy + " salvaje apareció!")
	attack_button.grab_focus()

func _refresh_battle(log_text: String) -> void:
	team[active].hp = battle.hp
	var must_switch: bool = battle.hp == 0 and _has_reserve()
	battle_label.text = "COMBATE POKÉMON · Reglas provisionales\n\n" + battle.enemy + "    PS: " + str(battle.enemy_hp) + " / 24\n" + _active_name() + "    PS: " + str(battle.hp) + " / 30\n\n" + ("Se debilitó. Elige otro Pokémon para continuar." if must_switch else log_text)
	attack_button.visible = not battle.finished and battle.hp > 0
	catch_button.visible = attack_button.visible
	catch_button.text = "Poké Ball (" + str(balls) + ")" + (" · Equipo lleno" if team.size() >= 6 else "")
	catch_button.disabled = balls <= 0 or team.size() >= 6
	flee_button.visible = not battle.finished
	switch_button.visible = (not battle.finished or must_switch) and _has_reserve()
	close_button.visible = battle.finished and not must_switch
	if must_switch:
		switch_button.grab_focus()
	elif battle.finished:
		close_button.grab_focus()

func _attack() -> void:
	_refresh_battle(battle.attack())

func _flee() -> void:
	_refresh_battle(battle.flee())

func _catch() -> void:
	if battle.finished or balls <= 0 or team.size() >= 6:
		return
	balls -= 1
	var result: String = battle.catch_pokemon()
	if battle.captured:
		team.append({"name": battle.enemy, "hp": battle.enemy_hp})
	team[active].hp = battle.hp
	_refresh_battle(result)

func _end_battle() -> void:
	hp = battle.hp
	team[active].hp = hp
	if hp == 0:
		player = Vector2(785, 306)
		hp = 30
		for member in team:
			member.hp = 30
		message = "Tu compañero se recuperó en el Centro Pokémon. ¡Puedes intentarlo otra vez!"
	else:
		player = Vector2(670, 440)
		message = "PS de " + _active_name() + ": " + str(hp) + " / 30. Puedes curarlo en el Centro Pokémon (E)."
	battle = null
	battle_panel.hide()
	_save()
	_update_ui()

func _active_name() -> String:
	return str(team[active].name) if not team.is_empty() else "por elegir"

func _has_reserve() -> bool:
	for i in range(team.size()):
		if i != active and int(team[i].hp) > 0:
			return true
	return false

func _show_team() -> void:
	for child in team_list.get_children():
		team_list.remove_child(child)
		child.queue_free()
	var heading := Label.new()
	heading.text = "Elige tu compañero" if battle == null else "Cambiar consume turno (salvo tras debilitarse)"
	team_list.add_child(heading)
	for i in range(team.size()):
		var button := Button.new()
		button.text = str(team[i].name) + " · PS " + str(team[i].hp) + "/30" + (" · ACTIVO" if i == active else "")
		button.disabled = i == active or int(team[i].hp) <= 0
		button.pressed.connect(_select_member.bind(i))
		team_list.add_child(button)
	team_dialog.popup_centered()

func _select_member(index: int) -> void:
	if index == active or int(team[index].hp) <= 0:
		return
	team_dialog.hide()
	if battle != null:
		var forced: bool = battle.hp == 0
		team[active].hp = battle.hp
		active = index
		var result: String = battle.switch_to(int(team[active].hp), forced)
		hp = battle.hp
		_refresh_battle(result)
	else:
		active = index
		hp = int(team[active].hp)
		_save()
	_update_ui()
