# Verification and desktop builds

Use the standard Godot **4.3 stable** executable. Replace `godot` below with its location if necessary. Run commands from the repository root. On macOS use the executable inside the application bundle. No addon installation or import of external art is needed.

## Repeatable gameplay test

```sh
cd pc
godot --headless --fixed-fps 60 smoke.tscn -- --park-test
godot --fixed-fps 60 smoke.tscn -- --park-test
```

Use the second command with a display. Leave the window focused and do not provide input. The test uses a fixed random seed, writes `user://test-headless.cfg` or `user://test.cfg` (rendered) separately from player progress and returns a nonzero status for failed checks. The rendered run captures menu, home, street, pool, night, standings and article PNGs under `user://`. It turns off drawing between captures to reduce test time. The headless run substitutes plain nodes for 3D text to avoid a Godot 4.3 dummy renderer teardown error. Use default preferences when reproducing the test.

Expect **212 PASS lines headless or 219 with a display**, **0 failed**, no script errors and exit status 0. These are assertions in one integrated scenario. It opens settings, starts gameplay through the game API, uses action inputs to leave the trailer, jump, crouch, approach Burt, turn back for the bird and throw it. It checks article layout, the scrapbook, melee, pursuit, arrest, vehicle control, a fresh-scene reload, pause, carrying, dropping, throwing, an impact and the six original stories, the new cone challenge, guide visibility, skeleton bindings, synthesized sample generation and the seventh story across another reload. Phase 3 exercises synthetic key events for all four arrows, destination selection, deliveries, driving through all gates, storm and night stories, fence damage, ragdoll fall and recovery, backup, all 22 articles and reloading the county title. Later checks reposition actors and the truck to isolate encounters. This does not test native input devices, manual menu clicks or every route.

The fishing checks exercise early strikes, expired bites, slack and snap failures, all three catches, record replacement and reload. The free-roam test starts fresh, aligns the moving gator phase, drives with the forward action and checks score composition, duplicates, filing, layout, reload, sedan scoring and a simulated crowd. It fixes Burt’s initial idle timer for the conversation fixture.

## Manual acceptance pass

1. Test each arrow and diagonal movement on a physical keyboard, then sprint with Shift. Use a fresh OS profile or back up the existing save. Verify Continue is disabled without a save. Select New Game, turn the camera next to walls, exit the trailer, sprint to exhaustion, jump, crouch under cover and dodge.
2. Follow the README mower example and check the 76,800-point breakdown. Miss intentionally, retry and read the paper. Check the animation, type, pause state and duplicate prevention. Visit each landmark and walk the park boundary.
3. Compare carrying a bottle, chair, bin, cone, box, tyre, flamingo and trolley. Test drops against fences and throws at scenery and residents. Observe reports, fleeing and retaliation. Check punch timing, kicks, low-health knockdown, recovery, sheriff line of sight, escape and arrest.
4. Enter the pickup, accelerate, steer, reverse, brake, crash and exit on both sides. Check that exit is prevented at speed. Save on foot, close the executable, relaunch and Continue. Compare the checkpoint and scrapbook with the documented persistence rules.
5. Test rebinding, controller navigation, low and high graphics, all three resolutions and fullscreen across restarts. Verify text and frame times on actual Windows hardware. Repeat a development run on macOS before claiming support.

## Export Windows x86-64

1. Install matching **4.3 stable** official export templates via Editor → Manage Export Templates. For a manual install verify the downloaded archive against the release SHA512-SUMS file. The release template is `windows_release_x86_64.exe` in Godot’s `export_templates/4.3.stable` directory.
2. Open Project → Export and select the checked-in **Windows Desktop** preset. Export a release build to `pc/build/FloridaMan.exe`, or run the following inside `pc`.

```sh
mkdir -p build
godot --headless --export-release "Windows Desktop" build/FloridaMan.exe
godot --headless --main-pack build/FloridaMan.pck --quit-after 5
```

3. Keep the EXE and PCK side by side. Include both notices linked in [ASSETS.md](ASSETS.md). Zip the files together, extract them on Windows and launch the EXE. This preset is unsigned and excludes the smoke scene. Do not commit generated builds.

