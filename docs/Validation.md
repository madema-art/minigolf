# Orbit Club 0.1.0 validation

## Automated checks

After import, run `./verify.sh` on Linux with the Godot 4.7.2 editor on PATH. The script uses GNU timeout. On Windows run each file with the console editor, for example `godot --headless -s test.gd`. Assertions require a debug-capable editor. An assertion, script error or timeout is a failure.

| Test | Observed result |
|---|---|
| test.gd | Short tap, successful putt, fast cup crossing, teleport, upward launch, ferry drift and missed crossing recovery passed |
| workshop_test.gd | Built 18 rig configurations, posed each for three moods and verified a custom golfer save round trip |
| course_test.gd | All 648 trajectories terminated with finite coordinates. Four powers × three directions × three starting times on every hole. Planner sank all 18 in 1–3 putts each |
| integration_test.gd | Simulated Xbox events navigated the menu, changed a workshop setting, entered survey and completed a round with timed two-press shots. Every scoring replay returned to the cup state without adding a score. Also checked a four-player handoff using injected hole finishes and one tournament hole with both CPU turns simulated |

The integration driver supplies the planner's angle directly. These checks establish reachability and state transitions. They do not establish human difficulty, visual integrity of every shot or real device latency. Test profiles use separate files. A brief headless launch with active audio can report pending WAV playback instances at immediate shutdown.

## Standalone and performance

Both embedded-pack exports succeeded on Debian 13. The Linux x64 export launched and rendered the first tee. The Windows x64 executable opened the graphical lobby and exited with status 0 after 22 frames under Wine 10 with dummy audio. Wine reported Windows service and SDR white-level warnings. No native Windows PC, physical Xbox controller, speakers or hardware GPU was available for validation.

The Linux executable supports `./OrbitClub -- --benchmark`. In a Windows console try `OrbitClub.exe -- --benchmark` and check the Godot user log. This launches hole 1, discards ten intervals, measures thirty wall-clock intervals and exits. Use the desktop display resolution of interest. Output gives the actual viewport and frame-time percentiles.

| Linux release, Mesa llvmpipe CPU rasterization under Xvfb | Median | 95th percentile |
|---|---:|---:|
| 1280 × 720 | 552.0 ms | 778.5 ms |
| 3840 × 2160 | 1536.7 ms | 1717.8 ms |

The 720p run overlapped a Wine launch. The 4K run measured a stationary tee view. Both were short smoke tests on shared compute with unavailable VSync. **60 FPS at 4K remains unverified on target hardware.** The software renderer missed the 16.67 ms frame budget by a wide margin. For acceptance, profile at least five minutes each on the dance floor, aquarium and finale with the intended Windows GPU. Log CPU and GPU frame times, p95/p99, VRAM, driver and display mode. Include camera transitions and AI turns.

## Repeatable manual checks

1. On a clean Windows user account, extract the ZIP. Verify the checksum and launch without Godot installed. With only an Xbox controller, visit all modes, save and duplicate a guest, cancel deletion, switch the A/X mapping, restart and confirm persistence. Check menu focus after unplugging and reconnecting.
2. At the first tee, make a minimum tap and a 78% putt on fresh attempts. Compare the line after identical input. Try a full-power approach next to the cup and a glancing shot across the rim. Check the putter head at impact, sound, rumble and the short-putt meter.
3. In practice, survey every hole from behind each hazard. Turn through 360 degrees near walls, inspect fast shots and verify the ball remains visible. Check ferry crossings on and off the saucer, enter both wormholes, jump the moon bumper and strike a closing gate. A recovered ball should retain its stroke count.
4. Run complete solo, tournament and four-player rounds. Check player identity, total, ties, best scores, ace counter, replay skipping and CPU acceleration. Verify that quitting an unfinished round leaves previous records readable.
5. Inspect all rigs, especially maximal heads with eyewear and minimal arms. Test randomization, undo, reset and repeated editing. Listen to the four volume channels separately and test a replacement OGG track.

## Limitations and next work

- This alpha uses original procedural meshes and synthesized audio. The lounge, crowd variety, character motion, music and individual hole set pieces still need an art and sound pass. Several holes reinterpret the concepts with shared moving posts, fields and transfers. The aquarium has hoops and fish, and the cascade uses a descending zigzag.
- Physics is a planar fixed-step model with a longitudinal height profile and separate airborne motion. It lacks full 3D contact, banking and continuous collision detection. Moving hazards affect rolling balls. A resting ball can overlap a later hazard or appear unsupported if the ferry moves away. Cup response is approximate. Tune these cases before competitive play.
- The editor has preset aliases, discrete sliders, colors and feature combinations. It lacks free text names, full clothing layers and many requested facial, limb and material controls. Poses can clip at extremes. The rig tests check construction and structure only.
- Camera avoidance is approximate. Scenery can obstruct the ball. Survey and reaction framing need further review. Only scoring shots have replay. Crowd reactions and narrative events are limited.
- The only button remap is A/X. Reduced motion affects camera behavior. Dedicated flash controls, comprehensive remapping, spatial audio and mid-round saves are pending.
- AI uses a finite synchronous search and can repeat poor attempts. Tournament balance, pars, controller response and fun need human playtests. The executable is unsigned. A dedicated installer and hardware performance certification remain open.
