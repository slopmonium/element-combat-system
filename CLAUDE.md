# Element Combat System

Godot 4.8, typed GDScript, GL Compatibility renderer, single-threaded web export. Read `docs/DESIGN.md` before changing how combat works: it records decisions the owner made, and what was left for later.

## Commands

```sh
godot --headless --path . --import      # after adding or renaming files, or class_name errors appear
godot --headless --path . --fixed-fps 60 --script res://tests/run_tests.gd -- [filter]   # "unit/", "test_compass", one test's name
godot --headless --path . --export-release Web    # writes export/web
```

## Structure

Dependencies point downward only.

| Folder | Holds | May use |
|---|---|---|
| `src/ideology`, `src/stats` | pure rules, no nodes | nothing else |
| `src/combat`, `src/abilities` | hits, reactions, statuses, timed actions | the above |
| `src/actors`, `src/team` | bodies, enemy AI, the player's team | the above |
| `src/visuals`, `src/ui`, `src/arena`, `src/camera` | everything seen | listens to the above, never decides outcomes |
| `src/sandbox` | connects it all | everything |

## Conventions

- One responsibility per script, and a `##` comment under `class_name` that says what it is.
- `Battle` is the hub. Presentation reacts to its signals. Combat code never refers to visuals or interface.
- Content belongs in `data/*.tres`, not in code.
- Never use `[editable path=...]` in a scene. Exporting writes layout resets onto the inner nodes, so the build breaks while the editor looks fine. Give the inner scene's root exports instead, as `Hud` does.
- Enemies and players share the same combat code. Differences go in data, such as `AfflictEffect.player_status`.
- The interface follows Arcane UI. Colours and fonts come from the tokens in `src/ui/arcane/arcane.gd`, never from hex values in a widget. After changing a token or `arcane_theme.gd`, run `godot --headless --path . --script res://tools/sync_theme.gd`. Gold is for the one main action of a view, highlights are tinted rather than solid, and numbers use the mono font.
- Everything seen is built in code: `src/visuals/shapes/PartMesh` makes shapes, `src/visuals/figure` the characters, `src/arena/scenery` the world. A mesh's vertex alpha says what a surface is made of: use `FigurePaint` for figures.
- Emblem colours are never baked into figure meshes. Tinted parts hold a brightness and the shader applies the tint, so a mesh is built once per look.
- Shaders that should react to the ruler read the globals `regime_color` and `regime_strength`, set by `RegimeMood`.
- Light and shade come from `toon()` in `assets/shaders/toon.gdshaderinc`. The arena is bright, so effects need saturated colour and a dark edge, not white glow.
- A shader parameter that a tween animates needs a value set first, or the tween fails.
- After changing the interface or input, check an exported build in a browser, not just the tests.
