extends "res://scripts/aventura.gd"

var interior := ""
var outside := Vector2(460, 440)
var started := false
var animation := 0.0
const SPRITE_IDS = {"Bulbasaur": 1, "Ivysaur": 2, "Charmander": 4, "Charmeleon": 5, "Squirtle": 7, "Wartortle": 8, "Caterpie": 10, "Weedle": 13, "Pidgey": 16, "Rattata": 19, "Spearow": 21, "Pikachu": 25, "Sandshrew": 27, "Nidoran": 29, "Zubat": 41, "Oddish": 43, "Bellsprout": 69, "Geodude": 74}
var textures: Dictionary = {}
var ally_sprite: Sprite2D
var enemy_sprite: Sprite2D
var music: AudioStreamPlayer
var effect: AudioStreamPlayer

func _ready() -> void:
	super._ready()
	for name in SPRITE_IDS:
		textures[name] = load("res://recursos/pokemon/" + str(SPRITE_IDS[name]) + ".png")
	ally_sprite = Sprite2D.new()
	enemy_sprite = Sprite2D.new()
	ally_sprite.position = Vector2(570, 110)
	enemy_sprite.position = Vector2(670, 110)
	for sprite in [ally_sprite, enemy_sprite]:
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		battle_panel.add_child(sprite)
	music = AudioStreamPlayer.new()
	music.stream = load("res://recursos/audio/senderos.wav")
	music.volume_db = -14
	add_child(music)
	music.finished.connect(music.play)
	if DisplayServer.get_name() != "headless":
		music.play()
	effect = AudioStreamPlayer.new()
	effect.stream = load("res://recursos/audio/accion.wav")
	effect.volume_db = -10
	add_child(effect)
	var background := StyleBoxFlat.new()
	background.bg_color = Color("182d3c")
	background.border_color = Color("e6cf8a")
	background.set_border_width_all(2)
	battle_panel.add_theme_stylebox_override("panel", background)
	panel.add_theme_stylebox_override("panel", background)
	_layout()
	_start_menu()

func _start_menu() -> void:
	_clear_menu("Pokémon · Senderos del Alba")
	_text("Una aventura por los senderos de la región Alba.\n\nExplora, captura y consigue tu primera medalla.")
	_button("Continuar aventura" if starter != "" else "Comenzar aventura", _begin)
	_button("Controles y opciones", _options)
	menu.get_ok_button().text = "Jugar"
	if not menu.confirmed.is_connected(_begin):
		menu.confirmed.connect(_begin)

func _begin() -> void:
	started = true
	menu.hide()
	message = "Laboratorio: puerta central y E. T: equipo. Esc: opciones."
	_update_ui()

func _options() -> void:
	_clear_menu("Controles y opciones")
	_text("WASD / flechas: caminar · E: interactuar\nT: equipo · F5: guardar · Esc: opciones\nDentro de un edificio: E en la salida inferior para salir.")
	_button("Alternar pantalla completa", _fullscreen)
	var volume := HSlider.new()
	volume.min_value = -40
	volume.max_value = 0
	volume.value = music.volume_db
	volume.value_changed.connect(func(value: float): music.volume_db = value; music.stream_paused = value <= -40)
	menu_items.add_child(volume)
	_text("Volumen de música · extremo izquierdo: silencio")
	_button("Volver al juego", _begin)

func _fullscreen() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)

func _layout() -> void:
	obstacles.clear()
	if interior != "":
		obstacles.append(Rect2(260, 180, 440, 75))
	elif area == 0:
		obstacles.assign([Rect2(80, 170, 200, 120), Rect2(365, 150, 230, 140), Rect2(690, 170, 190, 120)])
	elif area == 1:
		obstacles.assign([Rect2(90, 185, 200, 120), Rect2(390, 180, 160, 100)])
	elif area == 2:
		obstacles.assign([Rect2(80, 180, 180, 160), Rect2(340, 180, 200, 130), Rect2(90, 395, 190, 85)])
	elif area == 3:
		obstacles.assign([Rect2(100, 180, 220, 120), Rect2(400, 180, 180, 120)])
	else:
		obstacles.assign([Rect2(80, 170, 200, 120), Rect2(365, 150, 230, 140), Rect2(690, 170, 190, 120)])
	queue_redraw()

func _travel(direction: int) -> void:
	if interior != "":
		return
	super._travel(direction)
	_layout()

func _process(delta: float) -> void:
	if not started:
		return
	animation += delta
	super._process(delta)
	if interior != "":
		player = player.clamp(Vector2(220, 150), Vector2(740, 480))
	queue_redraw()

