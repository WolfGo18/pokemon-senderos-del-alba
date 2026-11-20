extends RefCounted

# Balance de esta aventura; los datos son independientes por ejemplar.
const TYPES = {"Bulbasaur": ["Planta", "Veneno"], "Ivysaur": ["Planta", "Veneno"], "Charmander": ["Fuego"], "Charmeleon": ["Fuego"], "Squirtle": ["Agua"], "Wartortle": ["Agua"], "Pidgey": ["Normal", "Volador"], "Rattata": ["Normal"], "Caterpie": ["Bicho"], "Weedle": ["Bicho", "Veneno"], "Pikachu": ["Eléctrico"], "Oddish": ["Planta", "Veneno"], "Bellsprout": ["Planta", "Veneno"], "Geodude": ["Roca", "Tierra"], "Zubat": ["Veneno", "Volador"], "Sandshrew": ["Tierra"], "Nidoran": ["Veneno"], "Spearow": ["Normal", "Volador"]}
# tipo, potencia, precisión, PP, categoría, estado, probabilidad, prioridad
const MOVES = {
	"Placaje": ["Normal", 40, 100, 35, "physical", "", 0, 0],
	"Arañazo": ["Normal", 40, 100, 35, "physical", "", 0, 0],
	"Látigo Cepa": ["Planta", 45, 100, 25, "physical", "", 0, 0],
	"Ascuas": ["Fuego", 40, 100, 25, "special", "Quemadura", 10, 0],
	"Pistola Agua": ["Agua", 40, 100, 25, "special", "", 0, 0],
	"Tornado": ["Volador", 40, 100, 35, "special", "", 0, 0],
	"Picadura": ["Bicho", 60, 100, 20, "physical", "", 0, 0],
	"Impactrueno": ["Eléctrico", 40, 100, 30, "special", "Parálisis", 10, 0],
	"Lanzarrocas": ["Roca", 50, 90, 15, "physical", "", 0, 0],
	"Bofetón Lodo": ["Tierra", 20, 100, 10, "special", "", 0, 0],
	"Picotazo Veneno": ["Veneno", 15, 100, 35, "physical", "Veneno", 30, 0],
	"Ataque Rápido": ["Normal", 40, 100, 30, "physical", "", 0, 1],
	"Mordisco": ["Siniestro", 60, 100, 25, "physical", "", 0, 0],
	"Golpe Cabeza": ["Normal", 70, 100, 15, "physical", "", 0, 0],
	"Doble Filo": ["Normal", 90, 90, 10, "physical", "", 0, 0],
	"Forcejeo": ["Normal", 50, 100, 1, "physical", "", 0, 0]}
const ELEMENTAL = {"Planta": "Látigo Cepa", "Fuego": "Ascuas", "Agua": "Pistola Agua", "Volador": "Tornado", "Normal": "Ataque Rápido", "Bicho": "Picadura", "Eléctrico": "Impactrueno", "Roca": "Lanzarrocas", "Tierra": "Bofetón Lodo", "Veneno": "Picotazo Veneno"}
const EVOLUTIONS = {"Bulbasaur": "Ivysaur", "Charmander": "Charmeleon", "Squirtle": "Wartortle"}
const CHART = {
	"Normal": {"Roca": 0.5, "Fantasma": 0.0, "Acero": 0.5},
	"Planta": {"Agua": 2.0, "Tierra": 2.0, "Roca": 2.0, "Fuego": 0.5, "Planta": 0.5, "Veneno": 0.5, "Volador": 0.5, "Bicho": 0.5, "Dragón": 0.5, "Acero": 0.5},
	"Fuego": {"Planta": 2.0, "Bicho": 2.0, "Hielo": 2.0, "Acero": 2.0, "Fuego": 0.5, "Agua": 0.5, "Roca": 0.5, "Dragón": 0.5},
	"Agua": {"Fuego": 2.0, "Tierra": 2.0, "Roca": 2.0, "Agua": 0.5, "Planta": 0.5, "Dragón": 0.5},
	"Eléctrico": {"Agua": 2.0, "Volador": 2.0, "Planta": 0.5, "Eléctrico": 0.5, "Dragón": 0.5, "Tierra": 0.0},
	"Volador": {"Planta": 2.0, "Bicho": 2.0, "Lucha": 2.0, "Eléctrico": 0.5, "Roca": 0.5, "Acero": 0.5},
	"Veneno": {"Planta": 2.0, "Hada": 2.0, "Veneno": 0.5, "Tierra": 0.5, "Roca": 0.5, "Fantasma": 0.5, "Acero": 0.0},
	"Bicho": {"Planta": 2.0, "Psíquico": 2.0, "Siniestro": 2.0, "Fuego": 0.5, "Lucha": 0.5, "Veneno": 0.5, "Volador": 0.5, "Fantasma": 0.5, "Acero": 0.5, "Hada": 0.5},
	"Roca": {"Fuego": 2.0, "Hielo": 2.0, "Volador": 2.0, "Bicho": 2.0, "Lucha": 0.5, "Tierra": 0.5, "Acero": 0.5},
	"Tierra": {"Fuego": 2.0, "Eléctrico": 2.0, "Veneno": 2.0, "Roca": 2.0, "Acero": 2.0, "Planta": 0.5, "Bicho": 0.5, "Volador": 0.0},
	"Siniestro": {"Psíquico": 2.0, "Fantasma": 2.0, "Lucha": 0.5, "Siniestro": 0.5, "Hada": 0.5}}

