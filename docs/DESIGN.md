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

Enemies: grunt (melee), caster (ranged), heavy (slow and parryable), hound (small and fast: it circles slowly, bites up close and pounces from afar, and calls its emblem with a howl), behemoth (huge and slow). Any of these can hold any emblem. Others belong to one, see below.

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

### Enemies of one emblem

There are six more enemies, one for each emblem, which never hold another. Emblems that are opposite have enemies that are opposites. The owner approved all six, and they were made in this order. The numbers are those of the plan, and the data has what became of them. After simulated fights the owner had all six given 1.6 times the health, 2.5 times the poise and 1.4 times the power, because even somebody who never defended won without a loss. Poise matters most: health alone only makes the same fight longer. The older enemies were left as they were.

| Threat | Enemy | Emblem | Size | Health | What it is about |
|---|---|---|---|---|---|
| 1 | Rabble    | Torch  | 0.9 m, four to six at once | 350 | a mob without a leader: they throw fire and are bold together, but the last one runs. A defeated one explodes and hurts other enemies too |
| 3 | Stalker   | Fang   | a lean cat, 1.5 m at the shoulder | 2,800 | hunts in the open, harder the more its prey is hurt. It bleeds its prey, leaps away when pressed, and grows fiercer when wounded |
| 4 | Homestead | Cradle | a tortoise with a dark pink crystal on its back, 3.2 m | 6,500 | shelters every enemy near it, hides in its shell, and gets angry when a companion falls |
| 3 | Rumour    | Veil   | 2 m, floating | 1,700 | splits into three. Only the true one throws a shadow, and hitting a false one clouds the mind |
| 2 | Harrier   | Swift  | a bird, 2 m from wing to wing | 800 | never lands. It dives along a line shown on the ground, and crashes if it misses or is parried |
| 5 | Heirs     | Crown  | three knights of 2 m, 2.6 m with the crown | 2,800 each | a fight over one crown, see below |

**The Rabble** is done, all numbers in `data/enemies/rabble.tres`. Five come at once.

- **Firebomb:** a jug in a high arc. The ground it will hit is marked while it flies, so walking on is enough. It leaves a small fire.
- **Swat:** a weak blow with the jug for whoever stands close. It flashes gold and can be parried.
- **Jeering** is their rally for Torch.
- **The last one runs.** It holds out for half a second without company, runs for a few seconds, then crouches with its hands over its head and is an easy target. After that it runs again, or fights if others have come.
- **The keg:** a defeated one is thrown further than others are, and goes off a second later where it lies. It hurts its own side almost three times as much as the player, so where one falls is worth a thought: two kegs are enough for a third Rabble. The choice is the player's, and nobody has to use it.

**The Stalker** is done, all numbers in `data/enemies/stalker.tres`. It circles in plain sight at a walk and then is suddenly there.

- **Rake:** one paw and then the other. The second leaves a wound that bleeds. Before the first one it can be parried.
- **Maul:** it rises with an open jaw and bites. Up to 70 % harder the more its prey is hurt. It can be parried.
- **Pounce:** up to seven metres. It sinks to the ground while its lane is marked, and stops aiming shortly before it leaps, so a step aside is enough. It can be parried in the air.
- **It hunts whoever is hurt.** The less health its prey has left, the sooner it comes again, at most a little more than twice as soon. Swapping to a companion who is well calms it down: that is the choice it offers.
- **It leaps away** backwards when it takes four blows in about two seconds, which it can do every eight seconds. Mostly a pounce follows.
- **It rages** once it has lost half of its health: a roar with a bar above it, then thirteen seconds of greater strength and speed in which its stripes shine. Breaking its poise during the roar spares one the rage, until it tries again.

**The Homestead** is done, all numbers in `data/enemies/homestead.tres`. It is slow and hardly ever alone, and every one of its habits asks the player whom to go for.

- **Its shelter:** companions within eight metres are hurt half as much. The ground shows how far it reaches, and a strand of light leads from the crystal to each who is sheltered. Luring them away ends it, and so does breaking the tortoise's poise. Two Homesteads do not shelter each other, or they would never fall.
- **It loses its temper** when a companion falls near it: a bellow with a bar above it, then twelve seconds in which its crystal shines, and it hits harder and trots. It forgets to shelter the others meanwhile. So whoever wants the shelter gone can slay a companion first, and has an angry tortoise to deal with. Breaking its poise during the bellow spares one that.
- **It hides in its shell** when it takes seven blows in three seconds. Blows then do less than a third of their damage, but its poise still breaks as ever, which opens the shell for a long while. After four seconds it bursts out and throws back whoever stands near. The ground is marked all that time, so one can also just leave, or see to the others.
- **Snap:** its neck shoots out of the shell. It can be parried.
- **Stomp:** it rears up and comes down. The ground is marked all around it.
- **Shards:** three splinters fly off its crystal in high arcs, and crystals shoot up where they come down. The first one is aimed, the others scatter.

