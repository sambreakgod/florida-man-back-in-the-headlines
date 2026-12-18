# Asset replacement and licensing

Phase 6 uses a reduced MakeHuman mesh, procedural accessories and placeholder scenery. The character concept image was unavailable. Jimmy’s description informed the cap, vest, arm markings, shorts and shoes. Facial detail, missing teeth, hair, tattoos, fabric damage and realistic anatomy need an art pass. Residents share one skinned body with variations in scale, colour and accessories. The wardrobe shader places clothing by rest coordinates. Seams, hair and hands still need work.

## Phase 6 environment resources

The four original PNG atlases in `art_source/` were created for this project with OpenAI image generation. They are synthetic, including the window reflections. No imagery or meshes from commercial games are included. No third-party sky or texture downloads are used. The code and the generated artwork have separate provenance from the MakeHuman base mesh below.

Run this from `pc/` with standard Godot 4.3 to rebuild `media/*.res` after replacing the sources.

```sh
godot --headless --script "$PWD/../art_source/bake.gd"
```

The baker cuts atlas regions, blends opposing tile edges, derives normal maps from brightness and generates mipmaps. Adjust the pixel regions for new atlas sizes. The ground and housing inputs are 1254 × 1254. The foliage crops have individual bounds. The sky covers the upper hemisphere with horizontal repetition.

- `plants.gd` builds a shared arched palm crown, crossed grass cards and a distant tree border.
- `scenery.gd` groups static decorations into MultiMeshes by cell and material. Keep interactive, animated and individually hidden objects outside these groups.
- `park.gd`, `art.gd` and `weather.gd` bind the materials. Preserve resource names or update their loads. Check daytime, night and storms before committing new source textures and baked resources.

## Character pipeline

1. Author a human-scale rig as glTF 2.0 GLB, feet at origin, +Y up, facing local −Z after import. Keep the source and import settings under version control. Put imports in a new `pc/assets/characters/` directory.
2. Keep `jimmy.tscn` and `resident.tscn` as gameplay bodies. Instance the imported model under `figure.tscn`. Replace the generated Skeleton3D, mesh binding and pose code in `figure.gd`. Preserve the shirt, flesh and hat inputs, `play(clip, seconds)`, `animate(dt, speed, air, duck, holding)` and the knockdown signal.
3. Use an AnimationTree locomotion blend for idle, walk, jog and sprint. Layer crouch, airborne and carry poses. Add one-shots for pickup, throw, punch, kick, hit, stretch and fall with recovery. Keep translation on the gameplay body. Match strike contact to the windup in Jimmy’s script. Attach a hand socket to drive the carried body's target.
4. For physical knockdowns, connect `knocked_down` to a Skeleton3D physical bone simulation. Implement capsule handoff, safe standing placement and get-up blending before enabling it. The current local ragdoll in tumble.gd maps 16 simulated points to the 11 joints. Update the point indices and constraints if changing rigs.
5. Verify the 1.8 m standing capsule, crouched head clearance, orbit camera, hand alignment, doors, truck transitions and the mission throw.

## World pipeline

The park is assembled in `park.gd`. Replace one lot or prop at a time with PackedScene instances. Preserve pivots and register collision footprints with the navigation grid. Separate decorative meshes from collision proxies. Keep the pickup origin near ground level and preserve its four wheel pivots. Props need centred origins and plausible dimensions and mass. Replace box proxies with convex hulls where rolling or stacking matters.

Supply base colour, normal and packed occlusion/roughness/metallic maps. Prefer instancing repeated foliage, mesh LODs and visibility ranges. The prototype shares meshes and rough materials, culls small details at 32 m and limits sunlight shadows to 62 m. Profile a full street before raising these budgets.

## Rights register

| Content | Origin and status |
|---|---|
| Environment geometry, synthesized sound, procedural noise setup, menu illustration, poses and article copy | Created for this project in GDScript. No extracted commercial assets or third-party packs. |
| Character mesh and skin weights | CC0 MakeHuman assets by Data Collection AB, Joel Palmius and Jonas Hauquier (2020–2021), adapted as described below. |
| Fonts | System font lookup with Godot fallback. No system font files redistributed. |
| Runtime | Godot 4.3 stable, MIT, with bundled third-party components. Distribute the engine [license](https://github.com/godotengine/godot/blob/4.3-stable/LICENSE.txt) and [third-party notices](https://github.com/godotengine/godot/blob/4.3-stable/COPYRIGHT.txt) with builds. |

Before integrating external work, record the author, source URL, license version, commercial and redistribution rights, modifications, required attribution and proof of purchase or permission. No rights to future art are assumed.

## Rebuilding the figure

The game ships with a ready-to-load `pc/resident_mesh.res`. No Python runtime or downloads are needed for play. The optional offline conversion uses three CC0 files from [MakeHuman data](https://github.com/makehumancommunity/makehuman/tree/master/makehuman/data). Check these SHA-256 hashes before regenerating.

| Asset | SHA-256 |
|---|---|
| 3dobjs/base.obj | 8e761e6624b8f54536409135d1636da63b32486a90d4897f84e121d144f6fb4c |
| rigs/default.mhskel | 99f179bce0aa850b45d4191a1d0d234c5851f881c057439470ded3bddf729a24 |
| rigs/default_weights.mhw | 0f3641d651ae3d00ad6b4ccee43142edb109d3bd909d27d9e4139ef1beed8625 |

Put the three files together in a directory outside the project. With Python 3, NumPy and Godot 4.3, run these commands from `pc`.

```sh
python3 ../tools/rig.py /path/to/inputs
godot --headless --script "$PWD/../tools/bake.gd"
```

Move the generated intermediate `rig.json` out of the project before export. The scripts isolate the body, triangulate, straighten the limbs, reshape clothing, remap weights to eleven joints and store rest coordinates for the wardrobe shader. The model is shared by Jimmy and the residents. See the [CC0 dedication](https://creativecommons.org/publicdomain/zero/1.0/).

## Swamp assignment

The wildlife, pier, reeds and ripples in `pc/wildlife.gd` are original procedural placeholders. The album screenshot in `docs/swamp.jpg` comes from the rendered gameplay test. No third-party wildlife assets are required. Replace the visual children under each animal with a licensed model, keeping its root at the focus point, its species key and its scale in metres. Adjust the framing sizes in `press_camera.gd` if dimensions change.

## Free roam

The mower and spots in `truck.gd`, dress and fire particles in `crazy.gd`, and fishing overlay in `fishing.gd` are original procedural placeholders. Replace the mower visuals in `build_mower` while keeping hood and wheel references. Replace the dress with a skinned garment attached to Jimmy. The headline image is an in-engine screenshot. No external headline generator or new third-party assets are used.
