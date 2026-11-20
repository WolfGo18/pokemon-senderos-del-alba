extends "res://scripts/pueblo.gd"

const SPECIES = ["Bulbasaur", "Charmander", "Squirtle", "Pidgey", "Rattata", "Caterpie", "Weedle", "Pikachu", "Oddish", "Bellsprout", "Geodude", "Zubat", "Sandshrew", "Nidoran", "Spearow"]
const AREAS = ["Pueblo Alba", "Ruta 1", "Bosque Brisa", "Ruta 2", "Ciudad Aurora"]
var area := 0
var money := 500
var potions := 5
var storage: Array = []
var seen: Array = []
var owned: Array = []
var victories: Array = []
var badge := false
var trainer := ""
var trainer_remaining := 0
var travel: HBoxContainer
var menu: AcceptDialog
var menu_items: VBoxContainer
var potion_button: Button
var loaded := false
var special_button: Button
var experience: Dictionary = {}
var levels: Dictionary = {}
var evolutions: Dictionary = {}

func _ready() -> void:
	super._ready()
	if true:
		var data = _load_data()
		if data is Dictionary:
			area = clampi(int(data.get("area", 0)), 0, 4)
			money = int(data.get("money", 500))
			potions = int(data.get("potions", 5))
			storage = data.get("storage", [])
			seen = data.get("seen", [])
			owned = data.get("owned", [])
			victories = data.get("victories", [])
			badge = data.get("badge", false)
			experience = data.get("experience", {})
			levels = data.get("levels", {})
			evolutions = data.get("evolutions", {})
			if data.get("team", []) is Array and not data.get("team", []).is_empty():
				team = data.team
				active = clampi(int(data.get("active", 0)), 0, team.size() - 1)
				hp = int(team[active].hp)
			player = Vector2(float(data.get("x", 460)), float(data.get("y", 440))).clamp(Vector2(30, 290), Vector2(930, 490))
	for member in team:
		_register(str(member.name), true)
	if not team.is_empty() and int(team[active].hp) == 0:
		for member in team:
			member.hp = 30
		hp = 30
	menu = AcceptDialog.new()
	menu.title = "Carnet de voyage"
	menu.min_size = Vector2i(660, 440)
	menu_items = VBoxContainer.new()
	menu.add_child(menu_items)
	add_child(menu)
	travel = HBoxContainer.new()
	travel.position = Vector2(25, 105)
	get_child(0).add_child(travel)
	for label in ["← Retour", "Continuer →", "Pokédex", "Boutique", "PC", "Objectif"]:
		var b := Button.new()
		b.text = label
		travel.add_child(b)
	travel.get_child(0).pressed.connect(_travel.bind(-1))
	travel.get_child(1).pressed.connect(_travel.bind(1))
	travel.get_child(2).pressed.connect(_dex)
	travel.get_child(3).pressed.connect(_shop)
	travel.get_child(4).pressed.connect(_pc)
	travel.get_child(5).pressed.connect(_objective)
	travel.get_child(0).text = "← Volver"
	travel.get_child(1).text = "Avanzar →"
	travel.get_child(3).text = "Tienda"
	travel.get_child(5).text = "Objetivo"
	menu.title = "Aventura Pokémon"
	potion_button = Button.new()
	potion_button.text = "Poción (+20 PS)"
	potion_button.pressed.connect(_potion)
	attack_button.get_parent().add_child(potion_button)
	special_button = Button.new()
	special_button.pressed.connect(_special)
	attack_button.get_parent().add_child(special_button)
	battle_panel.position.y = 100
	loaded = true
	_update_ui()
	_objective()

func _process(delta: float) -> void:
	if loaded and menu.visible:
		return
	super._process(delta)

func _update_ui() -> void:
	super._update_ui()
	if loaded:
		status.text += "   ·   " + AREAS[area] + "   ·   $" + str(money) + ("   ★ Medalla Alba" if badge else "")
		travel.visible = battle == null and not choosing