## Export universal macOS

Install the official 4.3 stable macOS template. From `pc`, run `godot --headless --export-release macOS build/FloridaMan-Phase13-Mac.zip` after creating the build directory. Include the engine notices alongside the app. The preset enables ETC2/ASTC imports and uses ad hoc signing without Apple notarization. Extract on a Mac, open the .app and test Continue with a backed-up Phase 1 save. Test both CPU architectures and Mac keyboard, mouse, sound, camera capture and fullscreen before release.

## Phase 4 photo verification

Both runs check pier access, camera control, zoom, empty sky rejection, leaving the camera and targeting each animal. The display run also takes three photographs, loads the 25-story save and decodes all three pictures. Inspect the viewfinder, news and album PNGs for framing and HUD leakage.

Manually try an older save, change the camera key, then take a better and worse shot of the same animal. Check that only the best score survives Continue and fame increases just once. Check the blocked travel message during pursuit.

## Phase 6 graphics

The smoke suite checks F2 visibility, restoration of 3D labels and both graphics presets. To reproduce the comparison shots from `pc/`, use a graphical display and run `godot --fixed-fps 60 --script "$PWD/../art_source/captures.gd" -- after` on Linux or macOS. The script sets the time and pose and writes PNGs to /tmp. It uses a separate capture save. For manual QA, orbit around windows, foliage and moving cars and compare rain, dusk, night and noon. Check for shader errors and missing textures with a clean checkout and exported packs. Measure native frame times on each target computer.

## Player checks

Check for 57 bound player bones, fewer than 40,000 triangles, the unchanged resident rig, in-place hip loop, jogging blend, crouch transition and mower seat state. Manually check feet and hands during walking, crouching, carrying, melee and knockdown. Rotate the camera around the stationary mower, then exit, change outfit, save and reload. Inspect skinning and frame pacing on physical hardware.

## Phase 7 evidence

Godot 4.3 stable on Linux passed 114 checks headlessly and 121 with OpenGL Compatibility on Mesa software rendering using a virtual display. V-sync was unavailable there. Windows x86-64 and universal Mac release exports succeeded. Both PCKs loaded headlessly in Linux Godot. Sound output used a dummy device. Audible quality remains unverified. Native Windows execution, physical gamepad use, the full manual checklist and macOS development remain unverified.


## Phase 8 gestures

Stand near a resident on level ground with empty hands. Allow about 50 seconds for the three clips. Orbit to check fingers, planted boots and hand contact. During the third clip listen for the sound at 5.57 seconds. Move before that point on the next cycle and check for a smooth return to walking without the cue. Try crouch, jump, attack, pickup, photo mode and vehicle entry. Check mute, then watch residents during pursuit.

The automated scenario checks idle entry and movement cancellation through the controller. It also advances the clip clock directly to check the shuffle, hand height, sound channel timing, witness range, combat priority and return to rest.

Godot 4.3 stable on Linux passed all 123 headless and 130 rendered checks using Mesa software rendering. Both release archives passed ZIP integrity checks and their game packs loaded headlessly in Linux Godot. Native macOS and Windows playback and audible output remain unverified.


## Phase 9 motion

The integrated test checks the resident skin, phone, finger and jaw poses, walking contacts, airborne silence, bottle socket, prop flex, heron strike and recovery, turtle withdrawal, rod loading, storm uniforms, front axle steering and suspension response. Pose assertions include direct clock advances. They cannot establish visual quality, frame pacing or precise contact on uneven surfaces.

Manually walk and turn at low speed, jump, crouch, pick up different loads and interrupt each gesture. Observe every resident from both sides, talk, witness a report, dodge the first punch and test recovery. Drive and brake all six vehicles, turn in reverse and land at the pier. Check that front wheels steer and the body settles at rest. Try a light and heavy catch. Check that nearby flags stay attached to the pole in both weather states and pause with the park.

To regenerate the staged preview on a Linux or Mac display from `pc/`, run the following with Godot 4.3 and FFmpeg. The script uses a separate capture save and writes 120 frames at 640 × 360. It fixes the actor positions, camera, action clocks and mower path.

