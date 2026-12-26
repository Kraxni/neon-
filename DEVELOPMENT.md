# ELEMENTA development log

Godot 4.8 Standard • Windows first • Compatibility renderer

## Playable checkpoints

- 0.2 introduced three-cast elemental chains, perfect dodges, counters, targeting and coordinated windups. Saves still use bellwake.cfg.
- Traversal adds precision walking (Ctrl), sprinting (K or LT), variable jump height and a 145 ms landing buffer. Release the jump button early for a short hop. Wind retains its second jump. Paths have solid edges and no walk-off falls, so coyote time is unnecessary in the classic journey. Story levels have real edges and use a 115 ms coyote window.
- Camera changes lower Adventure view and retract the boom around registered obstacles. The near cutaway still handles foliage. Decorative geometry without collision proxies may still obstruct the view.

## Spirit and charged casting • 0.3-dev

Blender-generated sun ears and a pleated bell coat attach to the procedural character joints. The mesh generator is in tools/spirit_mesh.py. Animated hands, ears, face and a luminous orbit show charge progress. Hold L or D-pad up for 0.72 s and release for a 2.65× cast with a 2.4 s cooldown. Early release casts light, dodge cancels and changing elements preserves the charge.

The final verification passed 70 focused checks and 160 campaign checks. The physical-input journey reached the ending in 4,548 ticks. Godot 4.8 launched the main scene without reported errors. See [combat](combat-03.png) and [casting](spirit-03.png). Windows release templates were unavailable. No sustained frame-rate claim has been verified.

## Garden mastery • 0.4-dev

The previous three commits added target locking, strafing, interruptible husks, four animated [elemental forms](docs/forms.png), and [Pip’s garden](docs/garden.png). The first flower now unlocks return travel via the map. Each of the four songs restores a visible flower, grants a coat dye and offers two skills in [Mastery](docs/mastery.png). The game derives XP from lasting discoveries. Missing garden, branches and dye fields default to zero in older saves.

Godot 4.8 passed 105 focused checks, 160 campaign checks and a 4,548-tick input journey. The focused suite included all eight skills, dye persistence, travel, wrong notes and reward resets. The visual checks used the real renderer. The rig currently uses independent transform joints for responsive combat.

## Weighted spirit and motion

The [old head](docs/hero-before.png) and rigid coat have been replaced by an [original Blender character](docs/hero.png) with a curved ivory hood, inset face, gold piping and 22 bones. The scarf uses fourteen linked joints with smoothly varying vertex weights. Eyes, hand poses and elemental ornaments remain independent for immediate gameplay response. See the [chime pose](docs/ritual.png) and [four forms](docs/forms.png).