**The Rumour** is done, all numbers in `data/enemies/rumour.tres`. It drifts about at a distance, turns the face forward that has something to say, and does not stay alone for long.

- **Hearsay:** it wraps itself in its sleeves and its head spins faster and faster, with a bar above it. Then three of them stand around the player, and which one is true is up to chance. Whoever breaks its poise before that is spared it. It also does this as soon as it is struck, if it has not done so in the last 24 seconds.
- **Only the true one throws a shadow:** that of the sun, and a dark spot right underneath it that is seen in the shade too. Everything else is alike, health and attacks included, and what was seen on it before (marks, conditions) is gone.
- **Striking a false one** does nothing but make it vanish in smoke, and clouds the mind of whoever struck: skills come back later and less energy is gained.
- **Striking the true one** sends the others away at once, and it reels for more than two seconds. So looking first is worth it, and striking at all of them at once has its price.
- **Parrying a false one** makes it vanish too, and deceives nobody. False ones strike less than half as hard. Soon after the split all three attack, one after another and in any order, so that there is a reason to look for the true one at once. After fourteen seconds they go by themselves.
- **Whisper:** three words that fly apart and then turn toward the player. **Scratch:** a sweep of its long fingers, which can be parried. **Wail:** a scream all around it, marked on the ground.

**The Harrier** is done, all numbers in `data/enemies/harrier.tres`. It is quick, has little health and never touches the ground by its own will. The choice it offers is whether to chase it, or to let it come and bring it down.

- **Dive:** it climbs with a scream while its line is marked, stops aiming, folds its wings and shoots eleven metres along it. If it strikes, it swings up again behind its prey.
- **If it strikes nobody it crashes,** and lies there for two seconds, low on the ground and unable to do a thing. A step out of the line is enough, a dodge through it works too, and so does a parry. So does anything else that breaks its poise.
- **Clutch:** it throws itself back and strikes with both feet. It can be parried.
- **Gust:** two beats of its wings blow whoever stands before it away, and slow them down. The ground is marked. It does hardly any harm, but it buys the bird the distance for a dive.
- **It soars away** backwards when it takes three blows in about two seconds, at most every eight seconds, and dives from there at once. Before that rule it hardly ever dived, because a dive needs room and nobody gave it any.
- **Screeching** is its rally for Swift.

**The Heirs** are done, all numbers in `data/enemies/heirs.tres` and `data/enemies/heirs`. The eldest has a greatsword, the second a spear, the youngest a shield. They always come together, and the choice they offer is what to do about the crown.

- **The crown** makes whoever wears it a third larger and stronger. It falls off when the wearer's poise breaks, and Torch breaks that twice as fast: this is the first "breakable belief".
- **It rolls away** and lies in a beam of light. The nearest heir runs for it, and it comes to rest a little nearer to that one than to the player, who is faster. Picking it up takes the heir half a second and putting it on another, with a bar above it. Whoever is stopped meanwhile drops it again.
- **The player can take it first** by walking over it. It floats above whoever is on the field, and the whole team hits a third harder for ten seconds. But all heirs are faster and hardly rest as long as it is gone. If they make the player reel, or the time is over, it rolls back to them.
- **The order to strike together:** the wearer raises its weapon with a bar above it, and strands of light lead to the others, who take their places around the player. When it points, both leap at once, along lanes that are marked. Each can be parried or stepped aside from. Whoever breaks the wearer's poise before that has stopped them all.
- **Each defeat makes the others stronger.** The last one keeps the crown whatever happens, so the last fight is against the heir whom the player has left for it. That is up to the player as well.
- **Their blows:** the eldest cleaves around itself and splits the ground before it. The second thrusts twice and sweeps wide. The youngest cuts, and slams its shield on the ground, which is marked all around it. All but the slam can be parried.

They took the place of a walking throne with decrees such as "do not strike". The owner liked how complex that was but found it annoying: **complexity should come from choices, never from forbidding the player to act.**

## Places

The game holds several places, chosen on the menu's Places page. A place knows its scenery, its creatures, where one arrives and what it wants to sound like. The game knows a place only by that, so a new one needs no change to it.

