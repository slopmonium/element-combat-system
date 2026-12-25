# Design

Third-person action RPG combat where the "elements" are ideologies. This records what was decided and why, so later work can extend it without re-deciding it.

## The wheel

Six emblems in a circle. Position is meaning: the distance between two emblems decides how they react.

| # | Emblem | Stands for | Opposite |
|---|--------|------------|----------|
| 0 | Crown  | authority, law, hierarchy     | Torch |
| 1 | Cradle | family, shelter, loyalty      | Swift |
| 2 | Fang   | instinct, predation, the wild | Veil  |
| 3 | Torch  | revolt, chaos, upheaval       | Crown |
| 4 | Swift  | freedom, motion, restlessness | Cradle|
| 5 | Veil   | secrets, study, the occult    | Fang  |

## Layer 1: marks and reactions

Some attacks leave their emblem's **mark** on the victim. A different emblem landing on a marked victim causes a **reaction**. Both marks are consumed, and for a moment the victim cannot be marked again.

| Distance | Family | What it does |
|---|---|---|
| 1, neighbours | **Accord**  | helps the attacker's side, plus a small damaging pulse |
| 2             | **Tension** | controls or weakens the victim |
| 3, opposites  | **Schism**  | heavy damage |

| Accord | | Tension | | Schism | |
|---|---|---|---|---|---|
| Crown + Cradle | Covenant: shield | Crown + Fang | Taming: fights for you | Crown + Torch | Revolution: one huge hit, victim then takes more damage |
| Cradle + Fang | Pack: hits are echoed | Cradle + Torch | Feud: damage shared with allies | Cradle + Swift | Estrangement: expanding ring |
| Fang + Torch | Frenzy: attack speed | Fang + Swift | Stampede: dragged together, slowed | Fang + Veil | Madness: flurry of ruptures |
| Torch + Swift | Plunder: steal energy | Torch + Veil | Heresy: burns, spreads | | |
| Swift + Veil | Pilgrimage: cooldowns cut | Swift + Crown | Exile: hurled away, dazed | | |
| Veil + Crown | Doctrine: damage up | Veil + Cradle | Lullaby: sleeps, next hit is huge | | |

Rules:
- **Symmetric.** Enemies mark you and react on you with the same code. Tension has a milder version for players that never removes control completely.
- Marking an enemy with the emblem it already holds is allowed and does nothing special.
- How often a character marks is part of its kit (see Roster).

## Layer 2: the compass

A marker moves inside the wheel. Each reaction pushes it toward the emblem that **triggered** the reaction (the second one), by the same amount whichever family it was. So opposites cancel, and neighbours help each other. The marker drifts back to the centre.

Far enough out, that emblem **rules**. Followers of the ruler get its law in full, neighbours get half, two apart get nothing, and the opposite deals 20% less damage. This applies to characters and enemies alike.

| Ruler | Law |
|---|---|
| Crown  | consecutive hits on one target do more and more damage |
| Cradle | part of the damage you deal becomes a shield |
| Fang   | more damage to wounded targets; defeats heal you |
| Torch  | faster attacks, but you take more damage |
| Swift  | faster movement; the first hit after a dodge or swap is stronger |
| Veil   | skills recharge faster, more energy |

Enemies contest the compass by reacting on you, and by **rallying**: a visible chant that pushes the compass toward their emblem unless it is interrupted. Rallying exists because a group that shares one emblem could never react, and so could never fight for the arena.

### Regime change

If your side contributed most of the push, a change of ruler pays out by distance from the previous ruler. Enemy-caused changes pay nothing.

| Change | From | Payoff |
|---|---|---|
| Founding   | nobody    | small shockwave |
| Succession | neighbour | team heal and energy |
| Coup       | two apart | every enemy staggered |
| Revolt     | opposite  | chain attack by all three characters |

To reach the opposite the marker has to cross the centre, where nobody rules. A fallen ruler is therefore remembered for a while (the *interregnum*), and the distance is measured from it.

## Roster

One character per emblem, team of three.

