# Element Combat System

Godot 4.8, typed GDScript. Desktop builds use the Forward+ renderer, the single-threaded web export uses GL Compatibility, and both must look right. Read `docs/DESIGN.md` before changing how combat or a place works: it records decisions the owner made, and what was left for later. `docs/NOT_YET_SPOILERS.md` holds the story and the secret of Tarry. The owner wants to find them out by playing: never mention them in chat, commit messages or other documents.

## Commands

```sh
godot --headless --path . --import      # after adding or renaming files, or class_name errors appear
godot --headless --path . --fixed-fps 60 --script res://tests/run_tests.gd -- [filter]   # "unit/", "test_compass", one test's name
godot --headless --path . --export-release Web    # writes export/web. Also Windows and Linux
cp web/* assets/fonts/{Cinzel,Geist}-Variable.woff2 export/web/    # the page's loading bar, and what makes it installable
godot --path . --rendering-method gl_compatibility    # see the browser's picture without a browser
```

Sounds, pictures, fonts and models are in Git LFS. If the import complains about them, or one is a few lines of text, run `git lfs install --local && git lfs pull` first. New kinds of asset files need a line in `.gitattributes`.

## Structure

Dependencies point downward only.

| Folder | Holds | May use |
|---|---|---|
| `src/ideology`, `src/stats` | pure rules, no nodes | nothing else |
| `src/graphics` | graphics settings: what can be chosen, saving, giving up detail under strain | nothing else |
| `src/volume`, `src/credits` | volume settings and saving them, whose work is used | nothing else |
| `src/loading` | loading steps, taken a few per picture | nothing else |
| `src/combat`, `src/abilities` | hits, reactions, statuses, timed actions | the above |
| `src/actors`, `src/team` | bodies, enemy AI, the player's team | the above |
| `src/interaction` | what can be used or read in the world | the above |
| `src/places` | what a place is, travelling between places, who lives there | the above |
| `src/visuals`, `src/ui`, `src/arena`, `src/camera` | everything seen, `src/arena` being the Council Court | listens to the above, never decides outcomes |
| `src/tarry` | the place "Not Yet": its scenery, creatures, rule and secret | all of the above |
| `src/commons` | the place "The Commons": its ground, lands, camps and landmarks | the same as `src/tarry`, but not `src/tarry` |
| `src/audio` | everything heard | listens to all of the above, never decides outcomes |
| `src/sandbox` | connects it all | everything |

## Conventions

