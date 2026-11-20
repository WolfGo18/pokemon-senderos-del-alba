extends RefCounted
const P = preload("res://scripts/pokemon_individual.gd")
var ally: Dictionary
var foe: Dictionary
var rng := RandomNumberGenerator.new()
var result := ""
var wild := true
var history: Array[String] = []

func _init(a: Dictionary, b: Dictionary, is_wild: bool = true) -> void:
	ally = a
	foe = b
	wild = is_wild
	rng.randomize()

func enemy_move() -> int:
	var best := -1
	var score := -1.0
	for i in range(foe.moves.size()):
		var move = foe.moves[i]
		if move.pp <= 0:
			continue
		var data = P.MOVES[move.name]
		var value: float = data[1] * P.effectiveness(data[0], P.TYPES[ally.name])
		if value > score:
			best = i
			score = value
	return best

func finish_turn() -> void:
	# Ambos estados residuales se resuelven una vez por turno, incluso tras cambio/objeto.
	if ally.hp > 0 and foe.hp > 0:
		for p in [ally, foe]:
			var line := P.residual(p)
			if line != "": history.append(line)
	if foe.hp <= 0:
		result = "win"
	elif ally.hp <= 0:
		result = "switch"

func attack(index: int) -> void:
	if result != "" or (index >= 0 and (index >= ally.moves.size() or ally.moves[index].pp <= 0)):
		return
	history.clear()
	var other := enemy_move()
	var priority_a: int = P.MOVES[ally.moves[index].name][7] if index >= 0 else 0
	var priority_b: int = P.MOVES[foe.moves[other].name][7] if other >= 0 else 0
	var first: bool = priority_a > priority_b or (priority_a == priority_b and (P.speed(ally) > P.speed(foe) or (P.speed(ally) == P.speed(foe) and rng.randf() < 0.5)))
	if first:
		history.append(P.hit(ally, foe, index, rng))
		history.append(P.hit(foe, ally, other, rng))
	else:
		history.append(P.hit(foe, ally, other, rng))
		history.append(P.hit(ally, foe, index, rng))
	finish_turn()

func counter() -> void:
	history.append(P.hit(foe, ally, enemy_move(), rng))
	finish_turn()

func change(next: Dictionary) -> void:
	if next.hp <= 0 or next.id == ally.id or result not in ["", "switch"]:
		return
	var forced: bool = ally.hp <= 0
	ally = next
	result = ""
	history.assign(["¡Adelante, " + str(ally.name) + "!"])
	if not forced:
		counter()

func capture() -> void:
	if not wild or result != "": return
	history.clear()
	var chance: float = 0.25 + 0.6 * (1.0 - float(foe.hp) / foe.max_hp) + (0.15 if foe.status != "" else 0.0)
	if rng.randf() < chance:
		result = "caught"
		history.append("¡Capturaste a " + str(foe.name) + "!")
	else:
		history.append("La Poké Ball se abrió.")
		counter()

func potion() -> bool:
	if result != "" or ally.hp <= 0 or ally.hp >= ally.max_hp: return false
	ally.hp = mini(ally.max_hp, ally.hp + 20)
	history.assign(["Poción: recuperaste hasta 20 PS."])
	counter()
	return true

func flee() -> void:
	if wild and result == "":
		result = "fled"
		history.assign(["Escapaste sin problemas."])
