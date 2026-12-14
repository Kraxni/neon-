# ELEMENTA development log

Godot 4.8 Standard • Windows first • Compatibility renderer

## Playable checkpoints

- 0.2 introduced three-cast elemental chains, perfect dodges, counters, targeting and coordinated windups. Saves still use bellwake.cfg.
- Traversal adds precision walking (Ctrl), sprinting (K or LT), variable jump height and a 145 ms landing buffer. Release the jump button early for a short hop. Wind retains its second jump. Paths have solid edges and no walk-off falls, so coyote time is unnecessary.
- Camera changes lower Adventure view and retract the boom around registered obstacles. The near cutaway still handles foliage. Decorative geometry without collision proxies may still obstruct the view.

## Spirit and charged casting • 0.3-dev

Blender-generated sun ears and a pleated bell coat attach to the procedural character joints. The mesh generator is in tools/spirit_mesh.py. Animated hands, ears, face and a luminous orbit show charge progress. Hold L or D-pad up for 0.72 s and release for a 2.65× cast with a 2.4 s cooldown. Early release casts light, dodge cancels and changing elements preserves the charge.

The final verification passed 70 focused checks and 160 campaign checks. The physical-input journey reached the ending in 4,548 ticks. Godot 4.8 launched the main scene without reported errors. See [combat](combat-03.png) and [casting](spirit-03.png). Windows release templates were unavailable. No sustained frame-rate claim has been verified.

## Remaining roadmap

1. Refine movement and combat with player feedback, optional target lock, heavy attack balance, recovery and stagger.
2. Expand the spirit rig, expressions, defeat, interaction poses and transformation silhouettes.
3. Polish Lantern Rise first, then extend elemental traversal, fire, water, nature and wind interactions.
4. Add distinct regions, wildlife, landmark puzzles, enemies and pattern-driven bosses.
5. Expand Bellwake lore, NPCs, mastery, cosmetics and exploration rewards without mandatory grinding.
6. Iterate on HUD, map, accessibility, adaptive music and spatial sound.
7. Profile scenes on target hardware, tune visibility and effects, verify exports and save migration. Multiplayer remains deferred.

## Verification

Run the three isolated Godot suites in README.md after each checkpoint. Inspect gameplay with a real renderer as well. Never test by resetting a player's profile. Keep exports and source backups under ignored build/.
