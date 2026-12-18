# Florida Man · PC Edition

BreakGod Studios | Phase 2 gameplay prototype | Godot 4.3 stable, standard GDScript build

Jimmy wakes up to the news that Burt won Florida Man of the Month. Take a pink flamingo across the lane and make tomorrow’s front page. Seven local stories are collectible. The annual competition is a future milestone.

All PC sources live under [pc](pc/). The project is self-contained and uses the Compatibility renderer. No browser code, online services, plugins or asset downloads are required.

## Play

Import `pc/project.godot` in Godot 4.3 and press F5. From a shell with that binary on PATH, run `godot --path pc` from the repository root. Choose New Game. Continue reads the single local save. Confirming a new game replaces it.

| Action | Keyboard and mouse | Xbox-style pad |
|---|---|---|
| Move and look | WASD and mouse | Left and right sticks |
| Walk slowly / sprint | Hold Alt / Shift | Hold right / left stick click |
| Jump / crouch | Space / hold Ctrl | A / hold B |
| Talk, pick up, drop, enter or exit | E | Y |
| Throw | Q or left click | RB or X |
| Punch / kick / dodge | Left click / F / C | X / D-pad up / LB |
| Drive / steer / reverse | W / A or D / S | Left stick |
| Brake | Space | A |
| Scrapbook / pause | Tab / Esc | Back / Start |

Change sound level, sensitivity, fullscreen, window size, shadows, antialiasing and bindings in Settings. Click an action then press a new key or button. Stick axes and pause are fixed. Avoid assigning duplicate bindings. Prompts show keyboard controls. Remove `user://controls.cfg` with the game closed to reset preferences.

### Another Day in Paradise

Walk straight out, pass the flamingo and talk to Burt. Turn around, approach the bird near Jimmy’s door and pick it up. Turn back to Burt and throw toward his awning from near the middle of the dirt lane. A miss resets the bird after three seconds. Keep the clipping and open the scrapbook. Try throwing a tyre or trolley, hitting a resident with another prop, crashing the pickup or getting arrested for the other stories.

The pickup is parked on the same lane. Slow to a stop before exiting. The paved road east of the park leads to Gator Gas, Creek Mart, the Sinkhole and the sheriff’s office. Look south for the abandoned pool and marsh and northwest for the scrap yard.

### The Gator Creek Open

After the flamingo article, follow the gold bearing around Burt's trailer to the old pool. If you already finished the introduction in Phase 1, choose Continue. Pick up the marked cone with E, line up between the yellow marks and point the dotted guide through the ring. Throw with Q. A miss sends the cone back to the rack. The guide estimates the path of the object's centre. Spin, prop size and moving obstacles can change the result. The arrow points directly to the target, so walk around intervening buildings.

The Phase 2 build includes an 11-joint skinned cast, blended movement and landing poses, synthesized effects, a shoulder view for carrying, rippling water and an updated streetscape. This remains a playable art prototype.

### Persistence

Pause and use Save game or Save & quit. Progress also saves on story unlocks and every 25 simulation seconds. Godot stores `gator.cfg` under its application user data directory for **Florida Man PC**. Continue restores position, facing, health, pickup transform and damage, completed clippings and the current mission checkpoint. Carrying restarts at pickup. Saving while driving returns Jimmy home on foot. Loose props, residents, police activity, stamina and time reset. There is no cloud sync or save migration.

## Development

- [Testing and desktop exports](TESTING.md)
- [Asset replacement and licensing](ASSETS.md)
- [Known issues and roadmap](ROADMAP.md)

The entry scene is `game.tscn`. Its script coordinates the mission, save data, sheriff visibility and article events. Each actor, the park, pickup, physics prop, player, figure and interface has its own scene. The Art and Controls autoloads own shared procedural resources and input preferences. Change motion and pursuit tuning in `balance.gd`, mass and dimensions in `prop.gd`, the cast in `game.gd` and fixed article copy in `paper.gd`.

Collision layers use bit values 1 for scenery, 2 for actors, 4 for loose objects and 8 for the pickup. The spring arm tests scenery. The AStarGrid2D uses 1 m cells with building footprints and a temporary truck footprint during routing. Coordinates are in metres with +Y up and local −Z forward.