- One responsibility per script, and a `##` comment under `class_name` that says what it is.
- `Battle` is the hub. Presentation reacts to its signals. Combat code never refers to visuals or interface.
- Content belongs in `data/*.tres`, not in code.
- Never use `[editable path=...]` in a scene. Exporting writes layout resets onto the inner nodes, so the build breaks while the editor looks fine. Give the inner scene's root exports instead, as `Hud` does.
- A place is a scene with a `Place` on its root, a `data/places` file and a `data/sounds/places` file. The sandbox knows only `Place`. What a place builds late goes in `build_the_rest`, and its sounds in `streams`.
- Physics run on Jolt. Large solid shapes are single trimeshes built by `Structure`, which is much cheaper than many boxes.
- Enemies and players share the same combat code. Differences go in data, such as `AfflictEffect.player_status`.
- The interface follows Arcane UI. Colours and fonts come from the tokens in `src/ui/arcane/arcane.gd`, never from hex values in a widget. After changing a token or `arcane_theme.gd`, run `godot --headless --path . --script res://tools/sync_theme.gd`. Gold is for the one main action of a view, highlights are tinted rather than solid, and numbers use the mono font.
- Everything seen is built in code: `src/visuals/shapes/PartMesh` makes shapes, `src/visuals/figure` the characters, `src/arena/scenery` the world. What floats gets a `Hover` child. A mesh's vertex alpha says what a surface is made of: use `FigurePaint` for figures.
- A figure's actions are `PoseClip`s in `src/visuals/figure/posing`: places for hands, feet and weapon, which `PoseSolver` turns into joints. A clip's `beats` land on the ability's cues. An ability with several blows needs a clip with as many beats.
- What is sculpted, such as statues and bones, is not put together from `PartMesh` shapes. It comes from `tools/statues`: `blender -b -P tools/statues/statue.py -- <name> --look <picture>` (Blender 4). A statue is a script of volumes in `tools/statues/statues`, with tones instead of colours, which `Carving.part` turns into colours. Its `.glb` is left out of exports, because `ReadyMade` packs what is built from it. New ones need the import settings of the others (no tangents, detail levels, shadow meshes or compression). One gets stuck on low round shapes: give them a `bar` to walk on.
- There are two kinds of figures. `src/visuals/figure` builds and poses them in code, `src/visuals/sculpted` plays those made in Blender (the whole team and the enemies). What both need, such as crossfades, leaning, trembling and the course of an action, is in `src/visuals/motion`: a `Pose`, a `Clip` and `PosedVisual`.
- `art/figures/*.blend` is the source of a sculpted character. Never edit the `.glb`. All tools are commands of `tools/figures/figure.py` (`--help`). Never `start` a character whose file exists: it begins from nothing. Change moves through the controls (`ctl_…`) or with key poses in `characters/<name>_moves.py` and `pose`, then run `reach`, `roll`, `untangle`, `steady`, `roll`, `touch` and `still`, `export`, import and run `test_sculpted`. `remodel` builds the body again from its script and keeps the moves.
- `tools/figures/kit`, `figure.py`, `templates` and `moves` are copied from the `blender-characters` skill in slopmonium/agent-tools. Change them there and bring them here with its `scaffold.py --profile element-combat-system --update`. `settings.py`, `characters/` and the two `.gd` files belong to this project.
- Enemies (`grunt`, `caster`, `heavy`) are made of the plain parts in `tools/figures/characters/foe_parts.py` and have at most 1,500 triangles, which `test_enemy_figures` checks. Marks on a mask lie on it instead of being cut into it. Only what one can look under gets a lining. Their limbs are separate, so shoulders and hips have to stay covered. `Weapon.near` must not reach back to the pommel of a long weapon, or `take` tips the weapon up in a blow to keep the pommel clear.
- A beast (`hound`, `behemoth`, `stalker`, `homestead`) is made of the parts in `tools/figures/characters/beast_parts.py`, and its `<name>_shape.py` holds the measures of its trunk and legs. It has a `Beast` for a body and its moves in `characters/<name>_moves.py` are written with `kit/moves/prowling.py` and `pace.py`. Of the commands for moves it takes `pose`, `still`, `sheet`, `film` and `export`. Its scene says `on_all_fours` and names the joints it strikes with (`strikers`), its weapon is `FANGS`. Its `foot_*` is the heel, high above the ground: it stands on `toes_*` and `hand_*`. Places in the moves are real metres, so those of a larger beast are larger. `figure.py pose` says what sinks into the floor, and the Behemoth's claws always reach 5 cm into it.
- A strike that goes on for a while and moves along with its attacker, as a breath or a charge, is an `OnslaughtCue` with an `OnslaughtDefinition`. What it does besides hurting depends on the emblem: an `ElementalEffect` in `data/elements` for each. A new kind of effect is a subclass, and its looks belong to whoever listens to `Battle.onslaught_begun`.
- A breath comes from `ActorVisual.mouth`: `lips` in the figure's scene is where they meet on the modelled body. What is seen of it covers exactly what it strikes (`BreathLook`) and is flat like a fan, not a cone. The owner asked for both and a test measures them.
- An enemy's attack that covers much ground is drawn on it beforehand (`DangerMarks`). A cue says which ground (`AbilityCue.danger`), so the warning cannot differ from what is struck.
- What goes off is a `BlastDefinition` (`src/combat/blasts`): a hit for foes, a harder `own_hit` for its own side, and what it leaves behind. A `Lob` throws one in an arc (`LobCue`), a `Fuse` burns down on somebody first. `Battle` announces both, and `DangerMarks` marks the ground of either.
- A kind of enemy with an `emblem` of its own never holds another. Ask `EnemyDefinition.emblem_for` instead of using a chosen emblem. `pack` is how many come at once, `keg` goes off when one is defeated, and `fright` says when one that is left alone runs and when it gives up.
- What an enemy does without waiting for its turn, such as leaping away when pressed, is a `Reflex` in its definition. Why it stirs is a subclass (`src/actors/reflexes`), how often is up to the ability's cooldown. An `Ordeal` remembers what the enemy has been through. `EnemyDefinition.abilities` lists everything it can do.
- A leap backwards is an ability with a negative `lunge_distance`. An attack that ends a long leap warns of its lane (`StrikeCue.lane`), and an enemy with a long neck needs a larger `lunge_gap`, or its head ends up in its target.
- Only the court is level and at a height of 0. What lies on the ground asks `Ground.under` for it (`Battle.place_field` does so for every lingering area), and a flat marking on it is a `GroundPatch`, which follows slopes. A `PlaneMesh` ends up inside a hill. `test_hillsides` tries both.
- What an enemy does for others of its side just by standing near them is a `ShelterDefinition`, which a `Shelter` in `scenes/enemy.tscn` carries out. `ShelterVfx` shows it. A status that lasts as long as an ability does is a `StanceCue`: it ends too if the ability is interrupted.
- What a blast looks and sounds like depends on its `style`. A new one needs a shape in `LobLook`, a burst in `BlastVfx` and two cues in `combat_sounds.tres`.
- A strike that reaches far around its attacker is `marked` (`StrikeCue`), so that the ground shows it.
- A blow that `shakes_ground` (`HitDefinition`) throws dust out of all the ground it covers (`GroundBurst`), shakes the camera and gets no trace of its own.
- The trace of a beast's blow starts in its body (`Sweep.from`) and goes through whatever strikes, and the glint that warns of a blow is over the head, wherever that is. Never place either by the height of the fighter: a Homestead bites far below its crystal.
- Whoever is put into the world gets its place before it is added. Otherwise it stands in the middle for a moment and pushes others away.
- A beast's neck can slide out of its trunk and into it: `nape` in its moves, in metres. The Homestead hides in its shell that way.
- An enemy that hides among copies of itself has a `DoublesDefinition`, which a `Doubles` in `scenes/enemy.tscn` carries out when `Battle.divided` is announced (`DivideCue`). The copies are ordinary enemies with a `hollow` definition: hits go through them (`HitResolver.went_through`), nothing can hurt them, and they throw no shadow. Nothing else may tell them apart, so whatever is shown on an enemy has to be shown on a hollow one too.
- A figure that `floats` is not heard walking and has a dark spot underneath it (`GroundShade`). A hit that `is_scream` shows rings instead of the trace of a blow (`ScreamVfx`).
- A bird (`harrier`) is a beast whose front legs are wings (`bird_parts.py`). Its moves are written with `characters/bird_moves.py`: what the wings, tips and talons do, from which `flown` works out the keys. It hangs in the air by its moves, and its actor stays on the ground.
- Whoever flies has a `fallen_height` (`ActorDefinition`): how tall it is while helpless. `Combatant.stature` and `heart` follow it, so ask those instead of `height`. `DownfallVfx` and `DownfallSounds` show how it hits the ground, `DiveLook` its dive. Such a figure needs a move `defeat_lying` beginning where `dazed` lies.
- An `OverreachCue` brings its user to grief if the ability has struck nobody until then (`AbilityUse.landed`). A dodge counts as a miss.
- Enemies that always come together name each other in `EnemyDefinition.companions`, and `company` is what the training panel calls them. `EnemySpawner.arrived` tells of everyone who has come.
- What an enemy has to do before its own plans is a `Duty` (`src/actors/duties`). Whoever gives it to an `EnemyBrain` takes it away again.
- A moment in an ability that somebody else waits for, such as grasping something or giving an order, is a `SignCue`. `Battle.sign_given` passes it on, so combat does not know what it is for.
- The Heirs' crown (`src/actors/crown`) is up to the `Succession` alone: `Crown` only knows where it is, `Heirs` who is left, `RoyalOrders` when they strike together, `CrownCourse` where it can roll to. What an heir needs for it is its `ClaimDefinition`. `CrownVfx` and `CrownSounds` listen.
- Whoever changes size does so through `Actor.grow`. `Combatant.growth` makes its blows reach further, and `DangerMarks` follows it. `Combatant.shaken_by` says which emblems break its poise faster.
- The Heirs share the moves in `characters/heir_moves.py`. A `Bearing` holds what differs: how each stands, how its weapon hangs, and where it lies.
- Look at `figure.py touch <name> ready` before anything else: a weapon that touches the body in the ready pose does so at the start of every move. With clean poses `untangle` is not needed, and it can wrench a weapon aside or make it spin (`test_an_even_blade_does_not_spin`). Correct the pose, and then run only `reach`, `roll`, `steady`, `roll`. The attacks of the Heirs were made that way. A `flat` that follows the plane of a swing keeps the blade from rolling.
- A status that has to be seen from afar is in `StatusGlow`: everything in the emblem's colour on the body shines.
- What a figure throws leaves its hand (`ActorVisual.let_go`), and the next is there after `next_at_hand` seconds. One that panics runs with its move `flee`, if it has one.
- In the training panel the kinds of foes are buttons, and on small screens two arrows (`KindChooser`): another row does not fit on a phone.
- When the duration of a breath or a charge changes, its move changes as well: the head turns with the sweep, and the gallop's rounds have to cover `lunge_distance`. The sounds of its hooves are timed in `data/sounds/voices`.
- Where something shows or sounds on a fighter comes from `Combatant.heart`, never from a fixed height: a Hound is half as tall as the team.
- Sculpted characters are modelled at ordinary size. The game applies `figure.size`.
- The body of a sculpted character is one mesh, made by `figure.body` in `tools/figures/kit/parts`, never separate limbs, except for enemies. After changing it look at `figure.py bends <name>`.
- A sculpted move's name, `blow` markers, `loop` and `stride` reach the game as `extras` of the skeleton. Its length does not have to match the ability's, but the ability's `duration` should be close, or it looks hurried.
- In `characters/<name>_moves.py` a move can say `planted=[(first, last)]` for the frames in which its weapon rests on the ground. `untangle` then leaves the weapon there and moves only the arms.
- Modelled faces have blend shapes for expressions. `FaceShapes` sets them and `SculptedVisual` chooses, from what the figure does.
- Rusk has no weapon: her claws belong to her hands. Fingers and claws point along the negative `flat` of a hand, and `laid` at 1 makes a hand lie the way its pose says, as on the ground. Use `right` and `left` in `rusk_moves.py`. Her traces come from the hand in front, or from both.
- Every cue of an ability is a beat of its move, also one that only leaves a field or gives a status. Two cues at the same time share a beat.
- Isolde's book is a joint of its own (`item_l`) that lies in her hand or floats. In normal attacks it hovers beside her and takes no part in the swings: the owner asked for that.
- Ember's hammer is a furnace (`furnace_hammer` in `tools/figures/kit/parts/hammers.py`). It strikes with one side only, so unlike a sword it must not be turned over (`edges=1`, and no `even_weapon` in her scene). Its fire and the tips of her hair shine in their own colour, not the emblem's. `heat` in `figure.gdshader` says how strongly: a show asks for it with `ActorVisual.burn`, and for an expression with `pull_face`.
- The settings of Ember's skirt in `scenes/figures/ember.tscn` were measured, not chosen by eye, and differ from those of Isolde's dress. After changing one run `test_a_skirt_rests_on_bent_legs`, which measures how far the cloth jumps.
- Oma's shield is strapped to her forearm: `left_aim` says where its top points, `elbow_l` turns its face, and `strap` lays it along the arm after everything that moves the arm. Moves that strike with it say `left_blows=True`, and their traces are read from the shield.
- A sword with two edges looks the same after half a turn. Whatever turns or blends one has to go the short way (`JointPose`, `figure.py roll`), or it spins.
- The trace of a blow is drawn from a `Sweep`, the weapon's own path at the beat, which `SweepFinder` reads from the clip. Never choose its direction by hand. A weapon is swung along its X axis: edges and hammer faces lie there.
- The weapon turns the short way between two poses. If they are nearly opposite, add a pose in between, or it passes under the arm instead of over the head.
- In tests, read joints with `RigReader`. `get_bone_global_pose` repeats its first answer for the rest of the frame.
- A staged ultimate is a `BurstDefinition` in `data/bursts`: the camera's shots (`CameraScene`) and a scene from `scenes/bursts` whose root is a `BurstShow`. `BurstDirector` puts both on, and everything follows the ability's own time. An ability with one gets no ordinary flourish.
- A staged ultimate can have several blows. The show gets their times from `BurstPerformance.blows()`, and `strike` is the last one. What starts where a weapon strikes takes `forward_offset` from the hit.
- Fire behind a swung weapon in a staged ultimate is a `SwingTrail`, a `Trail3D` that is moved several times in one picture, so that its arc stays round at a low frame rate. It has no width along its own upright axis, so it is held like the weapon. Trails of particles do not work in Compatibility: never use them.
- Rusk's ultimate calls a `HuntingPack` (`src/combat/pack`, `data/packs`), which stays in the fight. `Quarry` picks whom it hunts, `PackFormation` says where each one belongs, `PackHunter` when it leaps and bites, and `PackAnimal` moves. They are not combatants: nobody can hurt them, and foes ignore them. What they do is `HitReport.Kind.PACK`, so it neither freezes the world nor leads the pack to another foe. The wolves in her scene are those same ones: the show (`FeedingTimeShow`) only adds the dusk and her face. Their looks (`src/visuals/pack`) have no skeleton: `shadow_wolf.gdshader` moves the legs, and turns whoever comes close to the lens into smoke. Their eyes are yellow because `blood_dusk.gdshader` lets only yellow through.
- Wren's ultimate lifts him in the clip (`away`), not in the world: his actor stays on the ground, so hits, shadows and foes behave as if he stood there, and shots that follow him are anchored to a joint. `Whirlwind` is placed by `vortex.gdshaderinc` alone. What passes between its rider and the camera, or close to the lens, turns thin. `ActorVisual.ride_wind` opens a cape that has a `WingSpread` and lets cloth stream upwards. `SkySweep` clears the clouds of the court through the global `sky_sweep`.
- A hit that `gathers` drags foes toward the attacker instead of throwing them away.
- `CameraView.blended` goes around the performer the short way. Between two low places on opposite sides that way leads through the ground, so let a shot travel along the side instead.
- A constant of the type `Array[PackedFloat32Array]` written with plain brackets prints well, but its parts have a wrong `size()`. Use `Array[Array]`.
- Cracks (`GroundSplit`) are flat paint, or channels one looks down into: `chasm` in `split.gdshader` is how far down their bottom lies, in metres. Verity's stay flat (0): the owner approved them so.
- Shots are measured from the performer: right, up and back, in metres, from the feet or from a joint (`ActorVisual.joint`). They follow each other without a gap, and end when the ability can be cancelled. The owner wants few cuts: move the camera through a shot, join shots with `blend`, and let the last one end near the player's own view, so that it glides back. Where there is no room, `ShotFramer` plays a shot from the other side or leaves it out.
- After changing when things happen in the move of a staged ultimate, change its shots and jolts (`data/bursts`), the moments of its show (exports in `scenes/bursts`) and its sounds (`data/sounds/bursts`) as well. `test_bursts` compares some of it.
- A shader laid over the whole picture (`assets/shaders/screen`) extends `PictureWash` and belongs in `EffectSamples.overlays`. It cannot read depth. A `GroundWash` (`Nightfall`, `BloodDusk`) tells its shader along which line each point is seen (`line_of_sight.gdshaderinc`), and that finds the ground by itself. Effects under a dark one turn dark too, so few of them are worth throwing.
- Bursts never stop time, and nothing in them may look as if they did: the owner asked for that. What has to last longer keeps its speed (`OneShotEffect.flowing`) or comes in several waves.
- `FigureMask` tells such a shader where a figure is, so that it can leave the figure as it is.
- What takes the interface out of the picture (`SceneCurtain`) only makes it clear. Hidden touch controls let go of the fingers on them.
- Loose cloth and hair is a `SwaySheet` that a `SwaySimulator` swings, for figures (`SwayPlan`) and scenery (`Banner`) alike. On sculpted figures it is chains of joints named `title_column_row`, with a `SwayFabric` for each title (`SculptedSway`), or with a `DrapeFabric` in the figure's scene (`SculptedDrape`) where columns have to hold together, as in a long skirt or hair to the waist. That treats the joints as a net of points (`Weave`, in `src/visuals/drape`), kept out of the body by `DrapeLayer`s. Layers over each other need different `thickness`, or they poke through. A cape is held by the bars of `SculptedSway`, which lie across the back: past a narrow capsule it would slip to the front. Oma turns too fast for that, so her cape is a net as well (skirt, cape, mantle, braid, each `over` the one before). So are Rusk's pelt and Wren's cape and scarf, which chains crumpled or threw over their heads. `carried` says how much of a dash takes the cloth along at once, `drag` how far it trails behind a runner.
- Oma's braid may bend only so far at each joint (`DrapeFabric.most_bent`) and lies on her hood (`hood`): the owner disliked one that floated and folded at a right angle. `test_a_braid_hangs_down_and_bends_softly` measures it.
- Most of the time that cloth takes goes into asking `DrapeLayer`s for a way out. A new kind of layer gives an `edge`, beyond which nobody has to ask.
- A shape that takes long to build goes through `ReadyMade.take(title, build)`. Exporting builds it once and packs it (`addons/ready_made`), and in the editor it is always built fresh. The title has to change whenever the shape can differ, and building must not depend on what was built before.
- The game starts in `scenes/loading.tscn`. Work that would stall the game is a `LoadingStep` from `Sandbox.preparations`. Reading files belongs before the first picture: later, every check for a missing file costs a browser much more, and Godot makes thousands. `web/loading.js` and `LoadingScreen` look the same and change together.
- Whatever is drawn for the first time stalls a browser while its shader compiles. A new effect needs its material in `EffectSamples`, and a test checks the shaders in `assets/shaders/effects`. Godot also drops the shader of a `ParticleProcessMaterial` or `StandardMaterial3D` with its last user, so what comes and goes during a fight keeps one in a static variable, as `ParticleBurst` does.
- What `QualityRelief` gives up during a fight must not need new shader programs in a browser. Shadow splits and shadow filters do, for every material at once, so only `shadow_limit` is lowered. A test lists the settings that were measured. `GraphicsDirector.rehearsal` draws every step once while loading, because switching multisampling off stalls some drivers too.
- Every material kind costs a browser about five shader programs at the start. Reuse a shader before adding one: `FigureMaterial.for_prop` paints small objects.
- Tarry's buildings and landmarks extend `Landmark` and are built by a `Masonry`, in `_raise`: `block` is solid, `trim` is only seen, `bar` is only solid, `leaf` and `tuft` grow on it. Small things go into `up_close`: they throw no shadow and are left out from afar. Their colours come from `TarryPaint`, whose alpha says what they are made of (`TarryStuff`). `Grain` lays the pattern along each piece, so nothing needs texture coordinates.
- Round sculpted stone with moss on it uses `WorldMaterial.sculpted`: with plain `stone` the moss breaks off where the pattern changes sides.
- What is built of stone anywhere goes through `Stonework`. Tarry's `Structure` adds its plants.
- What a `Masonry` builds is cut by `MeshCells` where it is wide and has many triangles, because a mesh is drawn whole, and once more for each shadow split. Each piece is a draw call, so small ones are not cut.
- Measurements that several parts of Tarry share are in `TownPlan` and `Hollow`. Routes in `tests/tarry_ways.gd` are walked by a test: after moving anything one can stand on, run `test_tarry`.
- The ground of the Commons is asked for its height in `CommonsRelief`, where things stand is said as across and out in a land (`CommonsPlan.spot`), and what grows there in `CommonsGrowth`. `HeightGrid` measures all of it once, and what is seen, what is solid and the grass read the same grid. Tiles with less detail keep their borders, or gaps would open between them.
- A land of the Commons is a `LandDefinition` in `data/commons`, with its camps. Its landmark is a `CommonsStonework` in `src/commons/landmarks`, and keeps groves and boulders away through `clearings` and grass through `bare`. After moving anything run `test_commons`, which walks the roads, passes and ledges.
- What a camp looks like is a `CampSite` (`TentCamp`, `BarricadeCamp`, `AssemblyCamp`, `GateCamp`, `DrillYard`, `ReadingCamp`, `CopyistCamp`, `HutCircle`, `FenceCamp`), which `CampSites` picks by the camp's `look`. What somebody does while nobody comes is a `pastime`: an ability without cues, or it would move the compass.
- Whom a camp minds is up to its `Watch`, if the camp has a `border`: guards only look at whoever stays on the court's side of it. `CampSite.show_alarmed` hears when that changes.
- A camp that is `in_line` fights in a `Formation`: whoever `leads` takes the line toward the foe, and everybody in their place is warded. A `Ward` belongs to a `Combatant` and knows only a direction, `HitResolver` asks it. (A `Shelter` is something else: what a Homestead gives to those near it.) A `pastime_beat` makes all of a camp do their pastime in step.
- A camp that is `by_ear` notices only what `Loudness` says can be heard. While its people are at their pastime they are `engrossed`, and the first blow breaks their balance.
- Members of a camp that are `hollow` are copies of the one who is not, and a `Masquerade` runs them: any blow of the team undoes one (`HitResolver.went_through`, as with `Doubles`), and the camp counts as cleared without them. Whatever is shown about an enemy must be the same for all of them. The one difference is the page that `PaperVfx` lets a false one lose.
- A member of a camp that `keeps_kin` holds up the others through a `Kinship`: each has a `KinThread`, which covers them from all sides (`Ward.surround`) until somebody cuts it. Such a member `stays` where it lives.
- A camp that `keeps_behind` its border never crosses it (`Watch.forbids`), neither on foot nor in a lunge (`ActorMotor.off_limits`). With a `duck` its people have a `Cover`: blows from the other side only `warn` the watch.
- A camp that `travels` is a `Caravan`: wagons on the `RingRoad`, each with a `WagonCrew`. Its people live at a `berth`, a node on their wagon, which `Inhabitant.at` and `Territory.home` follow. Keep the ring road clear, also 3.3 metres outside of its middle, where wagons pass each other. A test looks for what stands there.
- What moves and can be stood on is an `AnimatableBody3D`. Whoever climbs one is hauled up along with it (`Ground.moving_under`).
- A gust that carries is a `GustLane` from one place to another, and `WindRider` lets it take whoever is in the air. It sets `drift` and `lift` of the `ActorMotor`, and clears them on landing.
- Ribbons and strokes of air are a `StripMesh`, worked out in scripts in every picture. That costs a phone time: give it few steps, and ask `is_due` first.
- A `Refuge` is a place where the team recovers. It asks the battle for a `Truce`, in which `DamageDealer` and `HitResolver` let nobody be hurt.
- A camp that `is_apart` belongs to no emblem's cause: it does not count for freeing its land and hears no drums. With the `look` `NONE` it puts nothing up, because a landmark such as `Den` stands there. A test compares where the two are.
- What an enemy does all the time while it is calm, such as following somebody or circling, is a `Habit` (`src/actors/habits`), which makes a `Duty` that does nothing once it fights. `EnemyBrain.provoke` ends the peace. What it does now and then is a `pastime`, and whoever strolls does it anywhere within its `roam`.
- A camp that `stands_together` has a `Watch` without a border: whoever has one of them against them has all. With `notice` at 0 they mind only blows.
- `CampWarden.LIMIT` counts everybody, also those apart. Two camps of one land with more than that between them need about 50 metres, or the second one comes out in pieces. A test walks from the barricade to the Rabble.
- Heirs who are calm have a `Quarrel`. Its blows are a `challenge` (`ClaimDefinition`) with only a sign and no hit, so nobody is hurt.
- A `Strikable` also takes what goes off beside it, with the hit meant for the side of whoever caused it.
- Whoever has a `SleepDefinition` sleeps until `LightSleep` wakes them. What they do in their sleep are abilities (`stir`, `rise`, `lie_down`), so their moves and sounds work like all others. `Combatant.asleep` tells figures and sounds.
- The ground gives way to the Drinking Pool in `PoolBed`, which also says how deep the water is. Whatever has to lie exactly on the ground, such as water and prints, asks `HeightGrid.surface` and not `CommonsRelief.height`, which differs between the grid's corners.
- A way that somebody goes is a `Trail` in the land's `trails`. It lays the prints, wears down the grass and keeps trees and boulders away. A test looks for trails that lead up a cliff.
- `characters/drinking.py` holds what the drinking moves of the team have in common. When the water does them good is `Drinking.GULP`, which has to fit those moves.
- A grove that belongs to a place, such as the trees at the long table, is in the land's `groves`. The others find their places around those.
- `FieldOfView` tells whether something is in the player's picture. `ClosedEye.wants_open` holds the whole rule of its lid. What is painted on a curved wall goes through `VaultPaint`, with clear alpha, or moss grows on it.
- What answers to blows without being a fighter is a `Strikable`, or a `Breakable` if it gives way. A place hands them the battle in `host`, and `CommonsSounds` lets them be heard.
- Whatever is to come of a freed land listens to `Commons.liberation`. Hints between lands are seen, never explained: see `docs/DESIGN.md`.
- Words painted in the world are `BrushWriting`. `TextMesh` cannot build the game's fonts, whose outlines overlap.
- Enemies that are far away still cost time in every picture. In a large place they sleep: `Place.called_up` and `sent_home` ask the sandbox to bring them and take them away, as `CampWarden` does.
- What a place shows only further on needs its shaders during loading too. The leaves' shadow had none until trees stood around the court of the Commons. Count `linkProgram` while walking after adding a new kind of thing.
- A tint that multiplies a material's colour goes through `tinting()`, or it is stronger in Compatibility.
- `LittleTarry` copies parts of Tarry by the names of their nodes. A new landmark near the town belongs in its list, one in the hills does not.
- Grass in Tarry and the Commons stands around the camera (`Pasture`) and is told by a `PastureGround` how the land lies and what grows there. In Tarry that comes from `TarryGrowth`. Mark new floors there, and a test looks for grass that comes through one.
- `Wind.hold` stops the air in the middle of a gust, for a whole place (`StillAir`).
- Many copies of one mesh go through `Crowd`, which always stores a colour: Compatibility reads one from every `MultiMesh`, and finds garbage where there is none.
- A `MultiMesh` is drawn whole if any of it is in view. The court's grass is therefore planted in beds (`Meadow`), and those further away show plain tufts.
- Anisotropic filtering is costly on floors. Only fine patterns get it, broad ones read `broad_noise` (`WorldMaterial.ground_of`).
- Grass takes no ambient occlusion and casts no shadow. In Forward+ that needs `ALPHA`, so it is drawn among see-through things, and `WorldMaterial.grass()` puts it before them.
- Everything the air moves asks the same breeze: `Wind` in scripts, `wind.gdshaderinc` in shaders. Keep their formulas equal.
- What goes on during a freeze (`BattleClock.freeze`), such as camera shake, measures time with a `Stopwatch`. `delta / Engine.time_scale` is wrong on the frame a freeze begins.
- Emblem colours are never baked into figure meshes. Tinted parts hold a brightness and the shader applies the tint, so a mesh is built once per look.
- Shaders that should react to the ruler read the globals `regime_color` and `regime_strength`, set by `RegimeMood`.
- Figures throw the shadow of a simpler copy (`ShadowShape`), and faces throw none. Whatever takes long about a kind of body goes in `ActorVisual.prepare`, which `Cast.prepare` calls while loading.
- Skin takes no shadows from its own figure, because they cut faces to pieces, and light falls on it from the side. A `SunProbe` tells it whether the sun reaches the figure, so the sun of every place is in the group `sun`.
- Light and shade come from `toon()` in `assets/shaders/toon.gdshaderinc`. The arena is bright, so effects need saturated colour and a dark edge, not white glow.
- Relief on stone, bark and turf comes from `surface.gdshaderinc` and the repainted scans in `assets/textures/surfaces`. It stays subtle, and shows only where `surface_detail` is on. Patterns on things that float follow the thing, not the world, or they slide.
- A texture used in the world needs `mipmaps/generate=true` in its `.import` file. Headless imports leave it off, and the surface then flickers.
- A new graphics setting is a property of `GraphicsQuality`, a line in `GraphicsCatalog`, a value in each `data/graphics/*.tres`, and whoever draws it reading the quality it is handed. `GraphicsDirector` does the handing. Mark a choice that needs Forward+ as `advanced`.
- The renderers add light differently, so `Atmosphere` holds separate values for each, and shaders can ask `CURRENT_RENDERER`. Look at both after changing light or surfaces.
- Compatibility takes `ALBEDO`, `EMISSION` and `source_color` uniforms for sRGB, Forward+ for linear. In figure shaders `chosen()` and `deepened()` from `figure/paint.gdshaderinc` make up for it. Without them Forward+ shows pale skin.
- In `light()`, `return` is not allowed. A uniform must not share a name with a local of `toon.gdshaderinc`, or Forward+ fails to compile it.
- A packed array, such as `PackedVector2Array`, that a script exports falls back to its default in exported builds if a `.tres` in `data` sets it, while every test passes. Use `Array[Vector2]`, as `Trail` does.
- The web engine lacks some classes, such as `RenderingDevice`. Naming one in a script breaks the web build while every test passes.
- A shader parameter that a tween animates needs a value set first, or the tween fails.
- Never use `relative` of a touch drag: on the web it is wrong while several fingers are down. A control that follows a finger holds a `TouchGrip`.
- The menu's team page is made of pieces that know nothing of each other: `TeamPlan` (rules, no nodes), `TeamWheel`, `ReactionCard`, `MemberPlate`, `TeamStrip` and, in the world, `Lineup`. `TeamPage` holds the plan, and a `TeamLayout` arranges the pieces: `RoomyTeamLayout`, or `CompactTeamLayout` on small screens. Sizes on the wheel come from `WheelMeasures`, and a test checks both sets for names that cover something.
- The faces on the wheel are pictures. After changing how a character looks, set the face's place in `tools/portraits.gd`, run it with their id, look at the picture, and look at the team page too: weapons must not hide a face there (`CharacterDefinition.turn`).
- `UiRoom.is_tight` decides between the ordinary and the small layout, by room and never by device. What can be pressed on a small screen is at least 62 units wide and high, which is 44 pixels of a phone (`test_small_screen`).
- Godot 4.8 binds no controller button to `ui_accept` and `ui_cancel`. `project.godot` adds A and B.
- The training panel must never take the focus, or the stick would steer it instead of the fighter.
- Widgets belong in a `SafeFrame`, which keeps clear of notches. Only what should reach the screen's edges or is placed by world position stays outside of it.
- A widget that paints itself asks a `Repainter` in `_process`, with everything its painting depends on, instead of painting in every picture. Only what moves all the time calls `queue_redraw` there.
- A sound effect is a `SoundCue` in `data/sounds`, played by a listener in `src/audio/effects` through `WorldSounds` (at a place) or `PlainSounds` (without one). Combat, figures and widgets never play sounds. What a creature lets out of its throat is a `CreatureVoice` in `data/sounds/voices`, timed by its abilities. Its loudness is set in the cue: `tools/audio/sounds.py` brings all recordings to one level.
- Every recording needs a free licence that allows it in a public repository, a file in `data/credits`, and a line in the README. A test compares the two.
- Browsers play sounds as samples, so bus effects and `AudioStreamRandomizer` do nothing there, and a stream takes 350 KB of memory for each second. Keep music loops at about 150 seconds. A new stream has to be found by `SoundStage.all_streams`, or its first use stalls the game.
- Loops are import settings: `loop` and `loop_offset` in the `.import` file. `sounds.py` prints the offset for the battle track.
- `web/` holds what makes the page an installable app. The build copies it next to the export. There is no service worker on purpose: it would keep serving old versions.
- After changing the interface or input, check an exported build in a browser, not just the tests.