static func create(name: String, level: int = 5) -> Dictionary:
	var p := {"id": Crypto.new().generate_random_bytes(12).hex_encode(), "name": name, "level": clampi(level, 1, 50), "xp": 0, "status": "", "moves": [], "pending": [], "learned": [], "iv": [randi_range(0, 8), randi_range(0, 8), randi_range(0, 8), randi_range(0, 8), randi_range(0, 8), randi_range(0, 8)]}
	p.xp = (int(p.level) - 1) * 100
	refresh(p)
	p.hp = p.max_hp
	add_move(p, "Placaje")
	var type: String = TYPES.get(name, ["Normal"])[0]
	if name in ["Pidgey", "Spearow", "Zubat"]:
		type = "Volador"
	add_move(p, ELEMENTAL.get(type, "Ataque Rápido"))
	for threshold in [7, 10, 13]:
		if int(p.level) >= threshold:
			add_move(p, {7: "Mordisco", 10: "Golpe Cabeza", 13: "Doble Filo"}[threshold])
	return p

static func refresh(p: Dictionary) -> void:
	var boost := 12 if p.name in EVOLUTIONS.values() else 0
	var speed_base := 70 if p.name in ["Pikachu", "Rattata", "Spearow", "Pidgey"] else 42
	var bases := [50 + boost, 52 + boost, 48 + boost, 52 + boost, 48 + boost, speed_base + boost]
	if p.name == "Geodude":
		bases = [45, 75, 90, 35, 35, 25]
	for i in range(6):
		p[["max_hp", "attack", "defense", "sp_attack", "sp_defense", "speed"][i]] = int((2 * bases[i] + int(p.iv[i])) * int(p.level) / 100.0) + (int(p.level) + 10 if i == 0 else 5)

static func add_move(p: Dictionary, name: String) -> void:
	if p.learned.has(name):
		return
	p.learned.append(name)
	if p.moves.size() < 4:
		p.moves.append({"name": name, "pp": MOVES[name][3]})
	else:
		p.pending.append(name)

static func gain(p: Dictionary, amount: int) -> String:
	p.xp += amount
	var result := str(p.name) + " ganó " + str(amount) + " EXP."
	var old: int = p.level
	var old_max: int = p.max_hp
	p.level = mini(50, 1 + int(p.xp / 100))
	for threshold in [7, 10, 13]:
		if old < threshold and p.level >= threshold:
			add_move(p, {7: "Mordisco", 10: "Golpe Cabeza", 13: "Doble Filo"}[threshold])
	if p.level > old:
		result += " ¡Nivel " + str(p.level) + "!"
	if p.level >= 16 and EVOLUTIONS.has(p.name):
		var previous: String = p.name
		p.name = EVOLUTIONS[p.name]
		result += " ¡" + previous + " evolucionó a " + str(p.name) + "!"
	refresh(p)
	if p.hp > 0:
		p.hp = mini(p.max_hp, p.hp + p.max_hp - old_max)
	return result

static func heal(p: Dictionary) -> void:
	p.hp = p.max_hp
	p.status = ""
	for move in p.moves:
		move.pp = MOVES[move.name][3]

