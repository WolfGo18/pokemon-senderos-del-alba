extends Node3D
## Independent visual prototype. Never reads or writes the adventure save.

var player: CharacterBody3D
var model: Node3D
var camera: Camera3D
var phase := 0.0
var overview := false
var paused := false
var zoom := 19.0
var limbs: Array[Node3D] = []
var hint: Label
var dialog: PanelContainer
var dialog_text: Label
var clock_time := 0.0
var water: Node3D
var companion: CharacterBody3D
const IMPORTED = preload("res://scripts/modelo_importado.gd")
const TREES = [Vector3(-12,0,-8),Vector3(-9,0,-9),Vector3(-3,0,-9),Vector3(1,0,-9),Vector3(10,0,-8),Vector3(12,0,-5),Vector3(-12,0,-3),Vector3(-12,0,5),Vector3(-10,0,9),Vector3(-6,0,9),Vector3(5,0,9),Vector3(11,0,9),Vector3(12,0,4.8)]

func _ready() -> void:
	DisplayServer.window_set_title("Pokémon: Senderos del Alba · Pueblo Alba 3D · Bulbasaur")
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("b9dce2")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d5e8ff")
	env.ambient_light_energy = 0.25
	env.ambient_light_sky_contribution = 0.0
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55,-32,0)
	sun.light_color = Color("fff0cf")
	sun.light_energy = 0.45
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 65.0
	sun.shadow_bias = 0.04
	add_child(sun)
	var village: Node3D = load("res://recursos/modelos_3d/pueblo_alba.glb").instantiate()
	add_child(village)
	water = village.find_child("Estanque",true,false)
	_collider(Vector3(0,-0.22,0),Vector3(29,0.4,23))
	_collider(Vector3(-6,1.5,-3.8),Vector3(4.8,3.0,3.9))
	_collider(Vector3(5.7,1.5,-4.4),Vector3(5.7,3.0,3.9))
	_collider(Vector3(-6.5,.6,5),Vector3(3.4,1.3,.9))
	_collider(Vector3(-2.8,.6,4.8),Vector3(1.35,1.3,.22))
	_collider(Vector3(7.5,.3,5.8),Vector3(5.1,.9,3.1))
	for p in TREES:
		_collider(p + Vector3(0,1,0),Vector3(.65,2,.65))
	for x in [-3,3,-10,10]:
		_collider(Vector3(x,1,1 if abs(x)==3 else 2.2),Vector3(.25,2,.25))
	for x in [-14.2,14.2]: _collider(Vector3(x,1,0),Vector3(.4,3,23))
	for z in [-11.1,10.4]: _collider(Vector3(0,1,z),Vector3(29,3,.4))
	player = CharacterBody3D.new()
	player.name = "Entrenador"
	player.position = Vector3(0,.3,5.8)
	add_child(player)
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = .28
	capsule.height = 1.65
	shape.shape = capsule
	shape.position.y = .83
	player.add_child(shape)
	model = load("res://recursos/modelos_3d/entrenador.glb").instantiate()
	player.add_child(model)
	for limb in ["PiernaIzquierda","PiernaDerecha","BrazoIzquierda","BrazoDerecha"]:
		limbs.append(model.find_child(limb,true,false) as Node3D)
	companion = preload("res://scripts/companero_3d.gd").new()
	companion.name = "Bulbasaur"
	companion.target = player
	companion.position = Vector3(0,.15,7.3)
	add_child(companion)
	_downloaded_scenery()
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = zoom
	camera.far = 120
	add_child(camera)
	camera.position = Vector3(0,17,22)
	camera.look_at(Vector3(0,0,1.5))
	camera.current = true
	_label_3d("TU CASA",Vector3(-6,2.7,-1.65))
	_label_3d("LABORATORIO ALBA",Vector3(5.7,2.7,-2.25))
	_ui()

