extends SceneTree
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	for path in ["res://recursos/externos/bulbasaur/bulbasaur.glb","res://recursos/externos/quaternius/Doctor_Male_Old.gltf"]:
		var node: Node3D = load(path).instantiate()
		root.add_child(node)
		var bounds := AABB()
		var first := true
		for mesh in node.find_children("*","MeshInstance3D",true,false):
			var box: AABB = node.global_transform.affine_inverse()*mesh.global_transform*mesh.get_aabb()
			bounds = box if first else bounds.merge(box)
			first = false
		print(path," BOUNDS ",bounds)
		for anim in node.find_children("*","AnimationPlayer",true,false):
			print("ANIMATIONS ",anim.get_animation_list())
		node.queue_free()
	await process_frame
	quit()