- **The Council Court** is where the ideologies are fought over, and the place to try things out.
- **The Commons** is a wide island to explore and fight in, with the court in its middle.
- **The Roots** lie under the court of the Commons, and one gets there on foot. They are a dungeon with foes, traps and puzzles, of which a first rough version stands.
- **Not Yet** is the opposite of the court: a place to explore, with an atmosphere, a history and a rule of its own. The emblems play no part in it, so the compass stays away unless somebody fights.

### The Commons

An island 400 metres across: small enough to stay in memory as a whole, so nothing is loaded on the way.

- **Hills and ledges.** The court stands on a rise that is seen from everywhere. Ridges between the lands hide what lies behind them. Each has a pass, and ledges to climb onto its crest.
- **One world, six accents.** The light, the stone and the shaders are the same everywhere. Each emblem's land has its own leaves, tint of the grass and plants, and is to have ruins and one large landmark. A look is a file in `data/commons`.
- **The compass counts only in fights.** It is hidden while one explores, and every fight starts from its centre.
- **Camps stay cleared for the visit.** A cleared camp loses its fire and its banner. Once all camps of a land are cleared, the emblem over its landmark turns to gold. Everything is back when one returns to the island by the menu: there is no save file.
- **Six freed lands open the court.** `Liberation` knows which lands are held and which are free, and tells whoever listens. Each freed land lights its emblem in the floor of the court. With the last one the middle of the floor sinks into steps, and a ray of light stands over them for whoever is far away. The stairs lead to the Roots.
- **Going down keeps the visit.** What was cleared stays cleared for as long as one walks between the island and the Roots. Travelling by the menu begins a new visit (`Visit`). The owner chose that all six lands have to be freed anew in every visit.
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
- **The enemies of one emblem live there too,** one kind in each land, and each has a temper of its own. They belong to nobody's cause: a land is free without them, and nothing is gained by their fall. The owner chose both.
  - **The Heirs** stand before the Empty Throne and quarrel. Every few seconds one of them knocks the crown off another's head, which hurts nobody, and the nearest gets it. They mind whoever comes among them or takes the crown.
  - **The Homestead** grazes near the Hearth Tree with two of the Cradle's people. All three are peaceful until one of them is struck. Its shelter is up only in a fight.
  - **The Stalker** follows whoever walks through the Fang's Wilds, about 17 metres away, and backs off from whoever goes toward it. It attacks once somebody has half of their health left, or when it is struck.
  - **The Rabble** dances behind the toppled king, and attacks whoever comes near. Their kegs also break the barricade.
  - **The Harriers** circle around a nest on a stack of rocks, and attack whoever comes near.
  - **Two Rumours** drift among the aligned stones, and both attack whoever comes near or strikes one of them. The owner wanted no Rumour or Harrier of the island to be alone.
- **Some of them joined the camps:** two of the Rabble stand behind the barricade, and two Hounds guard the camp by the bones. Those count for freeing the land.
- **One can wade and drink.** The pool is knee-deep. Whoever kneels at its edge and drinks gets back 12% of their own health, unless something keeps them from it. Tracks lead there from every side and can be followed.
- **The Leap gets harder with every stone.** The last jumps are for the fastest of the team.
- **Drums call the nearest camp,** but not the caravan. Whoever strikes them gets a fight at a place of their own choosing.
- **Camps sleep.** An enemy costs a phone time in every picture, however far away it is. So they come out when the team is within 60 metres and go home beyond 78, and at most eight are out at once. The nearest come first. Others make room for them if nobody disturbed them and nobody would see them go: out of the picture, or far away. The caravan rolls on while its people sleep.
- **It may cost a phone about what Tarry does, or a little more,** which the owner measured to be near the limit of theirs. The first land leaves room for the others.
- **No threads.** The browser build stays single-threaded: threads need headers that GitHub Pages does not send.
- **Finished so far:** all of the ground, the Fang's Wilds with two camps, the bones of a beast, the Drinking Pool and the Den, the Torch's Heath with two camps, the toppled king, the wall of demands, the war drums and the lost tax wagon, the Crown Lands with the toll gate, the drill yard, the empty throne and the avenue of laws, the Veil's Hollow with the reading circle, the copyists, the closed eye and the aligned stones, the Cradle's Garden with the hearth tree, the closed circle, the watch at the fence and the long table, and the Swift's Downs with the caravan, the wind masts, the ribbon run and the leap, and a home for each enemy of one emblem. The Oath Arch, the Open Book, the Cairns and the Foundling stand on borders. That is everything that was drawn for the six lands.
- **Borrowed for now:** the court's calm track.

### The Roots

What each emblem hides under its land: a darker version of what it believes in. The owner chose the theme, the layout, the pairs, the rule for a defeat and the length.

**Decided by the owner**

