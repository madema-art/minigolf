# Orbit Club

Saturday night in 2265. The band is playing, the drinks are floating and the ninth green is a pinball machine.

**Playable alpha · Windows x64 and Linux x64 · one controller for 1–4 players**

[Download the alpha](https://github.com/madema-art/minigolf/releases/tag/v0.1.0) · [Engineering notes](docs/Engineering.md) · [Test results and known issues](docs/Validation.md)

![Milo addresses the first putt in a panoramic space lounge](docs/putt.jpg)

## Visit the club

1. Extract the entire Windows ZIP to a writable folder. Start **OrbitClub.exe**. The build is unsigned. No editor, account or separate runtime is required.
2. Choose **Play round**, use left or right to pick a golfer, then select **Tee off**. For a single hole, choose **Practice**.
3. Aim with the left stick. Press **A** to start the meter and press **A** again to lock in power. Your golfer swings automatically. On the first hole try the default line at about **78%**.
4. The meter estimates how far the ball rolls on flat felt. Slopes, bumpers and field effects change that distance. A hard shot can skip the cup. Tap **X** after sinking a putt to replay it.
5. Press **Menu** to pause. Choose **Leave round** to return to the lobby. Records and custom golfers save locally. Leaving discards an unfinished scorecard.

The game starts full-screen at desktop resolution. For native 4K, set the Windows display to 3840 × 2160 before launch. Use F11 to switch window mode. An OpenGL 3.3 capable graphics driver is required. For Linux, extract the Linux archive and run `./OrbitClub` from its folder.

## Controls

| Action | Xbox, default mapping | Keyboard or mouse |
|---|---|---|
| Navigate and change a value | D-pad or left stick | Arrows or click a row's left or right half |
| Select, start meter, strike, continue | A | Enter, Space or left click |
| Cancel meter or back | B | Esc or Backspace in menus |
| Aim | Left stick, small deflections for fine aim | Left and right, hold Shift for precision, or drag right mouse |
| Survey | Y, left stick to pan | Y, arrows to pan |
| Orbit and zoom | Right stick, LT and RT | A and D, W and S |
| Scorecard and pause | View and Menu | Tab and Esc |
| Replay the scoring shot | X | X |
| Accelerate current CPU turn | A | Space |
| Practice restart and next hole | LB and RB | R and N |
| Workshop category | LB and RB | Q and E |
| Shuffle one feature or everything | X or Y | X or Y |
| Reset feature or category | View | R |

In the workshop, select **Category** before resetting or shuffling a whole page. Choose **Save golfer** to create a guest from a preset or update the selected guest. Duplicate a guest before trying a variation. An alias can be picked under Kit. The templates remain available. The A/X swap setting exchanges the physical buttons everywhere. Prompts show the default layout.

![Octavia on the workshop pedestal](docs/edit.jpg)

## Ways to play

- **Play round** covers all 18 holes, par 62. The scorecard shows cumulative strokes.
- **Tournament** adds two simulated golfers. Their shots run through the same solver.
- **Local multiplayer** lets each player finish a hole before passing the controller. Select two to four players while choosing the first golfer.
- **Practice** lets you choose any tee. Human scores, including practice, contribute to hole records. Only complete rounds count toward the best total.

Windows saves live in `%APPDATA%\Godot\app_userdata\Orbit Club` and Linux saves under `~/.local/share/godot/app_userdata/Orbit Club`. Keep a copy of club.cfg and club.cfg.bak when moving computers. To change music, put a licensed Ogg Vorbis file named `lounge.ogg` beside the executable before launch.

## Build from source

Use **Godot 4.7.2 Standard** and matching export templates. Install the templates from Godot's export template manager. From the repository root, with Godot on PATH, run the following commands in a shell.

```sh
mkdir -p build
godot --headless --import
godot --headless --export-release Windows build/OrbitClub.exe
godot --headless --export-release Linux build/OrbitClub
```

The export embeds the game pack. The Windows binary may be built from Linux. In PowerShell, create the build folder with `New-Item -ItemType Directory -Force build` and use the Godot console executable for CLI output. Use `godot --path .` for a development run. See [validation](docs/Validation.md) for tests and benchmarking.

## Credits and distribution

Orbit Club's layouts, procedural characters, lounge geometry, shaders and synthesized music are original to this project. The display face is Righteous, supplied under the [SIL Open Font License](art/righteous.txt). The source also includes Quicksand under its [OFL](art/quicksand.txt). Godot is distributed under the [MIT license](docs/Godot.txt) with [third-party notices](docs/Notices.txt). Include these notices with each binary distribution. No license for the original game code and art has been selected by the owner.
