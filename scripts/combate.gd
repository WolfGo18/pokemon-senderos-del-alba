extends RefCounted

var hp := 30
var enemy_hp := 24
var enemy := "Pidgey"
var finished := false
var captured := false
const Data = preload("res://scripts/datos_pokemon.gd")
var ally := "Bulbasaur"
var level := 5
var enemy_status := ""
var ally_status := ""
var pp := 15

func special_attack() -> String:
	if finished or pp <= 0:
		return "No quedan PP. Usa Placaje o cambia de Pokémon."
	pp -= 1
	if randf() < 0.05:
		hp = maxi(0, hp - randi_range(4, 7))
		finished = hp == 0
		return "El movimiento falló. El rival contraatacó."
	var kind: String = Data.TYPES.get(ally, "Normal")
	var multiplier: float = Data.effectiveness(kind, Data.TYPES.get(enemy, "Normal"))
	var damage := int((6 + level / 2) * multiplier)
	enemy_hp = maxi(0, enemy_hp - damage)
	var log_text: String = str(Data.SPECIAL.get(kind, "Ataque Rápido")) + ": " + str(damage) + " de daño."
	if multiplier == 2:
		log_text += " ¡Supereficaz!"
	elif multiplier == 0:
		log_text += " No afecta al rival."
	elif multiplier < 1:
		log_text += " Poco eficaz."
	if enemy_hp > 0 and multiplier > 0 and randf() < 0.25 and kind in ["Eléctrico", "Veneno"]:
		enemy_status = "Parálisis" if kind == "Eléctrico" else "Veneno"
		log_text += " Estado: " + enemy_status + "."
	if enemy_status == "Veneno":
		enemy_hp = maxi(0, enemy_hp - 3)
	if enemy_hp == 0:
		finished = true
		return log_text + " ¡Victoria!"
	if enemy_status != "Parálisis" or randf() >= 0.25:
		hp = maxi(0, hp - randi_range(4, 7))
		log_text += " El rival contraatacó."
	else:
		log_text += " El rival está paralizado."
	finished = hp == 0
	return log_text

func switch_to(health: int, forced: bool = false) -> String:
	if health <= 0 or (finished and not (forced and hp == 0)):
		return "No se puede cambiar a ese Pokémon."
	hp = health
	finished = false
	if not forced:
		hp = maxi(0, hp - randi_range(4, 7))
		finished = hp == 0
	return "¡Otro Pokémon entra al combate!" + (" El rival contraatacó." if not forced else "")

func catch_pokemon(roll: float = -1.0) -> String:
	if finished:
		return "El combate terminó."
	var chance := 0.25 + 0.65 * (1.0 - float(enemy_hp) / 24.0)
	if (randf() if roll < 0 else roll) < chance:
		captured = true
		finished = true
		return "¡Capturaste a " + enemy + "!"
	hp = maxi(0, hp - randi_range(4, 7))
	finished = hp == 0
	return "¡Escapó de la Poké Ball y contraatacó!" + (" Tu compañero se debilitó." if finished else "")

func attack() -> String:
	if finished:
		return "El combate terminó."
	enemy_hp = maxi(0, enemy_hp - randi_range(7, 10))
	if enemy_hp == 0:
		finished = true
		return "¡El Pokémon rival se debilitó! Has ganado."
	hp = maxi(0, hp - randi_range(4, 7))
	if hp == 0:
		finished = true
		return "Tu compañero se debilitó. Te llevaremos al Centro Pokémon."
	return "Tu compañero usó Placaje. " + enemy + " respondió con Placaje."

func flee() -> String:
	finished = true
	return "Escapaste sin problemas."
