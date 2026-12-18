# Phase 2 limitations and development roadmap

## Current scope

- **World** — Compact single loaded map with twelve trailers including Jimmy’s. Only his home has an interior. Other buildings are shells. The swamp and pool are shallow visual surfaces without swimming, water physics or depth. Foliage, flags, mailboxes, rubbish, most parked vehicle details and furniture dressing may lack collision. Weathering uses procedural noise. The horizon ends at a boundary.
- **Characters** — Shared skinned figure, procedural locomotion, simplified facial features and synthesized effects. No motion capture, physical ragdoll, lip sync, voice or music. Jimmy starts upright with a wake-up caption. There is no cinematic.
- **Simulation** — Residents alternate short walks and idles with time-dependent destinations. They have short scripted exchanges, flee, retaliate or report. Navigation can stall near narrow gaps, other people and loose objects. Reports are simplified and assaults can alert the sheriff immediately. Only one active star exists. Arrest relocates Jimmy to the station. There are no jail interiors or higher-level reinforcements.
- **Handling** — One kinematic pickup with impact damage and reduced top speed. No suspension, deformable body, traffic, driving AI or entry animation. A blocked exit requires moving the truck. Melee uses timed directional checks. Carried bodies follow a velocity target and may jitter against walls. Box collisions approximate curved props. The camera may compress in tight rooms or clip dynamic objects.
- **Progression** — An introduction, a pool challenge, seven fixed articles and a single local checkpoint. No annual ranking, economy, campaign beyond the pool or endgame. The mission checks the bird entering Burt’s yard during flight. The two novelty launch stories award on release.
- **Platform** — Windows and universal macOS exports produced on Linux. Windows execution, macOS, gamepad hardware, display scaling, long sessions and performance on target GPUs still need QA. The settings menu has no duplicate-binding detection. System fonts can change line breaks.

## Next milestones

1. **Controls and readability.** Playtest with mouse and pad, benchmark frame pacing, harden save recovery and navigation around dynamic obstacles, then tune camera obstruction and carry stability.
2. **Art vertical slice.** Obtain approved Jimmy concepts and a production rig. Finish one trailer lot, a resident, foliage, the pickup and road materials to target quality. Profile draw calls, shadows and LOD transitions before extending the set.
3. **Physical comedy.** Add hit reactions with skeleton simulation and safe recovery, suspension and tyre friction, spatial audio and witness-driven dispatch. Stress-test escalation and escape before enabling stars two through five.
4. **Headline progression.** Build data-driven mission conditions and annual standings. Add article chains, resident schedules, persistent world state, save migrations and accessibility options. Expand the world after the initial loop passes usability and performance targets.
