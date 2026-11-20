extends RefCounted
const P = preload("res://scripts/pokemon_individual.gd")
const Writer = preload("res://scripts/guardado.gd")

static func valid(d: Variant) -> bool:
	if not d is Dictionary or d.get("starter", "") not in ["Bulbasaur", "Charmander", "Squirtle"]: return false
	if not d.get("team") is Array or d.team.is_empty() or d.team.size() > 6: return false
	if d.has("storage") and not d.storage is Array: return false
	for member in d.team + d.get("storage", []):
		if not member is Dictionary or not P.TYPES.has(member.get("name", "")): return false
		for key in ["hp", "level", "xp"]:
			if member.has(key) and typeof(member[key]) not in [TYPE_INT, TYPE_FLOAT]: return false
		for key in ["iv", "moves", "pending", "learned"]:
			if member.has(key) and not member[key] is Array: return false
	for key in ["area", "money", "potions", "balls", "active", "x", "y"]:
		if d.has(key) and typeof(d[key]) not in [TYPE_INT, TYPE_FLOAT]: return false
	for key in ["storage", "seen", "owned", "victories"]:
		if d.has(key) and not d[key] is Array: return false
	for key in ["experience", "levels", "evolutions", "quests", "options"]:
		if d.has(key) and not d[key] is Dictionary: return false
	return true

static func read(path: String) -> Dictionary:
	for candidate in [path, path + ".bak"]:
		if FileAccess.file_exists(candidate):
			var parsed = parse(FileAccess.get_file_as_string(candidate))
			if valid(parsed): return {"data": parsed, "recovered": candidate != path}
	return {"data": {}, "recovered": false}

static func token(path: String) -> String:
	return FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""

static func write(path: String, data: Dictionary, expected: String) -> Error:
	var lock_path := path + ".lock"
	if DirAccess.make_dir_absolute(lock_path) != OK: return ERR_BUSY
	var result := write_locked(path, data, expected)
	DirAccess.remove_absolute(lock_path)
	return result

static func parse(text: String) -> Variant:
	var parser := JSON.new()
	return parser.data if parser.parse(text) == OK else null

static func write_locked(path: String, data: Dictionary, expected: String) -> Error:
	if token(path) != expected: return ERR_BUSY
	if not valid(data): return ERR_INVALID_DATA
	# Si el archivo principal está dañado, preserva aparte el respaldo válido.
	if FileAccess.file_exists(path) and not valid(parse(FileAccess.get_file_as_string(path))):
		if FileAccess.file_exists(path + ".bak"):
			var copy_error := DirAccess.copy_absolute(path + ".bak", path + ".recuperado")
			if copy_error != OK: return copy_error
	return Writer.write(path, data)
