# Element Combat System

A third-person action RPG combat sandbox for the web, made with Godot 4.8. Teams of three, swapping, parries and elemental reactions, except that the elements are ideologies.

![Verity's banner marks the enemies around it with Crown](docs/screenshot.jpg)

**Play in the browser:** <https://slopmonium.github.io/element-combat-system/>

**Play on Windows or Linux:** download it from the [releases](https://github.com/slopmonium/element-combat-system/releases). The desktop version can show more than a browser can, see [Graphics](#graphics).

## How it plays

Six emblems sit in a circle: **Crown, Cradle, Fang, Torch, Swift, Veil**.

1. **Mark, then react.** Skills and some attacks leave an emblem's mark. A different emblem landing on a marked target causes a reaction. Neighbours help your side (Accord), emblems two apart twist the victim (Tension), and opposites do heavy damage (Schism). There are 15 reactions, one for each pair.
2. **Fight over the arena.** Every reaction pushes the compass toward the emblem that triggered it. An emblem pushed far enough rules, and its law benefits everyone who follows it, enemies included.
3. **Change the regime.** If the change was mostly your doing, you get a reward that grows with how far the new ruler is from the old one.

Enemies hold emblems too. They mark you, react on you and rally for their own side.

## Places

The menu's Places page travels between them.

- **The Council Court** is the sandbox: a ruin in the evening sky to try out teams, reactions and enemies.
- **The Commons** is a wide island around the court, with a land for each emblem. Walk or climb from land to land and clear the camps. The Fang's Wilds, the Torch's Heath, the Crown Lands, the Veil's Hollow, the Cradle's Garden and the Swift's Downs are all held by foes, and the Swift's never stay in one place. Each land is also home to a creature of its own, and not all of them mind company. There is a pool to drink from, and a den that is better entered quietly.
- **Not Yet** is a place to explore. Something is about to land on the town of Tarry, and has been for quite a while. Walk, climb and look around: hardly anything is explained, and there is something to find at the end. Ideologies play no part there, and only a few wild creatures get in the way.

![The gate of Tarry](docs/not_yet.jpg)

What happened in Tarry is written down in [docs/NOT_YET_SPOILERS.md](docs/NOT_YET_SPOILERS.md). It gives everything away, so play first.

## Controls

| Action | Keyboard | Controller | Touch |
|---|---|---|---|
| Move | W A S D | left stick | left side of the screen |
| Camera | mouse | right stick | drag on the right |
| Attack, hold to charge | left click | X | crossed blades |
| Skill | E | Y | emblem |
| Ultimate | Q | RT | ringed emblem |
| Dodge, hold to sprint | Shift | B | gust of wind |
| Jump, and climb onto a ledge in reach | Space | A | double chevron |
| Use what is close by | F | LT | the button that appears |
| Swap, and parry on a gold flash | 1 2 3 | LB, RB | tap a portrait |
| Menu | Tab | Start | menu button |
| Training panel, in the court | T | View, then the directional pad | training button |

The menu pauses the fight. Its Team page lines the team up where you are and shows everybody on the wheel of emblems, with the reactions your three can cause between them. Choose a place, then whoever should take it. The team changes once you resume.

| In the menu | Keyboard | Controller | Touch |
|---|---|---|---|
| Choose a place in the team | 1 2 3, or click | LB, RB | tap |
| Choose a character | arrows and Enter, or click | left stick or directional pad, then A | tap |
| Reorder | R, or drag | X | drag one onto another |
| Undo | Z | Y | button |
| Turn the page | Q, E | LT, RT | tap |

The training panel calls up enemies, heals the team, charges its ultimates and lists past reactions while the fight goes on. The menu's Codex explains every emblem, and Settings holds graphics, sound, controls and credits.

The full design and the reasons behind it are in [docs/DESIGN.md](docs/DESIGN.md).

## Graphics

The menu's Graphics settings have four presets, and every part can be set on its own. Without a choice of yours, the game picks a preset for your machine, and gives up detail if frames run slow.

| | Browser | Desktop |
|---|---|---|
| Low, Medium, High | yes | yes |
| Ultra | | yes |
| Shadows, ambient occlusion, glow, sky reflections, sparks, effect lights, view distance | yes | yes |
| Global illumination (SDFGI), indirect occlusion, scene reflections, light shafts | | yes |
| MSAA 8x, TAA, FSR 1 and 2 | | yes |

Godot's browser builds can only use its Compatibility renderer. The desktop builds use Forward+ and need a graphics card with Vulkan or Direct3D 12. Without one they fall back to the browser's renderer.

## Sound

The calm track gives way to the battle track when an enemy comes near, and returns a few seconds after the last one falls. A battle track that is interrupted for less than a minute and a half goes on where it stopped. When an ideology takes over, the music steps back for a flourish. Tarry has a calm track of its own. The volume is set in the menu, under Settings.

## Running it

Open the folder in Godot 4.8 and press play. From a terminal:

```sh
godot --headless --path . --import     # once, and after adding files
godot --path .                         # play
godot --headless --path . --fixed-fps 60 --script res://tests/run_tests.gd              # all tests
godot --headless --path . --fixed-fps 60 --script res://tests/run_tests.gd -- unit/     # some tests
godot --headless --path . --export-release Web      # or Windows, or Linux. Needs the export templates
```

A web build has to be opened through a web server. Its page also needs a few files next to it:

```sh
cp web/* assets/fonts/{Cinzel,Geist}-Variable.woff2 export/web/
python3 -m http.server -d export/web
```

On a phone, add the page to the home screen to play it as an app. It then covers the whole screen, and the interface stays clear of the notch and the home bar. The team page and the training panel have a layout of their own there, made for two thumbs.

## Extending it

Content is data. Files placed in these folders are picked up without code changes.

- **A character:** duplicate a file in `data/characters/`, then change its `id`, `emblem`, abilities and figure. It appears in the menu's Team page. Each emblem has one character, who stands in its place on the wheel. Their face there comes from `tools/portraits.gd`.
- **An enemy type:** the same in `data/enemies/`. Any emblem can be given to it when it is spawned, unless it has one of its own. If it has a voice, that is a file in `data/sounds/voices/`.
- **An ability:** a list of timed cues (strike, shoot, leave a field, mend, empower, rally) plus its duration, movement and cost. For something new, extend `AbilityCue`.
- **A reaction:** each file in `data/reactions/` is a list of effects. Reorder them, retune them, or extend `ReactionEffect`.
- **Balance of the arena:** `data/tuning/compass.tres`.

- **A place:** a scene with a script that extends `Place` on its root, and a file in `data/places/` that names it. It appears in the menu's Places page. Its `gathering` is where the team lines up while the menu is open: level ground, with about seven metres of room behind it for the camera. It also needs a file with the same `id` in `data/sounds/places/`, for its music and wind.

### Animating the built-in figures

Actions are poses over time in `src/visuals/figure/posing/`: `blade_clips.gd` for held weapons, `claw_clips.gd` for claws, `gesture_clips.gd` for the rest. A pose says where the hands, feet and weapon should be, and the joints are worked out from that. A clip marks its `beats`, the moments its blows land. They always fall on the ability's cues, so retiming an ability never breaks its animation. The clip names are what an ability's `animation` can be. The trace a blow leaves follows the weapon through the clip, so a new clip gets the right one by itself. A model of your own can tell its path by overriding `sweeps()` of `ActorVisual`, and otherwise gets a level cut.

What hangs loose is listed in `sway_plan.gd`, with its stiffness, weight and drag. Hair, capes, coats and banners are simulated joints that share one wind with the grass and trees.

### Characters from Blender

The six characters of the team and the enemies are modelled and animated in Blender. The files in `art/figures`, such as `verity.blend`, are the sources: body, skeleton, controls to pose them with, and one action for each move. Open one in Blender 4.0 or newer, and after changing something write it out for the game:

```sh
python3 tools/figures/figure.py export verity    # --help lists everything else it can do
godot --headless --path . --import
```

- **Moves** are named after the `animation` of the ability that uses them, besides `ready`, `walk`, `run`, `fall`, `dazed`, `climb` and `defeat`. A marker named `blow` says when a blow lands. The game plays a move so that its blows fall on the ability's cues, and reads the trace of a blow from the weapon's path. A walk or run carries the ground it covers as its `stride`, so that feet do not slide.
- **Cloth and hair** have joints in Blender, but nobody animates them: they swing by themselves in the game. How stiff or heavy they are, and what they cannot pass through, is set in `scenes/figures/<name>.tscn`.
- **Faces** are modelled too, with a shape for each expression, so that they stay sharp in a close-up and can blink.
- **Tools help with moves.** `figure.py touch` tells where parts go through each other, `untangle` moves them apart with the smallest change that works, and `roll` keeps the weapon from spinning in the hand and turns its edge into the blow. `look`, `sheet` and `film` make pictures. `characters/<name>_moves.py` holds the moves that are described by key poses, and `pose` makes them.
- **The body** is described by `tools/figures/characters/<name>.py`. `remodel` builds it again from there and keeps the moves. Once someone has sculpted on the model by hand, only the `.blend` knows how it looks, and that command must not be used on it any more.
- **A built-in figure** becomes a Blender character in four steps:

```sh
xvfb-run -a godot --path . --rendering-method gl_compatibility --audio-driver Dummy --script res://tools/figures/read_look.gd -- res://data/characters/wren.tres /tmp/wren
godot --headless --path . --script res://tools/figures/read_moves.gd -- res://data/characters/wren.tres /tmp/wren.json
cp /tmp/wren/wren.py tools/figures/characters/
python3 tools/figures/figure.py start wren --moves /tmp/wren.json
```

Its colours, proportions and moves are then right. Hair and outfit have to be modelled, in its script or by hand. `tools/figures/kit` comes from the `blender-characters` skill in [agent-tools](https://github.com/slopmonium/agent-tools), which also explains how to go on. Change the kit there, not here.

### Statues and bones

What is too round for simple shapes, such as the fallen king, the clasped hands and the bones of the beast, comes from Blender as well:

```sh
blender -b -P tools/statues/statue.py -- king_head --look /tmp/king.png    # writes the model, and a picture of it
godot --headless --path . --import
```

A script in `tools/statues/statues` says what a statue is made of: bones, flesh and cloth as volumes that melt into each other. One skin is drawn around all of it and thinned out until a phone can take it. `art/statues` holds the results as Blender files, to look at or to sculpt on by hand. The game gives them their colours (`Carving`).

### Using another model

The built-in figures are built in code from a `FigureDefinition`: hair, outfit, weapon, gaze and colours. Combat only knows the `ActorVisual` interface, so any character can use an imported model instead:

1. Make a scene with `ModelVisual` (`src/visuals/model_visual.gd`) on its root, and your model below it, facing -Z.
2. Assign the model's `AnimationPlayer`, and name its idle, run, fall, stagger and defeat clips.
3. Fill in `action_clips`, which maps each ability's `animation` name to one of your clips. Clips are sped up or slowed down to fit the ability's duration. `play_action` also receives the times of its blows, if you want to line them up.
4. Set the scene as `visual` in the character's or enemy's data file.

### Changing the sounds

- **A sound effect:** each file in `data/sounds/` is a cue: its variations, volume, pitch, and how many may sound at once. `data/sounds/combat/combat_sounds.tres` says which cue belongs to which weapon, emblem and kind of reaction.
- **The music:** `data/music/` holds the calm track, the battle track and the takeover flourish, with their fades and how long a place in the music is remembered.
- **The recordings:** `tools/audio/sounds.py` downloads the originals and layers, trims and levels them. Whatever you add needs a file in `data/credits/`.

### Repainting the world

The textures in `assets/textures` are painted by the Python scripts in `tools/textures` (they need numpy and Pillow). Run one to redraw its texture.

`surfaces.py` starts from scans instead. It downloads them from Poly Haven, brushes away their small noise and keeps only relief and tone, so the colours stay the game's own. To try another scan, change its name in the table at the top.

## Deploying

Every push is tested and exported by GitHub Actions. Pushes to the default branch are also published to GitHub Pages. That needs one setting, once: **Settings → Pages → Source: GitHub Actions**.

Pushing a version tag such as `v1.0.0` builds the Windows and Linux versions and publishes them as a release. To try those builds without a release, start the "Desktop builds" workflow by hand and download its artifact.

## Licence and credits

The code is under the [MIT licence](LICENSE). The interface follows [Arcane UI](https://github.com/slopmonium/arcane-ui) (MIT). The texts of the font and icon licences are next to the files.

The game also uses the work below, which keeps its own licence. The Credits, in the menu's Settings, show the same list, from `data/credits`.

| Work | By | Licence | Changes |
|---|---|---|---|
| [At The End Of All Things](https://www.scottbuckley.com.au/library/at-the-end-of-all-things/) | Scott Buckley | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) | only the first half |
| [Echoes Of Home](https://www.scottbuckley.com.au/library/echoes-of-home/) | Scott Buckley | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) | only the first two minutes |
| [Into The Wilds](https://www.scottbuckley.com.au/library/into-the-wilds/) | Scott Buckley | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) | shortened to a loop, its last chord is used for takeovers |
| [8 Heals and Buffs SFX](https://opengameart.org/content/8-heals-and-buffs-sfx) | leohpaz | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) | trimmed and mixed |
| [8 Magic Attacks](https://opengameart.org/content/8-magic-attacks) | leohpaz | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) | trimmed and mixed |
| [12 Player Movement SFX](https://opengameart.org/content/12-player-movement-sfx) | leohpaz | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) | trimmed and mixed |
| [Dog Snarl Grunt Grumble](https://opengameart.org/content/dog-snarl-grunt-grumble) | qubodup | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | trimmed and mixed |
| [Fantozzi's Footsteps](https://opengameart.org/content/fantozzis-footsteps-grasssand-stone) | Fantozzi | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | trimmed and mixed |
| [37 hits/punches](https://opengameart.org/content/37-hitspunches) | Independent.nu | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | trimmed and mixed |
| [Interface Sounds](https://opengameart.org/content/interface-sounds) | Kenney | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | trimmed and mixed |
| [50 RPG sound effects](https://opengameart.org/content/50-rpg-sound-effects) | Kenney | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | trimmed and mixed |
| [Wind whoosh loop](https://opengameart.org/content/wind-whoosh-loop) | SketchMan3 | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | trimmed and mixed |
| [10 Impact/Shield Blocks](https://opengameart.org/content/10-impactshield-blocks) | StarNinjas | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | trimmed and mixed |
| [20 Sword Sound Effects](https://opengameart.org/content/20-sword-sound-effects-attacks-and-clashes) | StarNinjas | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | trimmed and mixed |
| [RPG Sound Pack](https://opengameart.org/content/rpg-sound-pack) | artisticdude | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | trimmed and mixed |
| [Swishes Sound Pack](https://opengameart.org/content/swishes-sound-pack) | artisticdude | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | trimmed and mixed |
| [75 CC0 breaking / falling / hit sfx](https://opengameart.org/content/75-cc0-breaking-falling-hit-sfx) | rubberduck | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | trimmed and mixed |
| [80 CC0 creature SFX](https://opengameart.org/content/80-cc0-creature-sfx) | rubberduck | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | trimmed and mixed |
| [80 CC0 RPG SFX](https://opengameart.org/content/80-cc0-rpg-sfx) | rubberduck | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | trimmed and mixed |
| [100 CC0 SFX](https://opengameart.org/content/100-cc0-sfx) | rubberduck | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | trimmed and mixed |
| [80 CC0 creature SFX](https://opengameart.org/content/80-cc0-creature-sfx) | rubberduck | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | trimmed and mixed |
| [Dog Snarl Grunt Grumble](https://opengameart.org/content/dog-snarl-grunt-grumble) | qubodup | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | trimmed and mixed |
| [Forrest Ground 01](https://polyhaven.com/a/forrest_ground_01) | Poly Haven | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | repainted |
| [Painted Plaster Wall](https://polyhaven.com/a/painted_plaster_wall) | Poly Haven | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | repainted |
| [Rock Face 03](https://polyhaven.com/a/rock_face_03) | Poly Haven | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | repainted |
| [Rocks Ground 02](https://polyhaven.com/a/rocks_ground_02) | Poly Haven | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | repainted |
| [Roof Slates 02](https://polyhaven.com/a/roof_slates_02) | Poly Haven | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | repainted |
| [Rough Wood](https://polyhaven.com/a/rough_wood) | Poly Haven | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | repainted |
| [Sakura Bark](https://polyhaven.com/a/sakura_bark) | Poly Haven | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | repainted |
| [Geist and Geist Mono](https://vercel.com/font) | Vercel and basement.studio | [SIL Open Font License](https://openfontlicense.org) | unchanged |
| [Cinzel](https://github.com/NDISCOVER/Cinzel) | the Cinzel project authors | [SIL Open Font License](https://openfontlicense.org) | unchanged |
| [Lucide icons](https://lucide.dev) | the Lucide contributors | [ISC](https://lucide.dev/license) | unchanged |
| [Godot Engine](https://godotengine.org) | Juan Linietsky, Ariel Manzur and contributors | [MIT](https://godotengine.org/license) | unchanged |
