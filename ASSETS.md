# Asset replacement and licensing

## Phase 13 locomotion

Jimmy keeps his supplied 57-bone model, run and idle clips. No new external
assets were added. The player's gait profile is isolated from the resident
profile in `gait.gd`. `jimmy_visual.gd` maps the four measured run contact
fractions onto two procedural strides; `jimmy_feet.gd` corrects the pose of the
existing thigh, shin and foot bones using the toe as a clearance reference.
When replacing the model, verify these bone names, bone lengths, neutral base
height, foot clearance and contact phases. The solver is visual-only; never
move the CharacterBody3D to satisfy a foot target.

## Phase 12 garage and costumes

The two rides, turntable, accessories, effects and scoring text are original procedural work. They reuse the existing surface library, audio cues and Jimmy rig. No additional art downloads or paid plugins are needed. The rights checks for Jimmy and existing media below still apply. `docs/garage.webp` is a capture from `art_source/garage.gd`.

- `pc/odd_rides.gd` builds the rocket trolley and porcelain throne for `truck.tscn`. Keep +Y up and −Z forward. The collision box is 1.34 × 1.13 × 2.01 m. Keep the four rolling wheel pivots, steering column, nozzle emitters and flush lever separate. The non-rolling visuals move with the chassis. Check the seat at local Z +0.46 m and the two front grips against Jimmy.
- `pc/costumes.gd` fits accessories to Jimmy’s Mixamo head, upper spine and feet with bone attachments. Map the sockets again when changing rigs. Fit the cape and wings in standing, jumping and seated poses, then verify both preview modes in `pc/garage.gd`. The showroom uses a separate 3D world and the same ride and character builders.
- Preserve the saved ride and outfit keys in `game.gd` and the seven `RIDE_STORIES` keys in `editions.gd`. Edit the rates in `crazy.gd` and `costumes.gd` together with the menu hints, documentation and score tests. Check all three start positions after changing vehicle dimensions.

## Phase 11 swap meet

The market uses new procedural geometry, an original spark shader, synthesized audio and the existing material library, flamingo and tyre. There are no new external assets or plugins. `docs/market.webp` is a capture of the game using `art_source/market.gd`. Existing asset permissions still apply.

- `pc/market.gd` sets locations, pressure radii, fuse delays and restocking. The first child of each stand is a box collider. The second is its visual pivot. Keep the local front at +Z and the prototype footprint at 1.58 × 0.99 m or revise collision, clearance and aiming tests together.
- Replace `market_art.gd` meshes under the pivot. Keep projectile visuals attached to the fruit body and treat loose boards as debris. The scene batching pass groups repeated meshes under the same parent. Use the existing Art mesh dimensions when batching, or exclude bespoke geometry with a material override.
- `flare.gdshader` draws velocity-aligned sparks. `sound.gd` produces the splat, fizz and firework cues. These effects do not determine what gets hit.
- Add special edition recipes to `CHAIN_STORIES` in `editions.gd` and keep the save keys stable. The chain page has room for eight entries. Run the full smoke scene after moving stalls, altering impulse strengths or changing the archive.

## Phase 10 wedding strip and special editions

The arch, aisle, ramp, cake, signs, hinged papers, parking bay and confetti are original procedural scenery made with Godot meshes, existing project materials and CPU particles. The strip reuses the park flamingo, fire effect, audio and vehicles. Headlines and witness quotes are written locally. No new external assets, services or plugins are needed.

- Replace the scenery in `pc/chapel.gd` under `build_chapel`, `build_jump` and `build_court`. Keep the route along +X at the lane centre `START.z`. Preserve the cake visibility root, gate pivots at the outer posts, particle nodes and trigger constants, or update the crossing widths and heights to match. Update the Chapel waypoint in `season.gd` if moving the strip.
- Keep `editions.gd` IDs stable across saves. Each entry lists required tags, display name, clue, headline and quote. The first match leads the newspaper. All matches can set records. The two-column stunt page holds ten cards.
- `docs/wedding.webp` uses gameplay frames from `art_source/wedding.gd`. The existing asset licensing notes, including those for Jimmy, still apply.

## Phase 9 animation

