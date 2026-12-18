# Asset replacement and licensing

This build uses procedural stand-ins. The character concept image was unavailable. Jimmy’s description informed the cap, vest, arm markings, shorts and shoes. Facial detail, missing teeth, hair, tattoos, fabric damage and realistic anatomy need an art pass. All people currently share one articulated mannequin with tint and height variants.

## Character pipeline

1. Author a human-scale rig as glTF 2.0 GLB, feet at origin, +Y up, facing local −Z after import. Keep the source and import settings under version control. Put imports in a new `pc/assets/characters/` directory.
2. Keep `jimmy.tscn` and `resident.tscn` as gameplay bodies. Instance the imported model under `figure.tscn`. Replace the procedural joint construction and pose code in `figure.gd`. Preserve the shirt, flesh and hat inputs, `play(clip, seconds)`, `animate(dt, speed, air, duck, holding)` and the knockdown signal.
3. Use an AnimationTree locomotion blend for idle, walk, jog and sprint. Layer crouch, airborne and carry poses. Add one-shots for pickup, throw, punch, kick, hit, stretch and fall with recovery. Keep translation on the gameplay body. Match strike contact to the windup in Jimmy’s script. Attach a hand socket to drive the carried body's target.
4. For physical knockdowns, connect `knocked_down` to a Skeleton3D physical bone simulation. Implement capsule handoff, safe standing placement and get-up blending before enabling it. The current animation is a timed tilt and recovery only.
5. Verify the 1.8 m standing capsule, crouched head clearance, orbit camera, hand alignment, doors, truck transitions and the mission throw.

## World pipeline

The park is assembled in `park.gd`. Replace one lot or prop at a time with PackedScene instances. Preserve pivots and register collision footprints with the navigation grid. Separate decorative meshes from collision proxies. Keep the pickup origin near ground level and preserve its four wheel pivots. Props need centred origins and plausible dimensions and mass. Replace box proxies with convex hulls where rolling or stacking matters.

Supply base colour, normal and packed occlusion/roughness/metallic maps. Prefer instancing repeated foliage, mesh LODs and visibility ranges. The prototype shares meshes and rough materials, culls small details at 32 m and limits sunlight shadows to 62 m. Profile a full street before raising these budgets.

## Rights register

| Content | Origin and status |
|---|---|
| Geometry, procedural noise setup, menu illustration, poses and article copy | Created for this project in GDScript. No extracted commercial assets or third-party packs. |
| Fonts | System font lookup with Godot fallback. No system font files redistributed. |
| Runtime | Godot 4.3 stable, MIT, with bundled third-party components. Distribute the engine [license](https://github.com/godotengine/godot/blob/4.3-stable/LICENSE.txt) and [third-party notices](https://github.com/godotengine/godot/blob/4.3-stable/COPYRIGHT.txt) with builds. |

Before integrating external work, record the author, source URL, license version, commercial and redistribution rights, modifications, required attribution and proof of purchase or permission. No rights to future art are assumed.
