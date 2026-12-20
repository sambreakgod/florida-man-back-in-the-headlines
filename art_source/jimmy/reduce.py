"""Blender 4.3 background pass. Pass source and destination GLB paths after --."""
import sys
import bpy

source, dest = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=source)
body, = [o for o in bpy.context.scene.objects if o.type == "MESH" and o.find_armature()]
bpy.context.view_layer.objects.active = body
modifier = body.modifiers.new("Game resolution", "DECIMATE")
modifier.ratio = 0.38
bpy.ops.object.modifier_move_to_index(modifier=modifier.name, index=0)
bpy.ops.object.modifier_apply(modifier=modifier.name)
bpy.ops.object.vertex_group_limit_total(group_select_mode="ALL", limit=4)
bpy.ops.object.vertex_group_normalize_all(lock_active=False)
bpy.ops.export_scene.gltf(filepath=dest, export_format="GLB", export_rest_position_armature=True,
                          export_animations=True, export_force_sampling=True)
