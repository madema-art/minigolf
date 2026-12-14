# Engineering guide

Godot 4.7.2 Standard supplies native desktop exports, controller input, procedural mesh APIs, positional transforms and headless tests. The Compatibility renderer uses desktop OpenGL. Canvas items scale from 1280 × 720 design coordinates while the 3D view uses the actual display pixels. GDScript allowed a small build pipeline and quick iteration on Linux with Windows cross-export. The independent shot solver is a candidate for C++ via GDExtension if profile data justifies the added toolchain.

## Flow

- club.tscn starts club.gd. It routes input between panel.gd and the aim, power, swing, roll, cup and replay states. It owns the camera, turn order and score presentation. A round keeps a roster and one list of completed stroke counts per golfer.
- profile.gd loads a ConfigFile, falls back to the backup on parse failure and writes a temporary file before rotating the previous save. Tests use separate filenames.
- roll.gd integrates every 1/120 second. Power p is a 0–1 triangle wave. Initial speed is 10.5p² + 0.18p metres per second. The small derivative near zero permits fine taps. The hit occurs 0.36 seconds into the swing. The cup tests speed and offset inside a 0.194 m radius. Crossing too fast changes velocity at the lip. A 14-second timeout or missed ferry returns the ball to its shot origin and keeps the stroke.
- strategy.gd sweeps angular offsets and launch speeds, simulates them against the actual course clock and chooses a cup entry or the closest finish. A player-specific search width and power adjustment create two skill profiles. The search is synchronous and can cause a hitch. Replays restore the shot start and clock, then rerun the solver without submitting another score.
- studio.gd shares mesh and material resources within each builder. It generates the playable surface and rails from the same stations used by physics. lounge.gd adds venue scenery and animated props. The old hole is freed when the next one loads. Only one course section is needed at a time.
- radio.gd caches short generated waveforms and sequences four chords, bass, brushed noise and mallet tones. Its four level controls cover music, effects, voices and ambience. External Ogg Vorbis playback replaces the automatic sequencer.

## Construct a hole

The order in course.gd is the order of play. Each HOLES row contains a title, par, hex felt color, stations, props and optional fields. Stations use [forward, lateral center, half width, elevation] in metres. Increase forward distance strictly. Start behind zero, enclose the tee at (0,0), and leave the final two metres clear. The cup sits at the last station's lateral coordinate two metres before its end. The 3D mapping is (lateral, elevation, −forward). Keep slopes below the stopping threshold of 0.2 unless the shot should continue downhill.

Props start with [kind, x, forward, radius]. Use post, plant, planet or bumper for stationary collisions. Slide adds lateral amplitude and angular frequency. Gate adds phase in radians. For fields use the same four leading entries. Spin and pull take strength, wind takes two acceleration components, sand takes friction, jump takes local gravity and warp takes exit x, exit forward and rotation. Ferry uses travel amplitude and angular frequency with a 3.6 m crossing. Its art and gap are specific to the garage stations. Update both sides of the crossing together.

To introduce a new interaction, add its rule to Roll.step, a visible cue in Lounge.effects and a repeatable assertion in test.gd. Update scorecard column layout and the last-hole check before altering the hole count. The art pass still uses hole indices for several set pieces.

## Construct a golfer

Add a discrete feature to Golfer.OPTIONS and list it in CATEGORIES. Continuous values use integers 0 through 10. Initialize it in template, then consume it in build. Preserve existing numeric family and option indices for saves. Add a migration for newly required saved fields. The panel drives on-demand rebuilding, per-category randomization, history and profile storage from these dictionaries.

Each body uses local +Z toward the ball. The shoulder endpoints follow the moving torso, the two arm segments solve toward the club grip, and the putter length compensates for body height. Tentacles, hovering bases and legs attach at the lower body. Use pose for time-dependent changes and keep the impact offset fixed across rigs. Only the ball appearance and voice parameters leave the rig for gameplay. The solver receives no character stats.

## Profiling priorities

Measure CPU time during shot search and menu rebuilding separately from graphics. Capture draw calls for the booths, ring meshes and crowd before batching static elements with MultiMesh. Check the GPU cost of MSAA and transparent planetary rings at native resolution. Current culling uses Godot's frustum checks. Dedicated occlusion, crowd LOD and background simulation budgets are future work.
