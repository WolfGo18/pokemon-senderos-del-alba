extends RefCounted

const TYPES = {"Bulbasaur": "Planta", "Ivysaur": "Planta", "Charmander": "Fuego", "Charmeleon": "Fuego", "Squirtle": "Agua", "Wartortle": "Agua", "Pidgey": "Volador", "Rattata": "Normal", "Caterpie": "Bicho", "Weedle": "Bicho", "Pikachu": "Eléctrico", "Oddish": "Planta", "Bellsprout": "Planta", "Geodude": "Roca", "Zubat": "Volador", "Sandshrew": "Tierra", "Nidoran": "Veneno", "Spearow": "Volador"}
const SPECIAL = {"Planta": "Látigo Cepa", "Fuego": "Ascuas", "Agua": "Pistola Agua", "Volador": "Tornado", "Normal": "Ataque Rápido", "Bicho": "Picadura", "Eléctrico": "Impactrueno", "Roca": "Lanzarrocas", "Tierra": "Bofetón Lodo", "Veneno": "Picotazo Veneno"}
const STRONG = {"Planta": ["Agua", "Roca", "Tierra"], "Fuego": ["Planta", "Bicho"], "Agua": ["Fuego", "Roca", "Tierra"], "Volador": ["Planta", "Bicho"], "Eléctrico": ["Agua", "Volador"], "Roca": ["Fuego", "Volador", "Bicho"], "Tierra": ["Fuego", "Eléctrico", "Roca", "Veneno"], "Veneno": ["Planta"], "Bicho": ["Planta"]}

static func effectiveness(attack_type: String, target_type: String) -> float:
	if attack_type == "Eléctrico" and target_type == "Tierra":
		return 0.0
	if target_type in STRONG.get(attack_type, []):
		return 2.0
	if attack_type in STRONG.get(target_type, []) or (attack_type == target_type and attack_type in ["Planta", "Fuego", "Agua", "Eléctrico"]):
		return 0.5
	return 1.0
