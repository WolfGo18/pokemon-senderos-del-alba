extends SceneTree

func _initialize() -> void:
	var saver = load("res://scripts/guardado.gd")
	var path := "res://pruebas/partida_prueba.json"
	assert(saver.write(path, {"team": [{"name": "Pidgey", "hp": 10}], "badge": false}) == OK)
	assert(saver.write(path, {"team": [{"name": "Pidgey", "hp": 20}], "badge": true}) == OK)
	var current = JSON.parse_string(FileAccess.get_file_as_string(path))
	var previous = JSON.parse_string(FileAccess.get_file_as_string(path + ".bak"))
	assert(current.badge and current.team[0].hp == 20)
	assert(not previous.badge and previous.team[0].hp == 10)
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path + ".bak")
	print("PASS: escritura y respaldo de la versión anterior en archivo aislado")
	quit()
