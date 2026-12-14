# ELEMENTA — The Bellwake Isles

A small spirit follows a lost sky ray through five floating islands. Wake the bells with Fire, Water, Nature and Wind. Find the glass paths between the trees for three extra puzzles, or head straight for the Hollow Keeper.

![The spirit at Lantern Rise, facing the first lanterns and husks](docs/lantern-rise.jpg)

## Play on Windows

1. Close the old prototype. In GitHub Desktop select **neon-** and **main**, then **Fetch origin** and **Pull origin**. **Repository → Show in Explorer** opens the updated folder.
2. Open **Godot 4.8 Standard**. In Project Manager, open Elementa from that folder or choose **Import** and select its `project.godot`.
3. Let the import finish, then press **F5** and choose **Begin journey**. No plugins, API keys or paid assets are needed.

Hold the left mouse button to cast at nearby husks. Approach the lantern marked with a flame, then press **F**. Light both lanterns and clear the husks to open the first bridge. Crossing to the Copper Baths unlocks Water.

## Controls

| Action | Keyboard and mouse |
| --- | --- |
| Move | WASD, ZQSD on AZERTY, or arrow keys |
| Jump, double jump with Wind | Space |
| Dash | Shift |
| Cast | Hold left click or J |
| Switch elements | 1–4 on the top row, or Tab to cycle |
| Chime at a shrine or enter an observatory | F |
| Nova when the star fills | R |
| Rotate or tilt camera | Drag with the right mouse button, or turn with Q/E (A/E on AZERTY) |
| Zoom or reset the camera | Wheel or C |
| Map and fast travel | V |
| Pause and settings | Esc |
| Mute or toggle fullscreen | M or F11 |

The default **Adventure** camera sits behind the spirit. Try **Settings → Camera → Close** for a lower view. **Light** graphics turn off shadows and anti-aliasing. Open **Field notes** from the pause menu for tips on six elemental reactions.

![Windmills and floating sails at Kitewatch](docs/kitewatch.jpg)

## Exploring

- The icon near each enemy's health bar shows its weakness. Land two different elements in quick succession to trigger a reaction.
- Each island has four sunseeds. Jump for the high ones. Every fifth seed adds a heart.
- Look for blue glass paths on the three middle islands. Turn tiles to carry starlight across the observatories for lasting upgrades.
- Use the map after clearing enemies to travel to visited islands. You can keep exploring after the finale.

Progress saves automatically to `user://bellwake.cfg` at milestones. On Windows the file is normally under `%APPDATA%\Godot\app_userdata\Elementa`. **Continue** resumes at a checkpoint. Confirming **Start over** replaces your journey.

## Development

This single-player chapter uses Godot 4.8 and GDScript with the Compatibility renderer. Run these from the project directory with the 4.8 editor available as `godot`.

```sh
godot --headless --editor --import
godot --headless --script tests/run.gd
godot --headless --script tests/journey.gd
```

The first suite covers progression, combat, movement, puzzles and saves. The second drives movement and actions from the title to the ending. Both use isolated save files.

For exports, install the matching **4.8 stable export templates**. Create `build/windows`, `build/linux` and `build/web` with an empty `build/.gdignore`. Choose **Windows Desktop**, **Linux** or **Web** under **Project → Export**. Keep desktop executables with their matching `.pck`. Serve the web directory over HTTP to play in a WebGL 2 browser.

## Credits

The spirit, creatures, environments and effects are built in GDScript and shaders. The included music and sound effects can be regenerated with `tools/score.py` using NumPy, SciPy and FFmpeg. Playing the game needs none of these audio tools.

Made with [Godot Engine](https://godotengine.org/license/). [Cinzel](art/fonts/cinzel/OFL.txt) and [Nunito](art/fonts/nunito/OFL.txt) are bundled under the SIL Open Font License.