| Emblem | Character | Weapon | How it marks |
|---|---|---|---|
| Crown  | Verity, the Magistrate | greatsword | skill: a banner that keeps marking (stays after swapping) |
| Cradle | Oma, the Warden | shield | skill: a dome that heals and marks |
| Fang   | Rusk, the Hunter | claws | every hit |
| Torch  | Ember, the Agitator | hammer | heavy trigger: charged attack and skill |
| Swift  | Wren, the Courier | spear | charged attack; skill leaves a trail |
| Veil   | Isolde, the Archivist | tome | skill: orbiting pages follow whoever is on the field |

Every kit: basic combo, charged attack (hold), skill, ultimate, dodge, jump, and **parry swap** (swap as an attack flashes gold).

Enemies: grunt (melee), caster (ranged), heavy (slow and parryable), hound (small and fast: it circles slowly, bites up close and pounces from afar, and calls its emblem with a howl), behemoth (huge and slow). Any of them can hold any emblem.

The Behemoth has more to learn than the others. Its swipe and its tusk toss flash gold and can be parried. The other two attacks flash red, show on the ground what they are about to strike, and have to be dodged:

- **Breath:** it sweeps its emblem's power from its left to its right, which marks. Behind it one is safe.
- **Charge:** it paws the ground twice and runs through everyone in a straight line. It stops aiming just before it runs, and is open afterwards. If it runs into a wall, it is dazed.

The owner chose these two, and wanted the breath to do something different for each emblem:

| Emblem | Its breath also |
|---|---|
| Crown | leashes: no dodging for a moment |
| Cradle | shields the Behemoth and its companions nearby |
| Fang | leaves a wound that bleeds |
| Torch | leaves burning ground |
| Swift | slows down |
| Veil | clouds the mind: skills come back later and less energy is gained |

## Places

The game holds several places, chosen on the menu's Places page. A place knows its scenery, its creatures, where one arrives and what it wants to sound like. The game knows a place only by that, so a new one needs no change to it.

- **The Council Court** is where the ideologies are fought over, and the place to try things out.
- **The Commons** is a wide island to explore and fight in, with the court in its middle.
- **Not Yet** is the opposite of the court: a place to explore, with an atmosphere, a history and a rule of its own. The emblems play no part in it, so the compass stays away unless somebody fights.

### The Commons

An island 400 metres across: small enough to stay in memory as a whole, so nothing is loaded on the way.