- **A hall and three wings, in any order.** Each wing belongs to two opposites, and has one idea for a puzzle, one for a trap and one new enemy. With all three finished, the lid in the middle of the hall opens, and the last fight waits below it.
- **Opposites fight each other as well as the team.** They have done so for ages, so they hurt each other only a quarter as much: they do not empty a room by themselves (`Combatant.feuding`).
- **Whoever is defeated wakes in the hall.** The wing in which it happened begins anew. Finished wings stay finished.
- **About 40 minutes** once it is done.

**The wings**

| | The Gaol | The Threshold | The Archive |
|---|---|---|---|
| Emblems | Crown, hiding the Torch | Cradle, hiding the Swift | Veil, hiding the Fang |
| What is buried | Order needs prisoners, and is afraid of them | A home that one may not leave, and those who left it | What was struck out: a beast with its eyes bound |
| Puzzle | Levers whose gates trade places: what one opens, it shuts elsewhere | Carry a flame from the hearth to cold lamps before it dies | Find out in which order to strike the stones: clues for that are all over the room |
| Trap | Vents that breathe fire, row after row | Tiles that hold for a moment, over pits | Eyes that look around, and burn whoever they see for long |
| New enemy | The Oubliette, a cell that walks | The Doorward, behind their own front door | The Palimpsest, a beast wrapped in writing |

- **Six rooms and one to rest in.** The first room teaches the puzzle, the second the trap, the third is a fight between opposites, the fourth a harder puzzle with a door to the place to rest, the fifth puts foes among the traps, and the sixth has everything. A wing leads out and comes back, so its last room opens into the hall.
- **Nothing locks anybody in, and nothing is lost for good.** The way back is always open. No lever can be pulled into a dead end (a test tries every state), a flame can be fetched again, and a wrong stone wakes a beast instead of ending the riddle.
- **Traps take no sides.** They take a share of a victim's health, so one can fight foes with them: lure them into the fire, make the floor give way under them, let an eye look at them. Foes that fall into a pit do not come back. Foes never break the floor themselves.
- **Complexity comes from choices.** Running with a flame is quicker, but eats it up. An eye can be avoided, or struck, and is shut for six seconds then. Blows never carry the team into a pit, dodging does.
- **The three new enemies hide their opposite inside.** Each holds one emblem until its outside is broken, and turns into the other then, with other moves: the Oubliette's prisoner breaks out, the Doorward drops the door and runs, the Palimpsest tears off the writing. That answers the plan for breakable beliefs below. The owner approved the models and how they fight, and chose that the outside has a toughness of its own: any blow wears it down before the health of what is inside, the opposite emblem two and a half times as fast and a trap four times as fast, so luring one into the fire is worth it. A second bar above the health shows what is left.

| Enemy | Outside | Broken open |
|---|---|---|
| Oubliette | Crown. Slow, swings its iron fists wide and slams the ground | Torch. The bars fly off, and the Forgotten leaps and claws |
| Doorward | Cradle. The door stops blows from the front. It turns slowly, bashes with the door and stabs over it | Swift. The Leaver sprints past and stabs in passing |
| Palimpsest | Veil. Blind: it charges at the last noise it heard, so it can be lured into traps and into the beasts it is at odds with | Fang. The Undertext sees, bites and pounces |

**How the Gaol looks,** the first wing that is more than a rough version. The owner asked for larger rooms, because the first ones felt cramped, and for light that comes from something.

- **Rooms of different shapes,** 24 to 34 metres wide, with a vault ten metres up, joined by short passages. The puzzles and traps are the same ideas as before, drawn anew for the room there is now.
- **Pools of light.** Next to no daylight gets down there. Torches hang where one goes in and out, bowls and lanterns stand in the middle, the kitchen has its ovens, and the vents light the room while they burn. Between the pools it is dim violet, but foes, traps and the floor can be made out everywhere.
- **Light tells something.** A lever glows in the colour of the gates that it moves, a grate begins to glow before it burns, and the stone over the way out turns from red to gold once it is open.
- **What breaks out shows more and more.** The Crown's walls are straight, with gold bands and banners. The Torch glows through cracks in them, which get wider from room to room.
- **Bars instead of walls** divide the rooms, so one sees the foe, the lever and the way out from the start. No blow gets through them on either side, but shots do.

- **The fire of the breathing floor comes toward whoever runs.** When its rows followed each other in the way one walks, it could be passed without looking. Now that costs a share of the health that one notices, but does not kill by itself.

**How the Threshold looks:** the owner chose roots and nests, less like a home and more like a burrow, close to the hearth tree in the Cradle's Garden.