func _start_battle() -> void:
	if interior != "" and trainer == "":
		return
	super._start_battle()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo() or battle != null or menu.visible or team_dialog.visible:
		return
	if event.physical_keycode == KEY_ESCAPE:
		_options()
		return
	if choosing:
		return
	if event.physical_keycode == KEY_E:
		if interior != "":
			if player.y > 430:
				interior = ""
				player = outside
				_layout()
			elif player.distance_to(Vector2(480, 285)) < 90:
				_service()
			_update_ui()
			return
		if area in [0, 4]:
			for i in range(obstacles.size()):
				var door := Vector2(obstacles[i].get_center().x, obstacles[i].end.y + 25)
				if player.distance_to(door) < 55:
					outside = door
					interior = (["Casa", "Laboratorio", "Centro Pokémon"] if area == 0 else ["Tienda", "Gimnasio Aurora", "Centro Pokémon"])[i]
					player = Vector2(480, 415)
					_layout()
					message = interior + ": acércate al mostrador y pulsa E. Salida al sur."
					_update_ui()
					return
		if player.distance_to(Vector2(630, 390)) >= 55:
			message = "E: puertas y personajes. Avanzar / Volver: viajar entre zonas."
			_update_ui()
			return
		if area == 4:
			message = "La líder te espera dentro del gimnasio, edificio central."
			_update_ui()
			return
	super._unhandled_key_input(event)

func _service() -> void:
	match interior:
		"Laboratorio":
			if starter == "":
				choosing = true
				message = "Profesor: el bosque está inquieto. Elige a tu compañero y busca a Aurora."
			else:
				_objective()
		"Centro Pokémon", "Casa":
			for member in team:
				member.hp = 30
				member.pp = 15
			hp = 30
			_save()
			message = "Tu equipo recuperó todos sus PS y PP."
		"Tienda":
			_shop()
		"Gimnasio Aurora":
			if starter != "":
				trainer = "Líder Aurora"
				trainer_remaining = 2
				_start_battle()

func _end_battle() -> void:
	super._end_battle()
	if battle == null and interior != "":
		player = Vector2(480, 390)
		_save()

func _save() -> void:
	# Los interiores vuelven a su puerta exterior al continuar la partida.
	var current := player
	if interior != "":
		player = outside
	super._save()
	player = current

func _update_ui() -> void:
	super._update_ui()
	if loaded:
		travel.visible = battle == null and not choosing and interior == ""

func _draw() -> void:
	var palette := [Color("83b98c"), Color("a5c87e"), Color("508967"), Color("c2b287"), Color("a8c2bd")]
	draw_rect(Rect2(16, 140, 928, 360), palette[area])
	if interior != "":
		draw_rect(Rect2(190, 145, 580, 350), Color("dfd4b9"))
		for x in range(210, 760, 36):
			draw_line(Vector2(x, 150), Vector2(x, 490), Color("c9bd9e"), 1)
		draw_rect(Rect2(260, 180, 440, 75), Color("86684e"))
		draw_rect(Rect2(445, 465, 70, 30), Color("906c62"))
		draw_string(ThemeDB.fallback_font, Vector2(280, 175), interior, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("243d46"))
		_person(Vector2(480, 165), Color("f6f0e0"))
	else:
		draw_rect(Rect2(30, 310, 900, 55), Color("e6d6a8"))
		draw_rect(Rect2(435, 290, 70, 200), Color("e6d6a8"))
		for i in range(obstacles.size()):
			var rect := obstacles[i]
			if area in [0, 4]:
				var names = ["TU CASA", "LABORATORIO", "CENTRO POKÉMON"] if area == 0 else ["TIENDA", "GIMNASIO AURORA", "CENTRO POKÉMON"]
				_building(rect, names[i], [Color("5781ad"), Color("b18b55"), Color("c36672")][i])
			elif area == 3:
				draw_rect(rect, Color("807c73"))
				draw_rect(rect.grow(-12), Color("9c9688"))
			else:
				for x in range(int(rect.position.x) + 20, int(rect.end.x), 35):
					for y in range(int(rect.position.y) + 20, int(rect.end.y), 35):
						draw_rect(Rect2(x - 5, y, 10, 24), Color("805f40"))
						draw_circle(Vector2(x, y), 23, Color("29634d"))
		if area == 1:
			draw_rect(obstacles[0], Color("619eaf"))
		for x in range(710, 910, 16):
			for y in range(380, 480, 16):
				draw_line(Vector2(x, y + 8), Vector2(x + 3 * sin(animation), y - 5), Color("2e7050"), 3)
		_person(Vector2(630, 390), Color("9e64a9"))
		draw_string(ThemeDB.fallback_font, Vector2(35, 480), AREAS[area], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("243d46"))
	_person(player, Color("db5b61"))
	if starter != "":
		if textures.has(_active_name()):
			draw_texture_rect(textures[_active_name()], Rect2(player + Vector2(-45, -15 + sin(animation * 3) * 2), Vector2(42, 42)), false)

func _refresh_battle(log_text: String) -> void:
	super._refresh_battle(log_text)
	if ally_sprite:
		ally_sprite.texture = textures.get(_active_name())
		enemy_sprite.texture = textures.get(battle.enemy)
		if effect:
			effect.play()