- **Hills and ledges.** The court stands on a rise that is seen from everywhere. Ridges between the lands hide what lies behind them. Each has a pass, and ledges to climb onto its crest.
- **One world, six accents.** The light, the stone and the shaders are the same everywhere. Each emblem's land has its own leaves, tint of the grass and plants, and is to have ruins and one large landmark. A look is a file in `data/commons`.
- **The compass counts only in fights.** It is hidden while one explores, and every fight starts from its centre.
- **Camps stay cleared for the visit.** A cleared camp loses its fire and its banner. Once all camps of a land are cleared, the emblem over its landmark turns to gold. Everything is back when one returns to the island: there is no save file.
- **Freed lands are only kept track of.** `Liberation` knows which lands are held and which are free, and tells whoever listens. Nothing follows from it yet but the golden sign: the owner wants it to stay open for later.
- **Places hint at each other, and nothing explains it.** One can see a connection, but is never told of it. A stone king sits without a seat, and bits of him lie along the road from the court. The well at the wall of demands has no rope, and he was pulled down with ropes. Coins lead from the Crown's wagon to the barricade, in which the top of a throne is stuck. From the top of the throne one can look over the court to where he lies. New places add such links, and neither the game nor a report points them out.
- **A land is about as full as the Torch's Heath:** a landmark, two camps and one or two things to find, five to ten seconds of sprinting apart. Where two lands meet, something stands for the reaction of their emblems.
- **The camps differ in how one fights there.** The barricade can be broken, climbed or walked around. At the assembly a speaker keeps rallying for the Torch until somebody stops them.
- **Guards wait for the rule to be broken.** Those at the toll gate stand still and watch whoever stays on the court's side. They attack once somebody goes through the gate, goes around it or strikes first, then all of them at once, and they follow further than others do. The barrier opens then. The owner chose this for the first camp that does not attack on sight.
- **A line shelters itself.** While the foes of the drill yard stand side by side, blows from the front do a quarter of their damage and move nobody. One goes around them, or makes their leader stagger: then the line falls apart, everyone reels, and they fight alone for nine seconds until they line up again. The line turns slowly, so that there is time to get around it. Statuses and reactions work through it.
- **Readers hear, and do not see.** Whoever walks gets right up to the reading circle. Running, dodging, jumping and fighting are heard, and the first blow on somebody who still reads makes them reel.
- **Only one of the copyists is real.** They all look alike. A false one bursts into pages that fly at whoever struck it, and the others change places. Once the real one is struck, the false ones are gone, until the real one has lost half of their health and hides once more. A false one loses a page now and then, for whoever looks closely. Nothing else may give the real one away, such as a health bar.
- **The closed eye opens when nobody looks.** The lid goes up while it is out of the picture and shuts at a glance, so one gets in and out with the camera turned away. It never shuts on somebody in its way, nor between the camera and the one it follows. The game does not say so. The owner chose this, and that freeing the land changes nothing about it.
- **Being inside the Hearth Tree heals.** There is no button. Whoever stands in its hall recovers 8% of their health in a second, and so does everybody of the team who waits. Those who fell stay down. Nobody can hurt anyone there or right outside, and foes turn back at the roots. The owner chose this.
- **The circle holds each other up.** Threads run from the one in the middle to everybody else, and whoever has one takes a quarter of the damage from every side. Walking or striking through a thread cuts it for eight seconds. All of them are cut while the one in the middle reels, and for good once they fell. That one never leaves the middle.
- **Those at the fence never cross it.** Struck from outside they duck, so that blows from the front do little, and recover once nobody has struck them for three seconds. One gets in over the fence, around its ends or through the gate. Inside all of them fight, and they forget whoever goes back out.
- **The Swift's camp never stays.** Three wagons roll around the whole island on the ring road, once in about four minutes, so one can meet them anywhere. Attacked, they roll faster, and their people fight from the wagons and beside them. A broken wheel stops a wagon, and so does the fall of everybody who belongs to it. Whoever belongs to a wagon that stands gets off and fights on foot. The owner chose this, the route, and that other camps do not join in. If the team leaves, they mend the wheels and roll on.
- **Gusts carry you.** Ribbons on the Wind Masts rise before each gust. Whoever is in the air when it comes is borne across a gap that is too wide otherwise, and set down on the next platform. Whoever misses it lands in the sail below. The owner chose this over gusts that only push.
- **The Ribbon Run paints your time.** The best time of this visit stands on a board at the last poles. The owner wanted nothing else to come of it. Everybody in the team is fast enough if they sprint, and nobody is if they walk.
- **Something sleeps in the Den.** It is the Behemoth. Whoever walks can look around safely. Sprinting, landing and fighting close by make it stir, the third noise wakes it, and a touch or a blow does at once. Left alone it goes back to sleep. It belongs to nobody's cause, so the land is free without it, and nothing is gained by its fall. The owner chose all of this.
- **Traces only.** If it falls, its den stays empty for this visit. If the team has been there and left it in peace, fresh prints of it lie at the Drinking Pool once nobody is near, up to three times. The game explains neither.
- **One can wade and drink.** The pool is knee-deep. Whoever kneels at its edge and drinks gets back 12% of their own health, unless something keeps them from it. Tracks lead there from every side and can be followed.
- **The Leap gets harder with every stone.** The last jumps are for the fastest of the team.
- **Drums call the nearest camp,** but not the caravan. Whoever strikes them gets a fight at a place of their own choosing.
- **Camps sleep.** An enemy costs a phone time in every picture, however far away it is. So they come out when the team is within 60 metres and go home beyond 78, and at most eight are out at once. The caravan rolls on while its people sleep, and they make room for a camp that is nearer.
- **It may cost a phone about what Tarry does, or a little more,** which the owner measured to be near the limit of theirs. The first land leaves room for the others.
- **No threads.** The browser build stays single-threaded: threads need headers that GitHub Pages does not send.
- **Finished so far:** all of the ground, the Fang's Wilds with two camps, the bones of a beast, the Drinking Pool and the Den, the Torch's Heath with two camps, the toppled king, the wall of demands, the war drums and the lost tax wagon, the Crown Lands with the toll gate, the drill yard, the empty throne and the avenue of laws, the Veil's Hollow with the reading circle, the copyists, the closed eye and the aligned stones, the Cradle's Garden with the hearth tree, the closed circle, the watch at the fence and the long table, and the Swift's Downs with the caravan, the wind masts, the ribbon run and the leap. The Oath Arch, the Open Book, the Cairns and the Foundling stand on borders. That is everything that was drawn for the six lands.
- **Borrowed for now:** the court's calm track.