func _downloaded_scenery() -> void:
	var professor: Node3D = load("res://recursos/externos/quaternius/Doctor_Male_Old.gltf").instantiate()
	add_child(professor)
	IMPORTED.fit(professor,1.85)
	# A local palette for Professor Alba; keep the downloaded asset unchanged.
	var palette := {"Skin":Color("a66e4f"),"Main":Color("efebe0"),"Hair":Color("bcb8ae")}
	for mesh in professor.find_children("*","MeshInstance3D",true,false):
		for surface in mesh.mesh.get_surface_count():
			var material = mesh.get_active_material(surface)
			if material is StandardMaterial3D and palette.has(material.resource_name):
				material.albedo_color = palette[material.resource_name]
	professor.position += Vector3(7.6,0,-1.1)
	IMPORTED.animate(professor,"Idle")
	_collider(Vector3(7.6,.8,-1.1),Vector3(.6,1.6,.6))
	for entry in [["rock_smallA",Vector3(9.7,0,6.9),.45],["rock_smallA",Vector3(5.6,0,6.9),.3],["flower_purpleA",Vector3(-4.1,0,7.7),.5],["flower_yellowC",Vector3(-4.8,0,7.9),.45],["flower_purpleA",Vector3(3.9,0,7.6),.45]]:
		var prop: Node3D = load("res://recursos/externos/kenney/"+entry[0]+".glb").instantiate()
		add_child(prop)
		IMPORTED.fit(prop,entry[2])
		prop.position += entry[1]