All new motion curves, joint controls, wind shaders and prop attachments were authored in code for this project. The preview uses game assets and scripted cameras. The resident mesh was rebuilt from the same three CC0 MakeHuman files listed below. Jimmy’s supplied scene and audio are unchanged.

- `figure.gd` and `gait.gd` drive the eleven shared joints plus ankles 11–12. The leg solver uses separate segment lengths for Jimmy and the residents. The original eleven indices stay fixed for `tumble.gd`.
- `resident_motion.gd` adds wrists 13–14, eyelids 15–16, jaw 17, toes 18–19 and the thirty finger segments 20–49. Match the channel order in `tools/rig.py` when adding joints. Hand targets are in the upright figure’s coordinate system, relative to its chest motion. Phone, watch and radio use bone attachments.
- `jimmy_visual.gd` maps ankles to the supplied feet, samples run contacts and closes curl joints around props. Recalibrate contact phases and the bottle socket if the animation or skeleton changes.
- `suspension.gd` expects a separate visual chassis, front wheels at negative Z and local X axles. Leave collision shapes on the body. Preserve the mower’s steering column pivot. The lid and flamingo neck in `prop.gd` use decorative hinges.
- `breeze.gdshaderinc` reads simulation time and storm wetness from `weather.gd` through `plants.gd`. Palm UV.x runs from stem to tip. The flag’s pole is at UV.x zero.

## Phase 8 player

The project owner supplied `Jimmy.glb` and `Jimmy_Fart.wav` in `Jimmy_Animation_Pack.zip`. The SHA-256 of the original GLB is `acdda2f052093af72f55b0ef5f088e50a360441b0c83d065711f938658ae420b`. The original file stays outside the repository. The game scene contains a derivative mesh, texture, skeleton and adjusted animation. The upload contained no separate license or attribution statement. The Mixamo-style joint names do not establish licensing. Confirm model, texture, audio and animation redistribution and commercial rights with their creators before commercial release.

The Blender 4.3 pass reduces 100,000 to 37,999 triangles and limits skinning to four influences. The Godot 4.3 pass stores the 57 bones including 24 finger joints, a 1536-square texture with mipmaps and the looping run and three one-shot gestures in `pc/jimmy_model.scn`. Forward displacement is removed from the hip keys. `jimmy_visual.gd` blends the clip with the shared procedural motion and converts the T-pose rest axes for the upper arms and elbows.

To regenerate the player from the same source, run from `pc/` on a system with Blender 4.3, Godot 4.3 and FFmpeg on PATH.

```sh
blender -b --python-exit-code 1 -P ../art_source/jimmy/reduce.py -- /path/to/Jimmy.glb /tmp/jimmy_game.glb
ffmpeg -i /path/to/Jimmy_Fart.wav -ac 1 -ar 44100 -f s16le /tmp/jimmy.pcm
godot --headless --script "$PWD/../art_source/jimmy/bake.gd" -- /tmp/jimmy_game.glb /tmp/jimmy.pcm
```

The WAV is packed in `pc/jimmy_fart.res`. The preview audio begins at frame 467 at 30 fps. The third clip starts at frame 300. Adjust the cue in `pc/jimmy_idle.gd` when replacing that clip. The neutral stance comes from the first frame of the nose pick. All clips use the same hip origin and local axes.

For different assets, verify the animation name, hierarchy, bind transforms, up and forward axes, scale and joint names before baking. Residents still use the reduced MakeHuman mesh and procedural accessories.

## Phase 6 environment resources

The four original PNG atlases in `art_source/` were created for this project with OpenAI image generation. They are synthetic, including the window reflections. No imagery or meshes from commercial games are included. No third-party sky or texture downloads are used. The code and the generated artwork have separate provenance from the MakeHuman base mesh below.

Run this from `pc/` with standard Godot 4.3 to rebuild `media/*.res` after replacing the sources.

```sh
godot --headless --script "$PWD/../art_source/bake.gd"
```

The baker cuts atlas regions, blends opposing tile edges, derives normal maps from brightness and generates mipmaps. Adjust the pixel regions for new atlas sizes. The ground and housing inputs are 1254 × 1254. The foliage crops have individual bounds. The sky covers the upper hemisphere with horizontal repetition.

