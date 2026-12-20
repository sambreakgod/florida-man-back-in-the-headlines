extends SceneTree


# Convert the optimized Blender export into one self-contained Godot scene.
func _initialize():
	var doc = GLTFDocument.new()
	var state = GLTFState.new()
	var imported = doc.append_from_file(OS.get_cmdline_user_args()[0], state)
	assert(imported == OK)
	var model = doc.generate_scene(state)
	model.name = "Jimmy"
	var rig = model.get_node("Armature/Skeleton3D")
	assert(rig.get_bone_count() == 57)
	var body = rig.get_child(0)
	body.name = "Body"
	var material = body.mesh.surface_get_material(0)
	var image = material.albedo_texture.get_image()
	image.resize(1536, 1536, Image.INTERPOLATE_LANCZOS)
	image.generate_mipmaps()
	var tex = PortableCompressedTexture2D.new()
	tex.keep_compressed_buffer = true
	tex.create_from_image(image, PortableCompressedTexture2D.COMPRESSION_MODE_LOSSY, false, .94)
	material.albedo_texture = tex
	material.metallic = 0
	material.roughness = .83
	material.metallic_specular = .25
	var ap = model.get_node("AnimationPlayer")
	for clip in ["01 Nose Pick", "02 Bum Scratch", "03 Yawn Stretch Fart and Look Around"]:
		assert(ap.has_animation(clip))
	var audio = AudioStreamWAV.new()
	audio.format = AudioStreamWAV.FORMAT_16_BITS
	audio.mix_rate = 44100
	audio.data = FileAccess.get_file_as_bytes(OS.get_cmdline_user_args()[1])
	assert(audio.data.size() > 0)
	var audio_result = ResourceSaver.save(audio, "res://jimmy_fart.res", ResourceSaver.FLAG_COMPRESS)
	assert(audio_result == OK)
	var run = ap.get_animation("Drunk Run Forward")
	run.loop_mode = Animation.LOOP_LINEAR
	# Local Y on this armature points down the track. Preserve lateral sway
	# and vertical bounce while removing the linear displacement of the cycle.
	var track = run.find_track("Armature/Skeleton3D:mixamorig_Hips", Animation.TYPE_POSITION_3D)
	var count = run.track_get_key_count(track)
	var start = run.track_get_key_value(track, 0)
	var finish = run.track_get_key_value(track, count - 1)
	for k in count:
		var pos = run.track_get_key_value(track, k)
		pos.y -= lerpf(start.y, finish.y, run.track_get_key_time(track, k) / run.length)
		run.track_set_key_value(track, k, pos)
	rig.reset_bone_poses()
	model.position.y = -body.mesh.get_aabb().position.y
	model.rotation.y = PI
	var packed = PackedScene.new()
	var result = packed.pack(model)
	assert(result == OK)
	var saved = ResourceSaver.save(packed, "res://jimmy_model.scn", ResourceSaver.FLAG_COMPRESS)
	assert(saved == OK)
	print(body.mesh.surface_get_array_index_len(0) / 3, " triangles")
	model.free()
	quit()