func _travel(direction: int) -> void:
	if starter == "":
		message = "El profesor te espera en el laboratorio para elegir a tu Pokémon."
	elif area == 3 and direction > 0 and not victories.has("Rival"):
		message = "Tu rival te espera. Acércate a Lucía y pulsa E para combatir."
	else:
		area = clampi(area + direction, 0, 4)
		player = Vector2(460, 440)
		_save()
		message = "Llegaste a " + AREAS[area] + ". Explora la hierba o habla con Lucía (E)."
	_update_ui()

func _unhandled_key_input(event: InputEvent) -> void:
	if loaded and menu.visible:
		return
	if event.is_pressed() and not event.is_echo() and event.physical_keycode == KEY_E and battle == null and starter != "" and player.distance_to(Vector2(630, 390)) < 55:
		trainer = ["Lucía", "Explorador", "Guardabosques", "Rival", "Líder Aurora"][area]
		trainer_remaining = 2 if area >= 3 else 1
		_start_battle()
		return
	super._unhandled_key_input(event)

func _start_battle() -> void:
	super._start_battle()
	var pools = [["Pidgey", "Rattata"], ["Caterpie", "Weedle", "Spearow"], ["Pikachu", "Oddish", "Bellsprout", "Zubat"], ["Geodude", "Sandshrew", "Nidoran"], ["Bulbasaur", "Charmander", "Squirtle"]]
	battle.enemy = pools[area].pick_random()
	_configure_ally()
	_register(battle.enemy, false)
	_refresh_battle(("¡" + trainer + " envía a " if trainer != "" else "¡Apareció ") + battle.enemy + "!")
	_update_ui()

func _refresh_battle(log_text: String) -> void:
	super._refresh_battle(log_text)
	catch_button.disabled = balls <= 0 or trainer != ""
	catch_button.text = "Poké Ball (" + str(balls) + ")" + (" · Enviar al PC" if team.size() >= 6 else "")
	flee_button.disabled = trainer != ""
	if potion_button:
		potion_button.visible = not battle.finished and battle.hp > 0
		potion_button.disabled = potions <= 0 or battle.hp >= 30
		potion_button.text = "Poción (+20 PS) · " + str(potions)
	if special_button:
		var kind: String = battle.Data.TYPES.get(battle.ally, "Normal")
		special_button.text = str(battle.Data.SPECIAL.get(kind, "Ataque Rápido")) + " · " + kind + " · PP " + str(battle.pp) + "/15"
		special_button.visible = not battle.finished and battle.hp > 0
		special_button.disabled = battle.pp <= 0

func _catch() -> void:
	if battle.finished or balls <= 0 or trainer != "":
		return
	balls -= 1
	var result: String = battle.catch_pokemon()
	if battle.captured:
		var member := {"name": battle.enemy, "hp": battle.enemy_hp}
		if team.size() < 6:
			team.append(member)
		else:
			storage.append(member)
		_register(battle.enemy, true)
	_refresh_battle(result)

func _potion() -> void:
	if potions <= 0 or battle.finished or battle.hp <= 0 or battle.hp >= 30:
		return
	potions -= 1
	battle.hp = maxi(0, mini(30, battle.hp + 20) - randi_range(4, 7))
	battle.finished = battle.hp == 0
	_refresh_battle("Usaste una poción. El rival contraatacó.")

func _end_battle() -> void:
	if battle.enemy_hp == 0:
		money += 100
		var name := _active_name()
		experience[name] = int(experience.get(name, 0)) + 50
		levels[name] = 5 + int(experience[name]) / 100
		var next_form := {"Bulbasaur": "Ivysaur", "Charmander": "Charmeleon", "Squirtle": "Wartortle"}
		if int(levels[name]) >= 16 and next_form.has(name):
			evolutions[name] = next_form[name]
			team[active].name = next_form[name]
			levels[next_form[name]] = levels[name]
			experience[next_form[name]] = experience[name]
		if trainer != "":
			trainer_remaining -= 1
			if trainer_remaining > 0:
				hp = battle.hp
				_start_battle()
				return
			if not victories.has(trainer):
				victories.append(trainer)
			if trainer == "Líder Aurora":
				badge = true
	trainer = ""
	super._end_battle()
	if badge:
		message = "¡Conseguiste la Medalla Alba! Puedes seguir explorando y completando la Pokédex."
		_update_ui()

