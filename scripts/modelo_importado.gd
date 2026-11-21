extends RefCounted

static func fit(node: Node3D, height: float) -> void:
	var bounds := AABB()
	var first := true
	for mesh in node.find_children("*", "MeshInstance3D", true, false):
		# Older glTF exporters defaulted several painted surfaces to metallic.
		for surface in mesh.mesh.get_surface_count():
			var material = mesh.get_active_material(surface)
			if material is StandardMaterial3D:
				var matte: StandardMaterial3D = material.duplicate()
				matte.metallic = 0.0
				matte.roughness = .85
				mesh.set_surface_override_material(surface,matte)
		var box: AABB = node.global_transform.affine_inverse() * mesh.global_transform * mesh.get_aabb()
		bounds = box if first else bounds.merge(box)
		first = false
	if not first and bounds.size.y > 0.00001:
		var factor := height / bounds.size.y
		node.scale = Vector3.ONE * factor
		node.position.y = -bounds.position.y * factor

static func animate(node: Node3D, clip: String) -> AnimationPlayer:
	var players := node.find_children("*", "AnimationPlayer", true, false)
	if players.is_empty(): return null
	var animator: AnimationPlayer = players[0]
	if animator.has_animation(clip):
		animator.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
		animator.play(clip)
	return animator
