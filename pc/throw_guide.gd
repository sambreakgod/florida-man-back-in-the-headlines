extends Node3D
var dots = []
const STEP = .055


func _ready():
	var material = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("ffe190")
	for i in 32:
		var dot = Art.piece(self, Vector3.ZERO, Vector3.ONE * .051, "ffe190", "egg")
		dot.material_override = material
		dots.append(dot)
	hide()


func predict(player, item, direction):
	visible = item != null
	if not item:
		return
	var v = item.launch_velocity(direction)
	var start = item.global_position
	var space = get_world_3d().direct_space_state
	var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
	var blocked = false
	var query = PhysicsRayQueryParameters3D.new()
	query.exclude = [player.get_rid(), item.get_rid()]
	for dot in dots:
		dot.visible = not blocked
		if blocked:
			continue
		var end = start + v * STEP + Vector3.DOWN * gravity * STEP * STEP * .5
		query.from = start
		query.to = end
		var hit = space.intersect_ray(query)
		blocked = not hit.is_empty()
		dot.global_position = hit.position if blocked else end
		dot.scale = Vector3.ONE * (.15 if blocked else .051)
		start = end
		v.y -= gravity * STEP
		v *= max(0, 1 - STEP * ProjectSettings.get_setting("physics/3d/default_linear_damp"))
