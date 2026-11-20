extends SceneTree

func _initialize() -> void:
	var model = load("res://scripts/combate.gd")
	var win = model.new()
	win.enemy_hp = 1
	win.attack()
	assert(win.finished and win.enemy_hp == 0 and win.hp == 30)
	win.attack()
	assert(win.hp == 30)
	var lose = model.new()
	lose.hp = 1
	lose.attack()
	assert(lose.finished and lose.hp == 0)
	var escape = model.new()
	escape.flee()
	assert(escape.finished and escape.hp == 30 and escape.enemy_hp == 24)
	print("PASS: victoria sin contraataque, derrota, huida y fin de combate")
	var caught = model.new()
	caught.catch_pokemon(0.0)
	assert(caught.captured and caught.finished and caught.hp == 30)
	var failed = model.new()
	failed.catch_pokemon(0.99)
	assert(not failed.captured and failed.hp < 30)
	var weakened = model.new()
	weakened.enemy_hp = 1
	weakened.catch_pokemon(0.8)
	assert(weakened.captured)
	print("PASS: captura, fallo con contraataque y ventaja al debilitar")
	var swap = model.new()
	swap.switch_to(20)
	assert(swap.hp >= 13 and swap.hp <= 16 and swap.enemy_hp == 24)
	swap.hp = 0
	swap.finished = true
	swap.switch_to(18, true)
	assert(swap.hp == 18 and not swap.finished)
	swap.switch_to(0)
	assert(swap.hp == 18)
	swap.flee()
	swap.switch_to(30)
	assert(swap.finished and swap.hp == 18)
	print("PASS: cambio con contraataque, relevo sin daño, rechazo de debilitado y combate terminado")
	quit()
