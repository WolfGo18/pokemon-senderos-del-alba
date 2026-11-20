extends SceneTree
const P = preload("res://scripts/pokemon_individual.gd")
const B = preload("res://scripts/batalla_individual.gd")
func _initialize() -> void:
	var failed := false
	for name in ["Bulbasaur", "Charmander", "Squirtle"]:
		var victories := 0
		for seed_value in range(50):
			seed(seed_value)
			var a := P.create(name, 5)
			var b := P.create({"Bulbasaur": "Charmander", "Charmander": "Squirtle", "Squirtle": "Bulbasaur"}[name], 4)
			b.moves = [{"name": "Placaje", "pp": 35}]
			var fight := B.new(a, b, false)
			fight.rng.seed = seed_value
			var used := 0
			for turn in range(50):
				if fight.result != "": break
				if a.hp < a.max_hp * 0.45 and used < 2:
					fight.potion()
					used += 1
				else: fight.attack(0)
			if fight.result == "win": victories += 1
		print(name + ": " + str(victories) + "/50 victorias iniciales con hasta 2 pociones")
		if victories < 40: failed = true
	quit(1 if failed else 0)