- `plants.gd` builds a shared arched palm crown, crossed grass cards and a distant tree border.
- `scenery.gd` groups static decorations into MultiMeshes by cell and material. Grass tufts share one wind shader. Keep interactive and individually hidden objects outside these groups.
- `park.gd`, `art.gd` and `weather.gd` bind the materials. Preserve resource names or update their loads. Check daytime, night and storms before committing new source textures and baked resources.

## Future resident pipeline

1. Author a human-scale rig as glTF 2.0 GLB, feet at origin, +Y up, facing local −Z after import. Keep the source and import settings under version control. Put imports in a new `pc/assets/characters/` directory.
2. Keep `jimmy.tscn` and `resident.tscn` as gameplay bodies. Instance the imported model under `figure.tscn`. Replace the generated Skeleton3D, mesh binding and pose code in `figure.gd`. Preserve the shirt, flesh and hat inputs, `play(clip, seconds)`, `animate(dt, speed, air, duck, holding)` and the knockdown signal.
3. Use an AnimationTree locomotion blend for idle, walk, jog and sprint. Layer crouch, airborne and carry poses. Add one-shots for pickup, throw, punch, kick, hit, stretch and fall with recovery. Keep translation on the gameplay body. Match strike contact to the windup in Jimmy’s script. Attach a hand socket to drive the carried body's target.
4. For physical knockdowns, connect `knocked_down` to a Skeleton3D physical bone simulation. Implement capsule handoff, safe standing placement and get-up blending before enabling it. The current local ragdoll in tumble.gd maps 16 simulated points to the 11 joints. Update the point indices and constraints if changing rigs.
5. Verify the 1.8 m standing capsule, crouched head clearance, orbit camera, hand alignment, doors, truck transitions and prop throwing.

## World pipeline

The park is assembled in `park.gd`. Replace one lot or prop at a time with PackedScene instances. Preserve pivots and register collision footprints with the navigation grid. Separate decorative meshes from collision proxies. Keep the pickup origin near ground level and preserve its four wheel pivots. Props need centred origins and plausible dimensions and mass. Replace box proxies with convex hulls where rolling or stacking matters.

Supply base colour, normal and packed occlusion/roughness/metallic maps. Prefer instancing repeated foliage, mesh LODs and visibility ranges. The prototype shares meshes and rough materials, culls small details at 32 m and limits sunlight shadows to 62 m. Profile a full street before raising these budgets.

## Rights register

| Content | Origin and status |
|---|---|
| Environment geometry, synthesized sound, procedural noise setup, menu illustration, poses and article copy | Created for this project in GDScript. No extracted commercial assets or third-party packs. |
| Player mesh, texture, clips and fart audio | Owner-supplied source, see Phase 8 provenance above. |
| Resident mesh and skin weights | CC0 MakeHuman assets by Data Collection AB, Joel Palmius and Jonas Hauquier (2020–2021), adapted as described below. |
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

Move the generated intermediate `rig.json` out of the project before export. The scripts isolate the body, triangulate, straighten the limbs, reshape clothing, remap weights to fifty joints and store rest coordinates for the wardrobe shader. This mesh is used by residents only. See the [CC0 dedication](https://creativecommons.org/publicdomain/zero/1.0/).

## Swamp assignment

The wildlife, pier, reeds and ripples in `pc/wildlife.gd` are original procedural placeholders. The album screenshot in `docs/swamp.jpg` comes from the rendered gameplay test. No third-party wildlife assets are required. Replace the visual children under each animal with a licensed model, keeping its root at the focus point, its species key and its scale in metres. Adjust the framing sizes in `press_camera.gd` if dimensions change.

## Free roam

The mower and spots in `truck.gd`, dress in `costumes.gd`, fire particles in `crazy.gd`, and fishing overlay in `fishing.gd` are original procedural placeholders. Replace the mower visuals in `build_mower` while keeping hood and wheel references. Replace the dress with a skinned garment attached to Jimmy. The headline image is an in-engine screenshot. No external headline generator or new third-party assets are used.