Source geometry and skin weights of that first version are in tools/spirit_rig.py and tools/spirit_mesh.py, kept for reference. The hero of today comes from tools/blender/heroes.py, see [Smooth shapes](#smooth-shapes). The runtime imports art/spirit.glb.

The 23-view renderer review covered the campaign, menus, jump arc, attack, transformation, defeat and recovery. All 108 focused checks, 160 campaign checks and the journey passed.

## Motion and rendering

The camera now uses obstacle height, a gradual warning band around trunks and bounded boom movement. The movement update normalizes stick input and integrates jump and dash displacement over time. The tests compare 30, 60 and 120 simulation steps per second, including buffered dodges. Godot physics interpolation is enabled, with explicit resets on travel and respawn.

The reusable spark pool replaces per-particle mesh allocation. In the 1,280 × 720 editor benchmark on this RTX 5060, peak draw calls in the Kitewatch effects scenario fell from 839 to 699. Its measured median frame time went from 3.26 to 2.89 ms and p95 from 3.78 to 3.30 ms in two short runs. These are local diagnostic samples with V-sync off. Slower PCs and web builds still need separate measurements.

All 122 focused checks, 160 campaign checks and the physical-input journey passed. The 23-view test exercises title, menus, island views, the Keeper and ten poses.

## Windows release path

The optional Windows Local preset uses the x64 template from the [Godot 4.8 Standard export archive](https://godotengine.org/download/archive/4.8-stable/), checked against the published SHA-512 sums. The extracted template has SHA-256 582330ed96d4981bc408e6db5cf2c46033c5e46c43254f229a6ab1ee1711f9eb. It stays in ignored build storage. The Windows player opened the title and completed a 120-frame smoke test with no recorded diagnostics. The campaign tests run in the editor runtime. The distribution is unsigned.

## Living islands

Compare [the original Lantern Rise](docs/lantern-before.png) with [the new route](docs/lantern.png), [the creek](docs/stream.png) and [the Copper Baths](docs/baths.png). The exported mesh set in art/isle_meshes.glb was authored in Blender 5.3 with tools/isle_meshes.py. Set output_path to the absolute GLB path before running the script in object mode.

Terrain, gem placements, husk movement and the spirit sample the same relief. Water changes footsteps and splashes. Shader-driven grass bends near the spirit, paired wings change stroke with flight speed, and moths lift away when approached. The light and sky transition between regions as you cross bridges.

The review covered 24 rendered views at 1,280 × 720. All 128 focused checks and 160 campaign checks passed. The input journey reached the ending in 4,647 simulation ticks. In this local run the p95 frame times were 3.12 ms at Lantern Rise, 3.66 ms for the effects stress scene and 3.26 ms in Light mode.

## The Copperback and the Needlewing

Two new enemies now appear in the main journey without changing save or chapter requirements. The [Copperback](docs/copperback.png) can be flanked or opened with a weakness, charge or counter. The [Needlewing](docs/needlewing.png) steps aside before committing to three lanes. A perfect dodge favors the attacker while respecting a manual lock. Husks patrol until alerted and coordinate their windups.

The twelve model parts in art/husk_meshes.glb are authored in tools/husk_meshes.py. World-space warning geometry samples the terrain. The same angles and charge lengths drive both the telegraph and the attack. Tests check guard direction, launch height, aim and the final charge location.

All 148 focused checks and 159 campaign checks passed. The playthrough reached the ending in 4,684 ticks. Thirty rendered views included six close and tactical enemy studies. Godot MCP reported a clean startup after a local name collision was corrected.

## Adaptive score and Windows audio cleanup

New original regional parts, drum patterns, a stream, wind, wildlife and five footstep surfaces are rendered by tools/score_layers.gd. The score follows the underlying 32 bars, blends out for the Keeper and returns without restarting. Spatial cues track enemies and water. [Settings](docs/settings.png) now keep separate music and effects levels, inverted vertical look and an impact pause preference. Legacy saves use the previous defaults.

A forced close could leave the Vorbis decoder queued in the audio mixer. Audio players now release their streams before exit and allow the pending mix to drain. Five consecutive 120-frame launches of the updated Windows build produced no shutdown diagnostics. All four entries in the ZIP matched the exported files by SHA-256.

The isolated suites passed 163 focused checks, 159 campaign checks and the physical-input journey. The renderer reviewed 31 views, captured the game audio before its muted output and verified the crossfade, volume control and left/right source positioning. The three short samples peaked between −16.4 and −14.4 dBFS on this machine. These checks measure signal and channel behavior, not listening quality on different speakers.

## Elemental finishers and full chords

A [charged Fire cast](docs/fire.png) and [Wind impact](docs/wind.png) show the new flight surfaces and impact ribbons. The same ribbons follow world-space paths during dashes and transformations. Foreground sunseeds shrink out of the camera sightline. Water streams arriving together now combine their damage readout.

Land a different third element within 2.45 seconds of a reaction for a full chord. This grants a quarter of the Nova meter, refunds 1.2 seconds of charge recovery and interrupts susceptible targets. Each element also changes the effect of a charged hit and Nova. See the combat section of README.md.

The focused tests cover all 24 chord orders, expiry, energy, effect bounds and reset. All 197 checks passed. The 39-view renderer added eight flight and impact views and checked game audio again.

## Four verses at the Belfry

The [Copper Diver](docs/diver.png), [Petal Weaver](docs/weaver.png) and [Cloud Drummer](docs/drummer.png) each introduce one threat and change their pattern at half health. The [Hollow Keeper](docs/keeper.png) combines them in four verses. Charged weaknesses and counters can interrupt a warning. A short recovery prevents repeated stun. The shrine models lower during sentry fights so they no longer block the center lane.

Ripples, falling shards and the moving musical wall use the same ground mesh as the arena. Each wall has an opening between gold lanterns. Tests verify the opening, a hit outside it, a counter from the vacated lane, jump clearance, each attack pattern and cleanup on phase changes and retry.

301 focused checks, 159 campaign checks and the 4,684-tick physical-input journey passed. A 45-view review caught an overlapping objective icon. The corrected sentry captures show each attack instruction in full. Godot MCP started the main scene without diagnostics.

## Cinderhollow and the Dawn Lens • 0.4-dev

[Brin](docs/brin_close.png) watches over a [basalt foundry](docs/west_entry.png) west of Lantern Rise. The optional route uses Fire on the ashvines, Water at two copper mouths, Nature at the seed and Wind for the [updraft](docs/updraft.png). A side outlet reveals an opal. The Dawn Lens disperses hostile shots near a completed chord. These discoveries contribute to spirit experience. The map offers a west shortcut even when the garden is undiscovered.

The 19 original meshes from `tools/west_meshes.py` include separate ribs for each passage, copper mechanisms, Brin and a braided living bridge. The first render revealed an arch through the crystal vault. The new side opening, raised opal and offset seed leave the walkable paths clear. The regional sky, stone and leaf footsteps, spatial spring and wind, and synchronized bronze and kite layers follow the player.

Legacy profiles default to zero progress. The new optional profile keys are `hollow`, `sluices` and `opal`. The test route walks with movement keys, saves and reloads both valve and campaign progress, and checks the two bridge surfaces, interrupted lift, return journey, artifact and fresh start. All 353 focused checks, 159 campaign checks and 4,684 playthrough ticks passed. The 58-view render and mix run passed. Cave frame time at 1280 × 720 was 2.64 ms median and 2.94 ms p95 on an RTX 5060. Godot MCP launched without diagnostics. The local Windows release passed a 120-frame launch and shutdown and all four archived files matched their SHA-256 hashes.

## A moving face, coat and stance

The [updated spirit](docs/porcelain.png) keeps its 36 skin joints. Knees and ankles solve for the [boot positions](docs/stride3.png) along the stride. Weight shifts on braking, both ear tips and four hem panels react to motion, and the two scarf tails integrate in shorter time steps. Elbows and wrists participate in casting and the [greeting](docs/greeting.png) for Pip and Brin. Separate shading for ivory, brass, night glass and fabric preserves the [compass](docs/compass.png) in direct sun. Curved luminous eyelids respond to strain, delight, impact and defeat.

416 focused checks, 159 campaign checks, 4,684 physical-input ticks and 70 rendered views passed. The animation harness checks three movement speeds at 30, 60 and 120 Hz, including knee flexion, ground clearance and consecutive planted samples when the stance lasts multiple frames. It also checks quick transformations, braking, landing, guide gaze and recovery. Reviewed eight phases of the sprint in profile and compared idle, jump, gesture, cave and title frames with the previous rig. Godot MCP launched without diagnostics.

## Combat camera and contact timing

[Target switching at the Copper Baths](docs/flank.png) uses the selected enemy’s bearing, so a second tap can switch again before the first camera turn settles. X cycles clockwise. A right-stick flick selects to either side, with a neutral return before the next flick. T, middle click and D-pad down still toggle lock. The camera uses damped turns and offset framing with a dead zone when foes cross the spirit. Ground motion now integrates the acceleration and braking intervals within the frame.

Hostile bolts test the entire segment against the spirit and the vacated dodge volume, including the original jump height. Player spells resolve contacts along the ray in order, with a separate splash check for Fire. All 446 focused checks, 159 campaign checks and the 4,718-tick input journey passed. The 73-view render pass included the reticle and two phases of switching. Manual camera settling, steering, vertical clearance, movement distance and point-blank turn tests ran at 30, 60 and 120 Hz.

## Forge arts and mastery pages

Each [mastery page](docs/water_tree.png) now pairs two flower skills with two new Cinderhollow choices. A discovery and a flower in either order qualify the spirit for one additional specialization per form. The lower controls change the coat and show or hide the opal. Keyboard, controller and pointer use the same actions and combat restrictions. Existing garden branches and dyes retain their values. Optional profile keys `forge_arts` and `show_opal` default to no equipped specialties and visible jewelry.

Eight effects cover delayed damage, dodge burns, a one-shot ward, grouping, a flower pickup, mark propagation, an extra airborne jump and a perfect-dodge reset. The projectile records its specialty when cast. Repeated contacts cannot trigger a second plant or jump. The ward preserves a successful dodge and counter. Tests cover all eight abilities, prerequisites, a disk reload and a new game. 487 focused checks, 159 campaign checks, the 4,718-tick physical-input journey and 77 rendered views passed.

## Four bridges of the bellmakers

The [lacquer arch](docs/arch0.png), [sluice](docs/pass1.png), [orchard trellis](docs/arch2.png) and [wind fan](docs/pass3.png) replace the repeated barrier. Each has two moving leaves, its own clearance time, and a rising compass. Loading a restored island opens its doors immediately. The decks use the existing walkable spans, with [paper lanterns](docs/span0.png), tiled inlay, flowering rails or feather pennants. [Kitewatch](docs/island3.png) now turns cloth sails with curved spars. Blender source for the 17 new shapes is in tools/crossings.py.

525 focused checks, 159 campaign checks, a 4,718-tick control journey and 93 rendered views passed. The renderer covered the closed, opening, open and midpoint views on each bridge. The review led to trimming a tree beside the sluice, raising the drifting lanterns clear of the camera and keeping the path locked until the last finial sinks. Existing saves need no new fields.

## The Missing Tuesday

A second mode with its own save section, `story`, in the same file. Classic keys are untouched. The code sits beside the classic systems:

| File | Owns |
| --- | --- |
| `game/saga.gd` | Rules, saves, scenes, arenas, footing and menus |
| `game/saga_world.gd` | One chapter's platforms, props and puzzles |
| `game/saga_levels.gd` | The layouts, front to back, as gaps and rises |
| `game/saga_acts.gd` | The second act of each hour, and the helpers every layout is written with |
| `game/tricks.gd` | Floors with rules: scales, belts, pages, balloons, star stairs, coloured paper |
| `game/saga_script.gd` | Every spoken line, letters and the shop |
| `game/gaps.gd` | The hidden course in each hour and the lost things |
| `game/outing.gd`, `game/wagers.gd` | Going back in: time trials with a ghost, wagers and the champions’ round; terms, medal times and coats |
| `game/notice_board.gd` | The board, the coat hooks, the clock over an outing and its closing page |
| `game/small_hours.gd` | The Small Hours: the rounds of a night, the deck they are drawn from and the favours |
| `game/album.gd` | The album: everybody met and beaten, on a turntable |
| `game/darkroom.gd`, `art/darkroom.gdshader` | The photo mode: camera, poses, borders and papers |
| `game/turns.gd` | Whose move it is in a ring: one attacker at a time, and the quiet after a blow |
| `game/score_sheet.gd` | A champion’s phrase as a row of signs under its name |
| `game/moments.gd` | The charts, words and numbers of the fourteen big moments |
| `game/ride.gd` | Slides, rails and falls along a curve |
| `game/pursuit.gd` | Chases, with a front that eats the platforms behind you |
| `game/voyage.gd` | Fights on a deck that travels |
| `game/stages.gd` | The floor pattern and the crowd round each arena |
| `game/direction.gd` | Shots and light during conversations |
| `game/blocking.gd` | Where everybody stands, turns and looks during a scene, what they hold, and how those who listen react |
| `game/company.gd` | The bell: who walks beside the hero and what each of them does in a fight |
| `game/foyer.gd` | The front page: the Waiting Room as the open story left it |
| `game/gravitas.gd` | Wind-up, blow and recovery for each champion attack |
| `game/options.gd`, `game/tongue.gd` | Settings, difficulty terms and languages |
| `game/saga_cast.gd`, `game/saga_hud.gd` | Character models, portraits and story pages |
| `game/blade.gd`, `game/brawl.gd` | The four weapons, their arts, launches, dazes, finishers and rank |
| `game/figure.gd` | The hero’s fighting poses, blended over the 36-joint rig |
| `game/flair.gd`, `art/flair.gdshader` | Impact stars, waves, cracks, trails, afterimages and warning glints in one MultiMesh |
| `game/foe.gd`, `game/fuse.gd`, `game/champion.gd` | Story enemies, the Fusewick and the sculpted champions |
| `game/resident.gd` | The seven enemies that belong to one hour each |
| `game/stagecraft.gd` | What each champion's ring does: clock hands, book, traffic, crossed out days |
| `game/story_sound.gd` | Score layers and spoken syllables, `audio/story` |
| `game/orchestra.gd` | Music and effects of the whole game. A sound that is not imported yet is skipped, because an error here opens the script in the editor. `game/audio.gd`, `game/sound.gd` and `game/music.gd` are old copies that nothing loads: they stay only because Git refuses to pull over a file that somebody has edited by accident |
| `tools/script_lock.gd` | Keeps scripts read-only in the Godot editor, so game keys are never typed into them. Started by `addons/debug_menu/plugin.gd`, switched off in Project > Tools |
| `tools/blender/` | `cast`, `husks`, `bosses`, `arms`, `lands`, `flora`, `props`, `rides` and `pages`, all built on `forge.py` (Blender 5.3 Python module) |

A jump clears about 4.2 m and rises 1.5 m. The second Wind jump roughly doubles the rise. Story arenas register in `Map.arenas` from index `STORY_BASE`, so enemies, warnings and guardian patterns work there unchanged. Champion stamina and phrases are in `saga.BOSSES`.

A stroke pressed as the last one ends lands On the dot for ×1.3. Every blow glints .20 s before it lands, which is also the parry cue. `flair.watch()` draws the glint for all foes and champions. The low quality setting turns off glow with shadows and MSAA.

`tools/story_score.py` writes each piece as MIDI, plays it through FluidSynth and masters it. A tune is exactly twice the length of its fight stem, and `tests/story.gd` checks that both start in every hour.

Enemies between the lens and the spirit now thin out through the `veil` instance uniform. Their attack warnings stay solid.

Story meshes keep painted sRGB with baked occlusion in vertex colour, one minus glow in alpha and a material number in UV.x. `art/clay.gdshader` reads all three.

Godot thins a mesh out as it gets smaller on screen, which makes eyes ragged. `Cast.DETAIL` is the `lod_bias` that keeps every figure whole at talking distance.

### Taking turns

In a story ring one enemy attacks at a time. `turns.gd` hands out the word: a foe asks, winds up, strikes and gives it back, then owes a rest. `crowd`, `rest` and the other keys in `options.TERMS` set how much of a wave stands on the floor and how long the quiet lasts for each difficulty. A champion reads its moves from the phrases in `saga.BOSSES`; the last beat of each phrase is always the opening. Numbers and words off a blow go through `hud.berth()`, which never prints one over another. `tests/fights.gd` holds these rules and what a mistake costs; `tests/rings.gd` checks that a red mark on the floor is where the blow lands.

### Going back

Wagers, trials, encores and the Small Hours are all an `Outing`: a card of terms laid over an ordinary hour, with nothing written to the story. A night is drawn from `DECK` in `small_hours.gd` with a seed. `tests/night.gd` plays nights and encores through, reads every album page and develops photographs.

### What nobody says

The head of `game/saga_script.gd` holds what really happened on Tuesday. The scenes only ever show traces of it: ink on the fingers, a page cut out with a ruler, a hand that starts to wave. When you write a line, keep three rules. A clue is never explained in the scene that shows it. Nobody makes a speech about time. Capitals belong to Bombazine and to real shouting, not to Wick’s ordinary talk. `Script_.KEEPERS` still counts ten seconds for each person, but the scenes name what each of them kept, never the number.

### Writing a scene

A line is `[who, words, mood, pose, cue]`; the last three may be left out. A question is `{"ask": words, "options": [[label, tag, reply lines]]}`, and `{"if": tag, "say": lines}` or `{"unless": …}` plays only for those who chose it. Cues are joined with `;`:

| Cue | Does |
| --- | --- |
| `shot:name`, `on:who` | Frames the line, or looks at somebody other than the speaker |
| `go:who:where`, `face:who:whom` | Moves a figure to a mark, or turns it |
| `pose:who:pose`, `react:who:mood[:pose]` | A gesture or a face for somebody who is not talking |
| `hold:who:thing`, `pass:who` | Puts a prop in a hand, or hands it over |
| `picture:name`, `dusk`, `dim`, `lit`, `shake`, `tear`, `back`, `snip`, `asleep`, `awake` | A drawn page, the light, the room and Wick |
| `1.2~cue` | Any of these, that many seconds into the line |

`tests/tale.gd` plays every scene once for every combination of earlier choices, in both languages, and checks that each tag a scene asks about can really have been earned. `tests/fights.gd` rejects a cue it does not know.

### The bell

`company.gd` knows the hour after which each friend will come (`SINCE`), what fills the bell and how long they stay. A visit is a few named steps, from `arrive` to the door closing behind them. Nobody takes a turn from the foes for it: `turns.gd` only asks whether the light is out. In the last fight they come unasked, one for each verse (`LAST_CALL`). `tests/company.gd` checks each friend in a real ring. Their badges come from `godot -s tools/faces.gd`, which photographs the models into `art/story/friends.webp`; run it again after changing a figure.

### The front page

`foyer.gd` builds the Waiting Room from the save that is open and puts a camera in front of three chairs. Who sits there, which doors stand open and whether the day has its name back all follow from `done` and `endings`. It is taken down before either game starts. The pages it stands behind are in `PAGES`.

### Smooth shapes

The hero, the second hero and the cast are drawn with few, large, round forms. Nothing is stuck onto anything else: a shape is a function that tells how far a point is from the surface, shapes flow into one another, and the result is cut out as one skin. An ear grows out of a hood, an arm out of a coat.

`tools/blender/sculpt.py` holds that method for the two heroes. `carve()` turns a shape into a mesh, `finish()` makes a light copy, unfolds it and keeps every fold and stitch of the original in one picture, `art/<hero>_sheet.webp`. `tools/blender/heroes.py` has the heroes themselves; the file and its sheet belong together:

```
python3 tools/blender/heroes.py look  spirit out.jpg    quick pictures
python3 tools/blender/heroes.py build spirit art/spirit.glb
python3 tools/blender/heroes.py build dally  art/dally.glb
python3 tools/blender/heroes.py wings any    art/wings.glb
```

`tools/blender/cast.py` does the same for everybody else with `Clay` and `Model.form` from `forge.py`. It needs `bpy`, NumPy, SciPy and scikit-image.

Faces are drawn, not modelled. `art/face.gdshaderinc` paints eyes, lids, lashes, brows, cheeks and mouth straight onto the skin of a head built with `form(drawn=True)`, so they stay sharp at any distance and slide from one mood to the next. What each person looks like is a row in `FACES` in `game/saga_cast.gd`; `express()` moves it. Wick is `art/flame.gdshader`: her mood is also the height, lean, speed and colour of the flame, in `FLARE`. The coloured strip and dipped ears of the hoods are painted by `pieced()` in `art/bellweave.gdshader`.

`art/clay.gdshader` lets only a trace of the material relief through on figures; scenery keeps all of it. What people wear in metal reflects a small painted room, warmer for gold than for steel.

The picture pages have the same people on them. `tools/blender/pages.py` builds the set and says who stands where, and `tools/pages.gd` puts the game's own figures on it and takes the picture. The portraits next to the bell come from `tools/faces.gd`. Run both again after changing a figure.

### Soft bodies

Every figure of the story bends. `godot --headless --path . -s tools/flesh.gd` reads the sculpted GLBs and writes weighted copies of their meshes, with lighter ones for a distance, to `art/story/soft`; run it again after changing any figure. At run time `game/sinew.gd` hangs those meshes on a skeleton. The joint nodes that the poses write stay in charge: the bones follow them, add elbows (`fold`, `tuck`) and let capes, ears, ribbons and wings trail on springs. Things held in a hand hang from the `fore_l` and `fore_r` nodes.

### Big moments

A ride is a curve and a chart with one word per beat. `#` is an obstacle, `_` a low bar, `x` a hole, `>` a push, `~` something that moves; a whole row of `-` is a bar across, `=` a gap and `^` a ramp. `ride.gd` finds the cheapest way through and lays the seconds along it. If `toll` is 50 or more, the chart cannot be ridden clean and `tests/story.gd` fails. Chases are written in `saga_levels.gd` as ordinary steps between `chase(id)` and `close()`. `tests/pilot.gd` drives all of them with real keys.

The models come from `tools/blender/rides.py`.

### Second acts

`side(builder)` lays a detour and remembers its island and ground in `world.spurs`. Scenery keeps out of its doorway, and `tests/story.gd` walks each one with real keys. A trick floor is an ordinary `slab` with `{"trick": kind}`. None of them counts as safe ground, so a fall returns to the last island.

The seven acts took the bot's playing time for the whole story from about 1170 to about 1750 seconds. The bot does not read, search or think about puzzles. Three hours for a person is an estimate that nobody has measured.

Fights in the new rings were checked with the same two bots as below. The slow one comes close to losing once in each closing ring of hours 3, 5 and 6; the quick one never drops below three hearts.

### Materials

`python3 tools/surfaces.py art/surfaces.png` paints the relief of the eight materials: slope in red and green, tone in blue, polish in alpha. `art/relief.gdshaderinc` lays them on from three sides and is shared by the story shader and the hero's. A bending mesh keeps its resting shape in CUSTOM0, the hero in UV and UV2, so patterns stay put when a limb moves. The global `story_relief` is zero with Light quality.

`tests/story.gd` plays all seven hours. Use `-- --hour=N` in parallel processes to finish in under a minute. Its fights use scripted damage, so it proves that the story can be finished, not that the fights are well balanced. Balance figures came from a separate bot that takes real damage. No person has yet played the whole mode.

`tests/outings.gd` runs each hour against the clock, loses and wins every wager and beats the champions’ round; it takes `-- --hour=N` too. The medal times in `game/wagers.gd` come from that bot’s times: gold is about 1.2 times as long, silver 1.6 and bronze 2.2. To add a wager, add a row to `WAGERS` and its lines to `tools/lang/ui_fr.txt`.

### Two players

`game/duo.gd` adds a second hero to the story. Everything that belongs to one hero is named in three lists (`BODY` on the game, `FEET` on the saga, `HANDS` on the battle). `swap()` exchanges those values with the second hero’s, so `travel`, `blade.tick` and the personal half of `battle.tick` run unchanged for either. With nobody else playing, `on` is false, `mine` is empty and no line of it runs. A new per-hero variable belongs in one of those lists; anything that can hurt a hero should go through `duo.all`, `test_hit` or `test_low`.

Each foe follows one hero and thinks again every second or so. With two, foes have 1.45 times the health and one more of them may wind up at once. The same button-mashing bot took as long over a fight with two as alone, and the hits it took were shared between the two.

Dally comes from the same script as the first hero, `tools/blender/heroes.py`, with ears, a coat and colours of their own.

`tests/duo.gd` checks joining, leaving, helping up, falling and shared blows. `tests/story.gd -- --hour=N --two` plays an hour again with the second hero present.

### Voices

`game/speech.gd` says every line that has a recording. `audio/voices` holds one bank for each language and person: a table of contents, then the takes in Ogg Vorbis. A line is found by the MD5 of `who|English words`, so changing a line in English or French means recording it again, and `tests/voices.gd` names the ones that are out of date. Lines without a take fall back to the six syllables of `story_sound.gd`.

```
godot --headless --path . -s tools/voices/lines.gd -- lines.json
MODELS=<folder> python3 tools/voices/perform.py act lines.json takes/
python3 tools/voices/perform.py pack lines.json takes/
```

`act` skips lines that already have a take. It reads a line one sentence at a time and sets the pauses itself, with a longer one before the last sentence, because that is where the joke usually is. It performs each line with the pace, pitch and liveliness of its mood, has Whisper write down what it hears, and tries again up to three times when that differs from the script. For an actor, save the recordings as `takes/<language>_<key>.wav`, with the keys from `lines.json`, and run `pack` alone. The table of contents also carries an outline of the mouth, one shape for every twentieth of a second.

The hero only thinks, in brackets, and is never read aloud. Prices are left out of what the shop says.

### Text in two languages

Text in the code is English. `tools/lang/story_fr.txt` and `tools/lang/ui_fr.txt` hold one `English => French` pair per line, and `python3 tools/lang/build.py` turns them into `game/tongue_fr.gd`. New text needs a pair in one of them.

### Difficulty

`TERMS` in `game/options.gd` bends every fight at once. A bot that strikes slowly and dodges three blows in ten hardly ever dropped below three hearts, because winning hearts back always cost five blows. The cost now rises within a verse. That bot stays comfortable for three champions and nearly dies one to three times against each of the later four, while one that strikes quickly and dodges six in ten is never below two hearts. A person still has to confirm all of this.

## The Drowned Archive

With the second crossing open, Water at the east pool reveals [the Drowned Archive](docs/vault.png). [Nemi](docs/nemi.png) helps recover the ray’s memories. Six mirrors carry light to [two shells](docs/echo.png) and the [northern terrace](docs/archive_altar.png). The Ebb Pearl calls a delayed Water spell after the main counter projectile connects. The two shells and the pearl grant five experience points in total. Existing saves begin with an undiscovered room. The optional `tide_facets` and `tide_archive` fields store all orientations, memories, map access and the reward. Continue still loads the main island checkpoint.

Blender source in tools/tidevault.py creates 19 forms. The room loads on first entry, with a separate environment, camera bounds, reef shaders, swimming fish, spatial ambience, a 32-beat score layer, and original dive and mirror sounds. Geometry, light, collision and the diagram use the same mirror coordinates. After visual review the camera cutaway leaves the floor intact and the diagram clears the two receivers.

590 focused checks, 159 campaign checks, the 4,718-tick journey and 103 rendered views passed. Tests traverse the room with keys and reload twice. Graph tests verify all 729 orientations, reverse turns and reachability of all three shells. Audio capture confirmed overlapping score layers, no silence in either entrance transition, and stereo placement. The archive benchmark on the local RTX 5060 at 1280 × 720 measured a short p95 of 2.81 ms with V-sync off. Godot MCP started the project without diagnostics.

## Remaining roadmap

1. Refine movement and combat with player feedback, heavy attack balance and story boss stamina.
2. Check new enemy silhouettes, form-specific reactions and pacing in later areas.
3. Polish Lantern Rise first, then extend elemental traversal, fire, water, nature and wind interactions.
4. Add distinct regions, wildlife, landmark puzzles, enemies and pattern-driven bosses.
5. Deepen mastery branches and add world interactions and secrets without grinding.
6. Iterate on HUD, map, accessibility, adaptive music and spatial sound.
7. Profile scenes on target hardware, tune visibility and effects, verify exports and save migration. Multiplayer remains deferred.

## Verification

Run the four isolated Godot suites in README.md after each checkpoint. Inspect gameplay with a real renderer as well. Never test by resetting a player's profile. Keep exports and source backups under ignored build/.