func _save() -> void:
	if starter == "" or not loaded:
		return
	var data := {"starter": starter, "team": team, "balls": balls, "active": active}
	data.merge({"version": 4, "area": area, "money": money, "potions": potions, "storage": storage, "seen": seen, "owned": owned, "victories": victories, "badge": badge, "x": player.x, "y": player.y, "experience": experience, "levels": levels, "evolutions": evolutions}, true)
	var error: Error = preload("res://scripts/guardado.gd").write(SAVE_PATH, data)
	if error != OK:
		message = "No se pudo guardar el avance de la aventura."
	else:
		message = "Partida guardada. Se conserva una copia de respaldo."
	_update_ui()

func _register(name: String, captured: bool) -> void:
	if not seen.has(name):
		seen.append(name)
	if captured and not owned.has(name):
		owned.append(name)

func _choose(name: String) -> void:
	_register(name, true)
	super._choose(name)

func _clear_menu(title: String) -> void:
	for child in menu_items.get_children():
		menu_items.remove_child(child)
		child.queue_free()
	menu.title = title
	menu.popup_centered()

func _text(value: String) -> void:
	var label := Label.new()
	label.text = value
	menu_items.add_child(label)

func _button(label: String, action: Callable) -> void:
	var button := Button.new()
	button.text = label
	button.pressed.connect(action)
	menu_items.add_child(button)

func _objective() -> void:
	_clear_menu("Tu aventura")
	_text("El profesor investiga la inquietud de los Pokémon de la región.\nRecorre las rutas, entrena a tu equipo y desafía a Aurora.\n\n1. Elige inicial en el laboratorio.\n2. Explora Ruta 1 y Bosque Brisa.\n3. Vence al Rival en Ruta 2 (Lucía, E).\n4. Desafía a la Líder en Ciudad Aurora (Lucía, E).\n\nVictoria del rival: " + str(victories.has("Rival")) + " · Medalla: " + str(badge))

func _dex() -> void:
	_clear_menu("Pokédex")
	var entries := ""
	for name in SPECIES:
		entries += name + (" · Capturado" if owned.has(name) else (" · Visto" if seen.has(name) else " · Sin registrar")) + "\n"
	_text(entries)

func _shop() -> void:
	_clear_menu("Tienda · $" + str(money))
	_text("Poké Balls: " + str(balls) + " · Pociones: " + str(potions))
	_button("Comprar Poké Ball · $100", _buy.bind(false))
	_button("Comprar poción · $150", _buy.bind(true))

func _buy(potion: bool) -> void:
	var price := 150 if potion else 100
	if money >= price:
		money -= price
		if potion:
			potions += 1
		else:
			balls += 1
		_save()
	_shop()

func _pc() -> void:
	_clear_menu("PC · Almacenamiento")
	_text("Depositar (conserva al menos un Pokémon sano):")
	for i in range(team.size()):
		if i != active:
			_button(str(team[i].name), _deposit.bind(i))
	_text("Retirar:")
	for i in range(mini(storage.size(), 6)):
		_button(str(storage[i].name), _withdraw.bind(i))

func _deposit(index: int) -> void:
	if team.size() > 1 and index != active:
		storage.append(team.pop_at(index))
		if index < active:
			active -= 1
		_save()
	_pc()

func _withdraw(index: int) -> void:
	if team.size() < 6:
		team.append(storage.pop_at(index))
		_save()
	_pc()

func _configure_ally() -> void:
	battle.ally = _active_name()
	battle.level = int(levels.get(_active_name(), 5))
	battle.pp = int(team[active].get("pp", 15))

func _special() -> void:
	var result: String = battle.special_attack()
	team[active].pp = battle.pp
	_refresh_battle(result)

func _select_member(index: int) -> void:
	super._select_member(index)
	if battle != null:
		_configure_ally()
		_refresh_battle("¡Adelante, " + _active_name() + "!")

func _show_team() -> void:
	super._show_team()
	for i in range(team.size()):
		team_list.get_child(i + 1).text += " · Nv. " + str(int(levels.get(str(team[i].name), 5))) + " · EXP " + str(int(experience.get(str(team[i].name), 0)))