- **Roots hold it up.** They grow along the walls and meet overhead, and two of them make each door. Between them are beds in the wall, woven pods, shelves and washing, for a family that is far too large.
- **It has been torn open.** From room to room there are more rifts through which a cold sky looks in, with feathers on the floor before them and in the air.
- **Rooms warm up as one goes.** One comes into a cold, violet room in which only the hearth burns. Every lamp that one lights wakes the glowing fruit around it, and once everything is done the whole room is warm. Where there is nothing to do, the fruit wakes as one walks past. Foes, pits and the floor can be made out before that.
- **What gives way is woven.** Mats of sticks lie over the pits, so one knows where not to stand still.

**How the Archive looks:** a sunken library, which the owner chose. Shelves reach up to the vault, and whole lines are struck out.

- **Riddles are read off the room.** The owner wanted less text and more looking around. Each stone has one clue somewhere: its emblem, with as many claw marks as its place in the order. One that is struck out belongs to a stone that lies. No number is ever written.
- **Clues hide in three ways.** Some hang in the open, some under a cloth that any blow brings down, and some are ink that only shows while an eye looks at it. So an eye struck shut is safe, but shows nothing: the trap of this wing is also its lamp.
- **Writing lights up.** The rooms are dim violet, with candles where one goes in and out. Every right stone makes the lines on the walls around it glow, a mistake puts them all out, and a finished room is bright.
- **An eye's gaze is light.** It falls on exactly the ground that the eye sees, yellow while it looks around and red once it has somebody.
- **The Fang claws its way through.** From room to room more shelves are torn, with books on the floor in front of them and now and then a pair of eyes behind. These marks are dark and long, so nobody takes them for a clue.

**What is rough:** the music is borrowed from Not Yet, and the chamber under the lid is empty. The Roots are in the menu's list of places for trying them out. That has to go once they are done, or nobody frees the lands. Bots need three to five minutes for a wing, so the 40 minutes are not reached yet.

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

- Whoever circles a foe or backs off from one steps where they really go: feet may not slide. Hips turn into the movement, eyes stay on the foe, and a beast circles side-on.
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
- **Verity's hair was redone on the owner's wish:** a fringe of a few broad locks swept to one side, a lock in a gold ring on each side of her face, and her old bun made anew, larger and wound, with a braid around it, the pin with the crown, the bow and two ribbons. The owner chose it out of nine, and asked for calm hair at the sides and on top, without separate strands, and for no strand standing up on her head. The ribbons curve, and their clasps hang clear of the cape.
- **Enemies are light and bold:** at most 1,500 triangles each, a sixth of before, because eight of them are on screen at once and mostly far away. They keep their roles and what they hold, but hoods, masks, horns and weapons are larger, so that each is known by its outline. Up close they look angular, which was accepted. Their limbs are separate from the trunk, unlike other bodies, because one skin takes more triangles than that. Caps, plates and skirts cover the joints. Their moves are those they had, so blows land at the same moments.
- **The Hound is a beast, not a costume:** on the owner's wish it has no crest, no skull and no mask, a long body, and a head of the same colour as the rest. Only its eyes and the tips of its mane and tail have the emblem's colour. It moves on four legs, with key poses of its own.
- **The Behemoth is built like the Hound, but like a boar and a bear at once:** two and a half metres tall, with tusks, a mane like slate and forelegs heavier than its hind legs. Everything it does begins slowly, so that one can see it coming.
- **The Rabble are goblins of a riot,** 0.9 m tall: a large head behind a grinning mask made of scrap, with one round eye and one that squints, hair like a flame, large ears, a jug of burning oil in the hand and a powder keg on the back, which tells what happens when one falls. The hair blows to one side: standing up evenly it looked like a crown, and in two parts like horns.
- **The Stalker is a cat, where the Hound is a dog:** long, narrow and high on its legs, a metre and a half at the shoulder. It carries its head below its shoulder blades. It has sabre teeth and a tail as long as its trunk, and stripes instead of a mane, which hold the emblem's colour.
- **The Homestead is a tortoise that carries a crystal:** three metres tall with it. A patch of meadow grows on its shell, and the crystal in it is dark pink. It was a small house at first, which gave it its name, and the owner preferred a crystal. The crystal shines when it is angry.
- **The Rumour is a shroud with nobody in it:** a tall hood, long sleeves, a tail instead of legs, and one blindfold with a painted eye around three faces that smile, whisper and wail. Its head can turn all the way around, and does.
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
- **Breakable beliefs** for bosses and tougher enemies: the emblem works as a shield, its opposite cracks it fastest, its neighbours barely work, and breaking it staggers. The three enemies of the Roots are the first of the kind, the bosses are still to come.
- Waves or runs, after the sandbox.
