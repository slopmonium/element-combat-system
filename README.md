# Element Combat System

A third-person action RPG combat sandbox for the web, made with Godot 4.8. Teams of three, swapping, parries and elemental reactions, except that the elements are ideologies.

![Verity's banner marks the enemies around it with Crown](docs/screenshot.jpg)

**Play in the browser:** <https://slopmonium.github.io/element-combat-system/>

**Play on Windows or Linux:** download it from the [releases](https://github.com/slopmonium/element-combat-system/releases). The desktop version can show more than a browser can, see [Graphics](#graphics).

## How it plays

Six emblems sit in a circle: **Crown, Cradle, Fang, Torch, Road, Veil**.

1. **Mark, then react.** Skills and some attacks leave an emblem's mark. A different emblem landing on a marked target causes a reaction. Neighbours help your side (Accord), emblems two apart twist the victim (Tension), and opposites do heavy damage (Schism). There are 15 reactions, one for each pair.
2. **Fight over the arena.** Every reaction pushes the compass toward the emblem that triggered it. An emblem pushed far enough rules, and its law benefits everyone who follows it, enemies included.
3. **Change the regime.** If the change was mostly your doing, you get a reward that grows with how far the new ruler is from the old one.

Enemies hold emblems too. They mark you, react on you and rally for their own side.

| Action | Keyboard | Controller | Touch |
|---|---|---|---|
| Move | W A S D | left stick | left side of the screen |
| Camera | mouse | right stick | drag on the right |
| Attack, hold to charge | left click | X | crossed blades |
| Skill | E | Y | emblem |
| Ultimate | Q | RT | ringed emblem |
| Dodge, hold to sprint | Shift | B | gust of wind |
| Jump | Space | A | double chevron |
| Swap, and parry on a gold flash | 1 2 3 | LB, RB | tap a portrait |
| Menu | Tab | Start | menu button |

The menu spawns enemies, changes the team, and holds the reaction log and a codex of every emblem.

The full design and the reasons behind it are in [docs/DESIGN.md](docs/DESIGN.md).

## Graphics

The menu's Graphics page has four presets, and every part can be set on its own. Without a choice of yours, the game picks a preset for your machine, and gives up detail if frames run slow.

| | Browser | Desktop |
|---|---|---|
| Low, Medium, High | yes | yes |
| Ultra | | yes |
| Shadows, ambient occlusion, glow, sky reflections, sparks, effect lights | yes | yes |
| Global illumination (SDFGI), indirect occlusion, scene reflections, light shafts | | yes |
| MSAA 8x, TAA, FSR 1 and 2 | | yes |

Godot's browser builds can only use its Compatibility renderer. The desktop builds use Forward+ and need a graphics card with Vulkan or Direct3D 12. Without one they fall back to the browser's renderer.

## Running it

Open the folder in Godot 4.8 and press play. From a terminal:

```sh
godot --headless --path . --import     # once, and after adding files
godot --path .                         # play
godot --headless --path . --fixed-fps 60 --script res://tests/run_tests.gd              # all tests
godot --headless --path . --fixed-fps 60 --script res://tests/run_tests.gd -- unit/     # some tests
godot --headless --path . --export-release Web      # or Windows, or Linux. Needs the export templates
```

A web build has to be opened through a web server, for example `python3 -m http.server -d export/web`.

On a phone, add the page to the home screen to play it as an app. It then covers the whole screen, and the interface stays clear of the notch and the home bar.

## Extending it

Content is data. Files placed in these folders are picked up without code changes.

- **A character:** duplicate a file in `data/characters/`, then change its `id`, `emblem`, abilities and figure. It appears in the menu's Team page.
- **An enemy type:** the same in `data/enemies/`. Any emblem can be given to it when it is spawned.
- **An ability:** a list of timed cues (strike, shoot, leave a field, mend, empower, rally) plus its duration, movement and cost. For something new, extend `AbilityCue`.
- **A reaction:** each file in `data/reactions/` is a list of effects. Reorder them, retune them, or extend `ReactionEffect`.
- **Balance of the arena:** `data/tuning/compass.tres`.

### Animating the built-in figures

Actions are poses over time in `src/visuals/figure/posing/`: `blade_clips.gd` for held weapons, `claw_clips.gd` for claws, `gesture_clips.gd` for the rest. A pose says where the hands, feet and weapon should be, and the joints are worked out from that. A clip marks its `beats`, the moments its blows land. They always fall on the ability's cues, so retiming an ability never breaks its animation. The clip names are what an ability's `animation` can be.

What hangs loose is listed in `sway_plan.gd`, with its stiffness, weight and drag. Hair, capes, coats and banners are simulated joints that share one wind with the grass and trees.

### Using a real model

The built-in figures are built in code from a `FigureDefinition`: hair, outfit, weapon, gaze and colours. Combat only knows the `ActorVisual` interface, so any character can use an imported model instead:

1. Make a scene with `ModelVisual` (`src/visuals/model_visual.gd`) on its root, and your model below it, facing -Z.
2. Assign the model's `AnimationPlayer`, and name its idle, run, fall, stagger and defeat clips.
3. Fill in `action_clips`, which maps each ability's `animation` name to one of your clips. Clips are sped up or slowed down to fit the ability's duration. `play_action` also receives the times of its blows, if you want to line them up.
4. Set the scene as `visual` in the character's or enemy's data file.

### Repainting the world

The textures in `assets/textures` are painted by the Python scripts in `tools/textures` (they need numpy and Pillow). Run one to redraw its texture.

`surfaces.py` starts from scans instead. It downloads them from Poly Haven, brushes away their small noise and keeps only relief and tone, so the colours stay the game's own. To try another scan, change its name in the table at the top.

## Deploying

Every push is tested and exported by GitHub Actions. Pushes to the default branch are also published to GitHub Pages. That needs one setting, once: **Settings → Pages → Source: GitHub Actions**.

Pushing a version tag such as `v1.0.0` builds the Windows and Linux versions and publishes them as a release. To try those builds without a release, start the "Desktop builds" workflow by hand and download its artifact.

## Licence

The code is under the [MIT licence](LICENSE). The interface follows [Arcane UI](https://github.com/slopmonium/arcane-ui) (MIT). The rock, bark and turf in `assets/textures/surfaces` are repainted from [Rock Face 03](https://polyhaven.com/a/rock_face_03), [Sakura Bark](https://polyhaven.com/a/sakura_bark) and [Forrest Ground 01](https://polyhaven.com/a/forrest_ground_01) by Poly Haven (CC0). The fonts in `assets/fonts` are under the SIL Open Font License and the [Lucide](https://lucide.dev) icons in `assets/icons` under the ISC licence, both included next to them.