### Not Yet

A star was about to fall on the town of Tarry, and stopped in the air above its roofs. The crater below it is still being made.

- **The way through:** the valley is laid out along one line of sight. From the gate one sees the star over the main street, and every level hides the next. The town climbs down in three terraces to a square that has sunk into a bowl, behind which the ground stands up like a wave. From there the way goes up, over a scaffold and what hangs in the air, and spirals around the star.
- **Landmarks are visible from afar and from each other,** so that one always sees where one could go next. Each has something to look at, something to read or something to reach. Side ways end in a view, and a lift shortens the way back.
- **One rule:** things weigh less the nearer they are to the star, so jumps grow longer on the way up. Ledges can be climbed anywhere in the game.
- **Hints, not a story.** What happened is told by what stands around and by a few words that people left. Nothing explains it, and the parts are far from each other.
- **The secret** is something to understand rather than a lock with a key: what to use, how, and where. Everything needed can be known from the start, and nothing has to be collected.
- **A few wild creatures,** which guard their own corner and give up on whoever leaves it. They hold no emblem.
- **One palette:** violet shade, cream light, teal green, one orange star and one blue. `TarryPaint` holds it. A colour table, a little saturation and a vignette pull it together.
- **The air stands still.** Grass, leaves and smoke are held in the middle of a gust, and move only where someone passes.

The whole story and the solution are in [NOT_YET_SPOILERS.md](NOT_YET_SPOILERS.md), away from everything else on purpose.

## The menu

Four pages: Team, Places, Codex and Settings. What is only for trying things out is not among them, but in the training panel.

**The team page shows the decision, not a list.** Which three to take is a question of which reactions they cause, so everybody stands on the wheel in their emblem's place, and the team is a triangle on it. Its sides are the three reactions, drawn wider the farther apart the emblems are.

- One place is always chosen, and whoever is picked takes it. The team is never incomplete, so there is nothing to confirm. Undo takes back every step.
- Pointing at somebody tries them out: they step in, and the new reactions are marked.
- The team stands in the place where one is. A place says where (`gathering`).
- Changes count when the menu closes, and only if the team is another one. Opening the menu never heals.
- The team comes along to another place.
- There are no saved teams: six characters make only twenty.

**The training panel** lies over the fight, which goes on. It exists only in places that are for trying things out (`training`). With a mouse the cursor is free while it is open, so one cannot attack until it is closed or one clicks into the world. On a controller the directional pad works it, and everything else keeps fighting.