```sh
godot --audio-driver Dummy --fixed-fps 60 --script "$PWD/../art_source/motion.gd"
ffmpeg -framerate 15 -i /tmp/gator-motion/%03d.png -frames:v 120 -c:v libwebp_anim -quality 75 -loop 0 ../docs/gator-motion.webp
```

Godot 4.3 stable on Linux passed 139 headless and 146 OpenGL Compatibility checks from a clean staging directory. The virtual display used Mesa software rendering without V-sync. An initial shutdown warning traced to WAV playback in the test. The final verbose runs completed without leaked resources after the fixture stopped and released streams before teardown. Sound used a dummy device. The universal macOS and x86-64 Windows archives passed ZIP validation. Both exported game packs loaded the park for 80 physics frames in Linux Godot. Native execution, audible timing and laptop frame rates remain unverified.

## Phase 10 free-roam stunts

The integrated test drives the mower from the Wedding run shortcut and brakes after the gates. It checks all eight multipliers, three simultaneous headlines, the newspaper, return navigation, a lower-scoring replay and a fresh-scene reload. It separately tests a reverse wedding, a slow cake smash, an arch miss, the flamingo bouquet, a parked pickup hit, Burt’s yard, the pool ring and the earlier pier stunt. The test sets initial positions and aims for individual trick shots. It checks nine saved editions outside a five-entry leaderboard, the six-action cap and the tenth edition in the separate pier fixture.

For an end-to-end check, follow the [wedding route](README.md) with a physical keyboard. Try a late stop, then reverse into the bay before time runs out. Let the combo expire on its own, check **Tab → Special editions** and compare the reloaded record. Test an older save with no editions key, both keyboard and pad focus, and storm braking. Check the interface at each resolution. Quit directly from the menu as well as after a run.

To regenerate the gameplay preview with a display and FFmpeg, run from `pc` with default preferences. The script stages the outfit, shortcut, acceleration, brake and newspaper through game functions and action inputs. It uses `user://wedding_preview.cfg` and writes 132 frames in a temporary directory.

```sh
godot --audio-driver Dummy --fixed-fps 15 --script "$PWD/../art_source/wedding.gd"
ffmpeg -framerate 15 -i /tmp/gator-wedding/%03d.png -frames:v 132 -c:v libwebp_anim -quality 76 -loop 0 ../docs/wedding.webp
```

Godot 4.3 on Linux passed 161 headless checks and 168 with OpenGL Compatibility on Mesa. Audio used the dummy driver. The virtual display lacked V-sync. An initial main-menu shutdown check exposed an unparented chapel node, now created only when entering the park. The repeated menu and gameplay runs exited cleanly. Both desktop ZIPs passed integrity checks. Running each exported pack in Linux Godot with scripted inputs produced 24,192,000 points and three editions. Neither native executable has been tested on its target OS.

## Phase 11 chain reactions

From a fresh game, follow the two [swap meet examples](README.md). Look for the live path, the chain multiplier, the gold radar dots disappearing and the new edition names. Walk up to a stall before it restocks and verify it waits for clearance. Try dropping a prop, changing the angle of a melon shot and printing with a fuse still lit. The old reaction may finish physically but must not start a second scoring run. Check archive navigation, clipping at different resolutions and performance during two overlapping bursts. On a Mac, back up the application save and select Continue when testing an earlier build’s progress.

The integrated scenario covers the held flamingo, a physical melon bank shot, five linked stalls, a kick, flying mail, close fireworks, a pickup hitting a cooler, a missed bank shot, blocked restock and early filing. It reloads the archive, picks up a tyre, walks it to the marked gap, drops it and repeats the flamingo throw. It checks the 483,840 and 967,680 scores and all eight new stories. Individual tests stage starting positions, camera angles and the restock countdown. The outfit, travel and newspaper menus are invoked via their callbacks.

To reproduce the 8.8-second preview from `pc`, use a graphical display and default preferences. This writes the temporary frame sequence and a separate `user://market_preview.cfg`. The capture uses scripted actions at sunset and a camera pan.