func _collider(at: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	add_child(body)
	body.position = at

func _label_3d(text: String, at: Vector3) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 40
	label.pixel_size = .007
	label.position = at
	label.modulate = Color("fff2d4")
	label.outline_modulate = Color("253d46")
	label.outline_size = 10
	add_child(label)

func _style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(.055,.12,.16,.92)
	s.corner_radius_top_left = 14
	s.corner_radius_top_right = 14
	s.corner_radius_bottom_left = 14
	s.corner_radius_bottom_right = 14
	s.content_margin_left = 20
	s.content_margin_right = 20
	s.content_margin_top = 13
	s.content_margin_bottom = 13
	return s

func _ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(root)
	var header := PanelContainer.new()
	header.position = Vector2(20,18)
	header.add_theme_stylebox_override("panel",_style())
	root.add_child(header)
	var titles := VBoxContainer.new()
	header.add_child(titles)
	var eyebrow := Label.new()
	eyebrow.text = "POKÉMON  /  SENDEROS DEL ALBA"
	eyebrow.add_theme_font_size_override("font_size",13)
	eyebrow.modulate = Color("f4cc7a")
	titles.add_child(eyebrow)
	var title := Label.new()
	title.text = "Pueblo Alba"
	title.add_theme_font_size_override("font_size",28)
	titles.add_child(title)
	var sub := Label.new()
	sub.text = "Explora con Bulbasaur"
	sub.add_theme_font_size_override("font_size",13)
	titles.add_child(sub)
	var actions := HBoxContainer.new()
	root.add_child(actions)
	actions.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	actions.offset_left = -285
	actions.offset_right = -20
	actions.offset_top = 20
	actions.offset_bottom = 58
	for entry in [["Vista aérea",_toggle_view],["Volver al juego",_back]]:
		var button := Button.new()
		button.text = entry[0]
		button.custom_minimum_size.y = 38
		button.pressed.connect(entry[1])
		actions.add_child(button)
	var footer := PanelContainer.new()
	root.add_child(footer)
	footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	footer.offset_left = 20
	footer.offset_right = -20
	footer.offset_top = -93
	footer.offset_bottom = -18
	footer.add_theme_stylebox_override("panel",_style())
	var lines := VBoxContainer.new()
	footer.add_child(lines)
	hint = Label.new()
	hint.add_theme_font_size_override("font_size",16)
	lines.add_child(hint)
	var controls := Label.new()
	controls.text = "WASD / flechas: caminar    Shift: correr    E: explorar    V: vista aérea    Rueda: zoom"
	controls.add_theme_font_size_override("font_size",13)
	controls.modulate = Color("b8d2d7")
	lines.add_child(controls)
	dialog = PanelContainer.new()
	root.add_child(dialog)
	dialog.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	dialog.offset_left = -250
	dialog.offset_right = 250
	dialog.offset_top = -95
	dialog.offset_bottom = 95
	dialog.add_theme_stylebox_override("panel",_style())
	var content := VBoxContainer.new()
	dialog.add_child(content)
	dialog_text = Label.new()
	dialog_text.custom_minimum_size = Vector2(460,110)
	dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_text.add_theme_font_size_override("font_size",18)
	content.add_child(dialog_text)
	var close := Button.new()
	close.text = "Seguir explorando · E / Esc"
	close.pressed.connect(_close_dialog)
	content.add_child(close)
	dialog.hide()

func _physics_process(delta: float) -> void:
	clock_time += delta
	companion.frozen = paused
	var direction := Vector3.ZERO
	if not paused:
		direction.x = float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
		direction.z = float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
	direction = direction.normalized()
	var speed := 5.0 if Input.is_physical_key_pressed(KEY_SHIFT) else 3.1
	player.velocity.x = direction.x * speed
	player.velocity.z = direction.z * speed
	if not player.is_on_floor(): player.velocity.y -= 18 * delta
	else: player.velocity.y = 0
	player.move_and_slide()
	var walking := Vector2(player.velocity.x,player.velocity.z).length() > .1
	if walking:
		model.rotation.y = lerp_angle(model.rotation.y,atan2(direction.x,direction.z),minf(12*delta,1))
		phase += delta * speed * 3.6
	model.position.y = absf(sin(phase))*.035 if walking else sin(clock_time*2)*.008
	for i in limbs.size():
		if is_instance_valid(limbs[i]):
			var target := sin(phase)*.48*(1 if i in [0,3] else -1) if walking else 0.0
			limbs[i].rotation.x = lerpf(limbs[i].rotation.x,target,minf(15*delta,1))
	var focus := Vector3(clampf(player.position.x,-5,5),0,clampf(player.position.z-2.5,-4,2))
	if overview: focus = Vector3.ZERO
	var offset := Vector3(0,19,24) if overview else Vector3(0,14,18)
	camera.position = camera.position.lerp(focus+offset,1-exp(-4*delta))
	camera.rotation_degrees = Vector3(-38,0,0)
	camera.size = lerpf(camera.size,28.0 if overview else zoom,1-exp(-5*delta))
	if is_instance_valid(water): water.scale.y = 1 + sin(clock_time*1.6)*.12
	var nearby := _nearby()
	hint.text = "E · " + nearby if not nearby.is_empty() else "Explora el pueblo y acércate al cartel, a tu casa o al laboratorio."
	if player.position.y < -3: player.position = Vector3(0,1,5.8)

func _nearby() -> String:
	var p := Vector2(player.position.x,player.position.z)
	if p.distance_to(Vector2(7.6,-1.1)) < 1.6: return "Profesor Alba"
	if p.distance_to(Vector2(-6,-1.45)) < 1.8: return "Tu casa"
	if p.distance_to(Vector2(5.7,-2.05)) < 1.8: return "Laboratorio del profesor"
	if p.distance_to(Vector2(-2.8,4.8)) < 1.8: return "Bienvenido a Pueblo Alba"
	if p.distance_to(Vector2(7.5,4)) < 2: return "Estanque del pueblo"
	return ""

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP: zoom = maxf(12,zoom-1)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoom = minf(23,zoom+1)
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_V: _toggle_view()
			KEY_ESCAPE:
				if paused: _close_dialog()
				else: _show_dialog("Prueba visual 3D\nEsta zona no modifica tu partida. Usa «Volver al juego» para abrir la aventura del capítulo 1.")
			KEY_E:
				if paused: _close_dialog()
				else:
					var place := _nearby()
					if not place.is_empty():
						var messages := {"Tu casa":"Tu casa\nAquí comienza la aventura. El interior 3D se construirá en la siguiente etapa.","Laboratorio del profesor":"Laboratorio Alba\nAquí elegiremos a nuestro compañero Pokémon. Esta prueba todavía no incluye interiores ni combates 3D.","Bienvenido a Pueblo Alba":"¡Bienvenido a Pueblo Alba!\nUna nueva perspectiva para Senderos del Alba. Recorre los caminos y prueba la vista aérea con V.","Estanque del pueblo":"Un momento de calma\nEl agua, los jardines y las sombras dan vida al nuevo pueblo."}
						messages["Profesor Alba"] = "Profesor Alba\n¡Bulbasaur ya está listo para acompañarte! Camina por el pueblo: te seguirá por el camino que recorras. Usa Shift para correr."
						_show_dialog(messages[place])

func _toggle_view() -> void:
	overview = not overview

func _show_dialog(text: String) -> void:
	paused = true
	dialog_text.text = text
	dialog.show()

func _close_dialog() -> void:
	paused = false
	dialog.hide()

func _back() -> void:
	get_tree().change_scene_to_file("res://escenas/pueblo.tscn")