static func migrate(raw: Dictionary, legacy_levels: Dictionary = {}) -> Dictionary:
	var name: String = str(raw.get("name", "Bulbasaur"))
	if not TYPES.has(name):
		name = "Bulbasaur"
	var p := create(name, int(raw.get("level", legacy_levels.get(name, 5))))
	if raw.has("id"):
		p.id = str(raw.id)
		p.xp = maxi(0, int(raw.get("xp", 0)))
		if raw.get("iv") is Array and raw.iv.size() == 6:
			p.iv = raw.iv.map(func(v): return clampi(int(v), 0, 8))
		p.status = raw.get("status", "") if raw.get("status", "") in ["", "Veneno", "Parálisis", "Quemadura"] else ""
		p.moves = []
		for move in raw.get("moves", []):
			if move is Dictionary and MOVES.has(move.get("name", "")) and p.moves.size() < 4:
				p.moves.append({"name": move.name, "pp": clampi(int(move.get("pp", 0)), 0, MOVES[move.name][3])})
		if p.moves.is_empty():
			p.moves.append({"name": "Placaje", "pp": 35})
		p.pending = raw.get("pending", []).filter(func(v): return MOVES.has(v))
		p.learned = raw.get("learned", []).filter(func(v): return MOVES.has(v))
	refresh(p)
	p.hp = clampi(int(raw.get("hp", p.max_hp)), 0, p.max_hp)
	return p

static func effectiveness(kind: String, types: Array) -> float:
	var value := 1.0
	for type in types:
		value *= float(CHART.get(kind, {}).get(type, 1.0))
	return value

static func speed(p: Dictionary) -> int:
	return maxi(1, int(p.speed / (2 if p.status == "Parálisis" else 1)))

static func hit(attacker: Dictionary, target: Dictionary, move_index: int, rng: RandomNumberGenerator) -> String:
	if attacker.hp <= 0 or target.hp <= 0:
		return ""
	if attacker.status == "Parálisis" and rng.randf() < 0.25:
		return str(attacker.name) + " está paralizado."
	var name := "Forcejeo"
	if move_index >= 0 and move_index < attacker.moves.size():
		if attacker.moves[move_index].pp <= 0:
			return "Sin PP."
		name = attacker.moves[move_index].name
		attacker.moves[move_index].pp -= 1
	var move: Array = MOVES[name]
	var log_text := str(attacker.name) + " usó " + name + ". "
	if rng.randi_range(1, 100) > move[2]:
		return log_text + "Falló."
	var mult := effectiveness(move[0], TYPES[target.name])
	if mult == 0:
		return log_text + "No afecta."
	var attack_stat: float = attacker.attack if move[4] == "physical" else attacker.sp_attack
	var defense_stat: float = target.defense if move[4] == "physical" else target.sp_defense
	if attacker.status == "Quemadura" and move[4] == "physical":
		attack_stat *= 0.5
	var stab := 1.5 if move[0] in TYPES[attacker.name] else 1.0
	var damage := maxi(1, int(((2.0 * attacker.level / 5 + 2) * move[1] * attack_stat / defense_stat / 50 + 2) * stab * mult * rng.randf_range(0.85, 1.0)))
	target.hp = maxi(0, target.hp - damage)
	log_text += str(damage) + " PS." + (" ¡Supereficaz!" if mult > 1 else (" Poco eficaz." if mult < 1 else ""))
	var immune: bool = (move[5] == "Veneno" and ("Veneno" in TYPES[target.name] or "Acero" in TYPES[target.name])) or (move[5] == "Quemadura" and "Fuego" in TYPES[target.name]) or (move[5] == "Parálisis" and "Eléctrico" in TYPES[target.name])
	if target.hp > 0 and target.status == "" and not immune and move[5] != "" and rng.randi_range(1, 100) <= move[6]:
		target.status = move[5]
		log_text += " " + str(move[5]) + "."
	if name == "Forcejeo":
		attacker.hp = maxi(0, attacker.hp - maxi(1, int(attacker.max_hp / 4)))
	return log_text

static func residual(p: Dictionary) -> String:
	if p.hp > 0 and p.status in ["Veneno", "Quemadura"]:
		p.hp = maxi(0, p.hp - maxi(1, int(p.max_hp / (8 if p.status == "Veneno" else 16))))
		return str(p.name) + " sufre " + str(p.status) + "."
	return ""
