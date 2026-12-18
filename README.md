# Florida Man · PC Edition

BreakGod Studios | Phase 4 gameplay prototype | Godot 4.3 stable, standard GDScript build

Jimmy wakes up to the news that Burt won Florida Man of the Month. Take a pink flamingo across the lane and make tomorrow’s front page. Collect 25 stories and overtake Burt in the county standings.

All PC sources live under [pc](pc/). The project is self-contained and uses the Compatibility renderer. No browser code, online services, plugins or asset downloads are required.

## Phase 4 · Swamp assignment

Choose Continue or New Game. On foot with empty hands and no pursuit, press **Esc → Swamp assignment → Go to the pier**. This moves Jimmy to the swamp immediately. Aim at the swimming alligator, the heron and the turtle on the log. Centre each animal and adjust zoom for a better score.

Your first photo of each animal earns a newspaper story. A better shot replaces the photo without awarding duplicate fame. The Gazette stores one 960 × 540 JPEG per species inside the local save. Revisit the assignment to see your album. After a story, press P to take another photo.

![Three photographs captured in Gator Creek](docs/swamp.jpg)

## Play

Import `pc/project.godot` in Godot 4.3 and press F5. From a shell with that binary on PATH, run `godot --path pc` from the repository root. Choose New Game. Continue reads the single local save. Confirming a new game replaces it.

| Action | Keyboard and mouse | Xbox-style pad |
|---|---|---|
| Walk / jog / look | ↑ ↓ ← → / WASD / mouse | Left and right sticks |
| Walk slowly / sprint | Hold Alt / Shift | Hold right / left stick click |
| Jump / crouch | Space / hold Ctrl | A / hold B |
| Talk, pick up, drop, enter or exit | E | Y |
| Throw | Q or left click | RB or X |
| Punch / kick / dodge | Left click / F / C | X / D-pad up / LB |
| Drive / steer / reverse | ↑ / ← or → / ↓ or WASD | Left stick |
| Waypoints | M | Pause → Waypoints |
| Field camera | P | D-pad down |
| Zoom / take photo | E or scroll / Space or left click | Y / A or X |
| Brake | Space | A |
| Scrapbook / pause | Tab / Esc | Back / Start |

Change sound level, sensitivity, fullscreen, window size, shadows, antialiasing and bindings in Settings. Click an action then press a new key or button. Arrow keys, M, stick axes and pause are fixed. Hold Shift with either movement set to sprint. Avoid assigning duplicate bindings. Prompts show keyboard controls. Remove `user://controls.cfg` with the game closed to reset preferences.

### Another Day in Paradise

Walk straight out, pass the flamingo and talk to Burt. Turn around, approach the bird near Jimmy’s door and pick it up. Turn back to Burt and throw toward his awning from near the middle of the dirt lane. A miss resets the bird after three seconds. Keep the clipping and open the scrapbook. Try throwing a tyre or trolley, hitting a resident with another prop, crashing the pickup or getting arrested for the other stories.

The pickup is parked on the same lane. Slow to a stop before exiting. The paved road east of the park leads to Gator Gas, Creek Mart, the Sinkhole and the sheriff’s office. Look south for the abandoned pool and marsh and northwest for the scrap yard.

### The Gator Creek Open

After the flamingo article, follow the gold bearing around Burt's trailer to the old pool. If you already finished the introduction in Phase 1, choose Continue. Pick up the marked cone with E, line up between the yellow marks and point the dotted guide through the ring. Throw with Q. A miss sends the cone back to the rack. The guide estimates the path of the object's centre. Spin, prop size and moving obstacles can change the result. The arrow points directly to the target, so walk around intervening buildings.

The game includes an 11-joint skinned cast, blended movement and landing poses, synthesized effects, a shoulder view for carrying, rippling water and an updated streetscape. This remains a playable art prototype.

### Phase 3 · The county title

Choose Continue if you have a previous save. The new missions begin after the pool story. The gold marker and distance point to the current objective. Press M to override it with a local landmark. Choose Track mission to clear that waypoint. The blue dots on the minimap are vehicles and red dots are pursuing officers.

1. **Special Delivery** — Pick up the marked cardboard box and drop it inside the circle outside Creek Mart. Give it a moment to settle.
2. **The County Express** — Enter the green van on the paved road by Gator Gas. Head south through three pairs of orange posts. You can stop and continue from a saved checkpoint.
3. **Message in a Bottle** — Fetch the marked bottle and throw it into the gold circle in the swamp. A missed throw returns the bottle to the bank.

Open Tab for the scrapbook and county standings. Each unique clipping is worth ten fame points. Collect 15 to beat Burt’s 145. Reputation is separate. Introductions and deliveries help, disturbances hurt. Try a punch followed quickly by a kick for a knockdown. A second wanted star calls Deputy Jo and a third increases pursuit speed. Hide out of sight until the search expires.

The twelve extra local stories after the pool cover meeting all five neighbours, jumping during a storm, visiting the bar at night, exploring the scrap yard, crouching deep in the marsh, reversing quickly, taking the blue sedan over 13 m/s, carrying a chair to Creek Mart, taking a bin to the sheriff, sprinting continuously for three seconds, breaking a fence and escaping pursuit. One game hour takes 24 seconds of active play. Storms roll in at 13:00 and 21:00.

### Persistence

Pause and use Save game or Save & quit. Progress also saves on story unlocks and every 25 simulation seconds. Godot stores `gator.cfg` under its application user data directory for **Florida Man PC**. Continue restores position, facing, health, all three vehicle transforms and damage, route checkpoint, introductions, local reputation, broken fences, time of day, completed clippings and the current mission checkpoint. Carrying restarts at pickup. Saving while driving returns Jimmy home on foot. Loose props, residents, police activity, mailbox damage and stamina reset. There is no cloud sync or save migration.

## Development

- [Testing and desktop exports](TESTING.md)
- [Asset replacement and licensing](ASSETS.md)
- [Known issues and roadmap](ROADMAP.md)

The entry scene is `game.tscn`. Its script coordinates the mission, save data, sheriff visibility and article events. Each actor, the park, pickup, physics prop, player, figure and interface has its own scene. The Art and Controls autoloads own shared procedural resources and input preferences. Change motion and pursuit tuning in `balance.gd`, mass and dimensions in `prop.gd`, the cast in `game.gd` and fixed article copy in `paper.gd`.

Collision layers use bit values 1 for scenery, 2 for actors, 4 for loose objects and 8 for vehicles. The spring arm tests scenery. The AStarGrid2D uses 1 m cells with building footprints and a temporary truck footprint during routing. Coordinates are in metres with +Y up and local −Z forward.