```sh
godot --audio-driver Dummy --fixed-fps 15 --script "$PWD/../art_source/market.gd"
ffmpeg -framerate 15 -i /tmp/gator-market/%03d.png -frames:v 132 -c:v libwebp_anim -quality 76 -loop 0 ../docs/market.webp
```

Godot 4.3 on Linux passed 185 headless checks and 192 rendered checks with Mesa OpenGL Compatibility and dummy audio. V-sync was unavailable on the virtual display. Both desktop archives passed ZIP validation and each exported pack reproduced the 483,840-point throw in Linux Godot. A Phase 10 save made with the wedding run kept its three editions, dress and 24,192,000-point record when Phase 11 added the three swap meet editions. Native macOS, Windows, physical controls, audible timing and laptop performance still need verification.

## Phase 12 garage

Follow the two [garage examples](README.md) on separate fresh starts, then do the chapel run and immediately switch to the king and throne. The parked chicken finish should pay 1,666,980,000. The poolside chain should pay 5,184,000 from a clean start and 25,920,000 with the chapel fire still active. The timer pauses in the garage. Check the wording of the lead story in each case.

The integrated checks use garage callbacks, action inputs and staged positions. They cover all three starts, all seven stories, the showroom, cancellation, occupied starts, parking clearance, missed shots, braking, cooldown, the airborne throw and two reloads. Also test turning the preview with the mouse, switching between the two views, selecting all three rides with each outfit, walking to each parked vehicle, entering and exiting, and rebinding Throw. Verify Q or RB only activates a power in a supported vehicle. Try entering the garage during pursuit and compare the displayed hints with the actions allowed.

To reproduce the 12.2-second preview, run these commands from `pc` on a graphical display with default preferences. This uses a separate `user://garage_preview.cfg` and writes PNGs under `/tmp/gator-garage`.

```sh
godot --audio-driver Dummy --fixed-fps 15 --script "$PWD/../art_source/garage.gd"
ffmpeg -framerate 15 -i /tmp/gator-garage/%03d.png -frames:v 183 -c:v libwebp_anim -quality 76 -loop 0 ../docs/garage.webp
```

Godot 4.3 on Linux passed 212 headless and 219 rendered checks with Mesa software rendering and dummy audio. V-sync was unavailable. A separate check used synthetic mouse clicks and Escape, Q and Tab key events from New Game through printing Royal Flush. The Phase 11 checkpoint retained the dress, 483,840-point best and three market editions before adding four more at the pool. The universal Mac and Windows x86-64 archives passed integrity checks. Each exported game pack reproduced Royal Flush in Linux Godot. Native executables, physical controls, audio quality and laptop performance remain unverified.


## Phase 13 locomotion

Run from the repository root with Godot 4.3 stable:

```sh
godot --headless --path pc --fixed-fps 60 --script res://locomotion_test.gd
```

The independent fixture uses a separate test save and real movement inputs on
a straight road. Expect 16 passes and zero failures. It measures planting
activity and bounded horizontal ankle error before/after correction; checks
walk, jog, sprint, idle, crouch, jump, sharp reversal, and stamina; and verifies
that the imported clip does not advance while standing. The numerical check
does not establish visual quality on all terrain.

Repeat the route in the graphical game using a physical keyboard or
controller. Orbit around Jimmy's boots and inspect both sides at slow walk,
during acceleration and braking, and when reversing. Try shallow steps,
uneven ground, carrying, combat, the three idle gestures and the garage
preview. The original integrated suite still expects 212 headless or 219
rendered checks. Native hardware and graphical animation quality need manual QA.

The Phase 13 fixture passed all 16 checks using Godot 4.3 stable on Linux.
Across the eligible planted-foot samples in this straight-road fixture, the
sum of horizontal ankle-to-anchor errors decreased from 14.40 to 3.90
metres (about 73%); these are sums across frames, not a single stride's
distance. The largest sampled correction was 0.160 m. A graphical test
display was unavailable, so the result is limited to the numerical fixture
and headless regression checks, not a native Windows/macOS visual review.