**What the interface goes by** are two separate questions. Which keys it names depends on the device used last (`DeviceMonitor`). How it is laid out depends on how much room there is (`UiScale` and the page's own size), never on what kind of device it is. A tablet therefore gets the same page as a computer.

**Where there is little height** (`UiRoom`: the ordinary layout would shrink below 85 %, as on a phone) the same pieces are arranged for two thumbs:

- The wheel takes the whole height on the right. Undo and Resume lie in the corners beside its top.
- A finger cannot point without pressing, so nobody is tried out: a tap swaps, the new reactions light up, and Undo takes it back.
- One strip explains whatever was touched last, the chosen member or a reaction, whose name on the wheel can be pressed.
- The training panel is a sheet over the left side. It covers the stick and part of the health bar, which the owner chose over moving them. The attack buttons stay free.
- Everything that can be pressed on these two is at least 44 pixels of the phone wide and high.

## Look

- **Setting:** a ruined council court on a floating island at golden hour, above a sea of clouds. The arena is bright so that the dark interface stands out. Whoever rules tints the sky, clouds and floor.
- **Characters:** anime proportions, about six and a half heads tall, with painted faces, cel shading and ink outlines. Enemies wear masks, so allies are the only human faces on the field. Beasts show theirs.
- **Interface:** [Arcane UI](https://github.com/slopmonium/arcane-ui). Gold marks one thing per view.

## Movement and impact

- Whoever moves against a wall in the air climbs onto it, if its edge is no more than a little above the head. Low steps are taken without stopping.
- Whoever falls out of the world comes back where they last stood firmly.

- Every blow has a wind-up, a fast strike and a held follow-through, each with its own silhouette. Weapons are held in two hands where they are heavy enough to need it.
- A blow that the player deals or takes freezes the world for a few frames: 0.045 s for a light one, 0.09 s for a heavy one, 0.13 s for the last. Light blows in quick succession freeze it only once, so a flurry keeps its pace.
- The camera is shoved the way a blow goes and then rumbles, more for heavy blows and most when the player is hit. It keeps moving during the freeze.
- Hair, capes, coats and banners are simulated and share one breeze with the grass and the trees. Heavy blows and reactions push the air.
- An ultimate's emblem appears over the head, so that it never hides the attack.

## Bursts

The ultimates of Verity, Isolde, Oma and Wren are staged as scenes of three and a half seconds. Ember's takes longer, and Rusk's is shorter.

- The fight goes on at full speed meanwhile, and whoever performs cannot be hurt until the end. A well-timed ultimate is therefore also a dodge.
- Verity's Verdict holds court: she plants her sword, pillars of light rise around her foes, and after a look into her eyes she leaps and falls together with a sword as tall as a house. While the light burns she gathers herself in one long rise.
- Isolde's Redaction strikes her foes from the record: the world turns to ink on paper, in which only she keeps her colours. She draws the quill from her hair and draws one stroke, bars cross out her foes in silence, and then she slams the book shut.
- Time never stops in them, unlike for other heavy blows. Weight comes from pauses in the motion, and from an impact that lasts.
- Each has a single hard cut. Otherwise the camera travels.
- The view is the player's again as soon as they can act. They look the same way as before, and cannot turn the view during the scene, because they would not see what they do.
- The interface fades out meanwhile. Only the numbers of the damage stay.
- Who does not want the camera to leave turns off "Burst camera" in the display settings. The effects stay.
- The one who performs does not turn after a target once it has begun, so that the blow lands where the scene shows it.

## Graphics

- **Two renderers.** The browser can only run Compatibility, so SDFGI and the like exist only in the Windows and Linux builds, which use Forward+. Browser players see Ultra greyed out, with a link to the download.
- **Subtle surfaces.** Relief and shine support the painted look and never replace it. The relief comes from scans, recoloured and simplified until they look brushed. Characters stay clean and cel-shaded, as in Genshin, so that they stand out.
- **Grass is lit like in anime games.** Its normals point up like the ground's, it casts no shadow, and ambient occlusion passes it by. Its roots still lie in the shadows of other things while its tips catch light, or bright blades would stand on dark ground.
- **Releases** are made from version tags only.

## Sound

- **Orchestral, two tracks.** Calm outside of fights, driving within them. The two are in related keys, so that they can cross over.
- **The battle track keeps its place**, as in Genshin. A fight that starts within 90 seconds of the last one goes on where the music stopped, a later one starts from the top. The calm track plays through, rests with only the wind to hear, and plays again.
- **A takeover has a flourish:** the battle track's own last chord over a gong, while the score steps back.
- **Warnings can be heard.** The gold flash rings high, the red one low, so a parry can be timed by ear.
- **Every emblem has its own sound,** and so does each kind of reaction.
- **Every place has its own calm track and its own wind,** except that the Commons share the court's until they get one, and may ask for silence. Fights sound the same everywhere.
- **Free licences only,** and every author is named in the menu's Credits and in the README, including those who do not ask for it.

## Loading

- **Shapes are packed ready-made.** Figures, ruins, islands, trees, banners and the meadow are built by code. An export does that once and packs the results, about twelve megabytes. In the editor they are built on the spot, so they are never out of date. Animations stay code: a pose costs almost nothing to work out.
- **Two bars that look like one.** The web page's bar covers the download, up to 40 %, and creeps on while the engine starts. The game takes over from there with the same picture, and moves on as shaders and sounds become ready.
- **Shaders are prepared behind the loading screen.** Travelling to another place goes through the same screen. The world is shown one kind of surface at a time, and every effect a fight can show is drawn once, too small to see. Without this the first slash, projectile and field each stopped a browser for a moment.
- **The official engine stays.** Godot's browser renderer compiles four or five versions of every shader and uses one or two, which is most of what is left of the wait. Only an engine built for this game could skip them, and that was not worth maintaining.

## Statues from Blender

- **Whatever is sculpted has one smooth skin:** the clasped hands, the fallen king, the beast's bones, and what future lands get. The owner found hands made of tubes too much like stacked rocks. Boulders and broken masonry stay rough.
- **They are described, not modelled by hand,** as volumes that melt into each other (`tools/statues`). A hand is made of bones and flesh, so the same description closes around another hand, an armrest or nothing.
- **Shade lies in their creases** as part of the model, because a phone draws no ambient occlusion.

## Characters from Blender

- **All characters come from Blender,** the team and the enemies.
- **The Blender file is the source.** Scripts only start it. Moves are carried over from the code to get a character running, and then every one gets key poses of its own.
- **A body is one skin.** Neck, trunk, arms, hands and legs are one mesh without seams, for every character, and clothes are put on top. The owner asked for that after shoulders made of balls looked dislocated.
- **Joints in Blender, live in the game.** Capes, skirts and hair are not animated. They swing with the wind and the body, as before.
- **Light on faces is drawn, not simulated.** Skin is lit in one clean shape, as in the games this one looks up to: no shadows from bangs or shoulders, and it falls from the side. This goes for all characters. Hair catches the light as one round shape instead of lock by lock, and ink lines are fine, more so around skin and hair.
- **Verity keeps her darker skin.** Of three looks side by side, the owner took the middle one: a head a little smaller, a nose and lips that show from the side, smaller shoulder plates and lighter hair, but not its paler skin. Larger eyes and calmer metal were not chosen.
- **Enemies are light and bold:** at most 1,500 triangles each, a sixth of before, because eight of them are on screen at once and mostly far away. They keep their roles and what they hold, but hoods, masks, horns and weapons are larger, so that each is known by its outline. Up close they look angular, which was accepted. Their limbs are separate from the trunk, unlike other bodies, because one skin takes more triangles than that. Caps, plates and skirts cover the joints. Their moves are those they had, so blows land at the same moments.
- **The Hound is a beast, not a costume:** on the owner's wish it has no crest, no skull and no mask, a long body, and a head of the same colour as the rest. Only its eyes and the tips of its mane and tail have the emblem's colour. It moves on four legs, with key poses of its own.
- **The Behemoth is built like the Hound, but like a boar and a bear at once:** two and a half metres tall, with tusks, a mane like slate and forelegs heavier than its hind legs. Everything it does begins slowly, so that one can see it coming.
- **Isolde was redesigned more boldly:** a full, soft dress with a white hem, a short mantle, hair to the waist, a key at her hip, a quill in her hair. She reads while she walks and glides when she dodges.
- **Her book hovers beside her in normal attacks.** It swung along with her blows at first, which drew the eye away from her. Now her body does the work and the book only turns its pages.
- **Ember is a smith of barricades.** She was redesigned more boldly too: a split leather apron, one large shoulder guard, and hair with tips like embers. Her body is one piece like the others', solid and curvy, with a wider waist.
- **Her hammer is a furnace,** with fire behind the grates of its head. It is too heavy to be steered: she sets it going and goes where it goes, and each blow feeds the next.
- **The hammer leads in Ember's great blow.** It hits the ground first, with her arms stretched, and she lands a few frames after it. The owner asked for that, because it gives the blow more weight. Verity's charged attack does the same since then.
- **Ember's ultimate is a forge.** She plants the hammer, kicks its furnace open and grins. The camera rests on the hammer, whips up to her face, stays there for a moment and swings out to her side with the first blow, without a cut. Three blows follow, each larger than the one before: one from overhead, one swung all the way around, and one for which she leans back until the hammer hangs down behind her. The owner set the pace: a second and a half for the furnace and the grin, and the longest wind-up for the last blow. The hammer glows hotter with each, and leaves a trail of fire along its whole arc, which the owner asked for. The court cracks open where it strikes, molten metal rises in the cracks, and after the third blow fire bursts out of them from the middle outwards. The fire and the melt are looks only and hurt nobody: the three blows do. It is the same in every place.
- **Oma is a young warden with white hair.** She is dressed as a shepherd: a hooded mantle, a long cape and a wide skirt. She carries a tall warden's shield, strapped to her forearm, and a house lantern that strikes like a mace. Her fringe falls to one side and lies close to her face, and a braid rests on her hood. Her blows are short and hard, with a stamp and a pause, because the owner found slower ones floaty.
- **Oma's ultimate is a call home.** Night falls over the court until only her lantern shines. She holds it to her face, closes her eyes and breathes life into the flame. Then she leaps and drives the shield into the ground with both arms, and the light rolls out over the ground in waves that bring back the day.
- **Rusk is a tall, lanky woman in a wolf's pelt,** a predator who takes her time. The pelt covers her shoulders and back, and its head is a hood. Her arms are bare but for wraps, her trousers torn. She wears leather gauntlets with three long curved claws of bone each, which leave her fingers free, so that she can go on all fours. Her hair is a long, shaggy, rust red mane. She strolls with hanging arms, runs low on two legs, and dodges and pounces on all fours. Her first run was on all fours as well, and the owner loved it, but it did not blend with her walk: it is kept in her files as `run_on_all_fours`, and nothing plays it at the moment.
- **Rusk's ultimate calls a pack that stays.** She drops onto all fours, sits back and howls, and the light sinks to a blood-red dusk that rolls over the ground and climbs the sky. Five wolves of pure black shadow with glowing yellow eyes leap out of her pelt and circle her. She rises among them and points at the enemy, and the day comes back. The howl only staggers. The wolves do the damage afterwards: for 15 seconds they hunt whoever the team hit last, and a heavy blow makes all of them pounce on its victim at once. Every bite leaves her mark, as her own hits do (the owner asked for that), so whoever takes over sets off reactions with nearly every mark of their own. They stay when she is swapped out, and run beside whoever takes over. The owner chose this over a first version in which the wolves attacked only during the scene.
- **Wren is a cheerful young man who rides the wind.** He wears a short jacket, a very long scarf and a cape split into two tails like wings, which stream behind every dash. His hair is short, sandy blond and windswept, with goggles pushed up into it. His spear is slim, with a leaf blade, two small wings as a guard and a ribbon tied below it.
- **Wren's ultimate is a ride on a storm.** He crouches low while the wind gathers around him, and leaps with all his strength, spear first. His cape opens like a pair of wings, and he rides the whirlwind up, while it drags foes toward its middle and strikes them three times. The camera stays on the ground with them and looks up: a small winged shape glides in front of the sun, folds its wings, falls head first and suddenly is there, spear first. The storm bursts outwards and sweeps the clouds from the sky. He stands up and shrugs. The golden hour stays as it is: the owner wanted no change of light, only wind, petals and leaves.
- **Modelled faces** instead of painted ones, for all of them.
- **Weight over speed for Verity's skill.** She plants her sword with a hop and a plunge, leans on it, strains and stumbles back as it comes free. That takes 1.7 seconds, but one can walk, dodge or strike after 0.6.

## Decided for later

- **Voices** for the characters.
- **Breakable beliefs** for bosses and tougher enemies: the emblem works as a shield, its opposite cracks it fastest, its neighbours barely work, and breaking it staggers.
- Waves or runs, after the sandbox.
