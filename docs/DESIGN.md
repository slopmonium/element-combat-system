# Design

Third-person action RPG combat where the "elements" are ideologies. This records what was decided and why, so later work can extend it without re-deciding it.

## The wheel

Six emblems in a circle. Position is meaning: the distance between two emblems decides how they react.

| # | Emblem | Stands for | Opposite |
|---|--------|------------|----------|
| 0 | Crown  | authority, law, hierarchy     | Torch |
| 1 | Cradle | family, shelter, loyalty      | Road  |
| 2 | Fang   | instinct, predation, the wild | Veil  |
| 3 | Torch  | revolt, chaos, upheaval       | Crown |
| 4 | Road   | freedom, trade, exile         | Cradle|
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
| Cradle + Fang | Pack: hits are echoed | Cradle + Torch | Feud: damage shared with allies | Cradle + Road | Estrangement: expanding ring |
| Fang + Torch | Frenzy: attack speed | Fang + Road | Stampede: dragged together, slowed | Fang + Veil | Madness: flurry of ruptures |
| Torch + Road | Plunder: steal energy | Torch + Veil | Heresy: burns, spreads | | |
| Road + Veil | Pilgrimage: cooldowns cut | Road + Crown | Exile: hurled away, dazed | | |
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
| Road   | faster movement; the first hit after a dodge or swap is stronger |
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
| Road   | Wren, the Courier | spear | charged attack; skill leaves a trail |
| Veil   | Isolde, the Archivist | tome | skill: orbiting pages follow whoever is on the field |

Every kit: basic combo, charged attack (hold), skill, ultimate, dodge, jump, and **parry swap** (swap as an attack flashes gold).

Enemies: grunt (melee), caster (ranged), heavy (slow and parryable). Any of them can hold any emblem.

## Look

- **Setting:** a ruined council court on a floating island at golden hour, above a sea of clouds. The arena is bright so that the dark interface stands out. Whoever rules tints the sky, clouds and floor.
- **Characters:** anime proportions, about six and a half heads tall, with painted faces, cel shading and ink outlines. Enemies wear masks, so allies are the only faces on the field.
- **Interface:** [Arcane UI](https://github.com/slopmonium/arcane-ui). Gold marks one thing per view.

## Movement and impact

- Every blow has a wind-up, a fast strike and a held follow-through, each with its own silhouette. Weapons are held in two hands where they are heavy enough to need it.
- A blow that the player deals or takes freezes the world for a few frames: 0.045 s for a light one, 0.09 s for a heavy one, 0.13 s for the last. Light blows in quick succession freeze it only once, so a flurry keeps its pace.
- The camera is shoved the way a blow goes and then rumbles, more for heavy blows and most when the player is hit. It keeps moving during the freeze.
- Hair, capes, coats and banners are simulated and share one breeze with the grass and the trees. Heavy blows and reactions push the air.
- An ultimate's emblem appears over the head, so that it never hides the attack.

## Graphics

- **Two renderers.** The browser can only run Compatibility, so SDFGI and the like exist only in the Windows and Linux builds, which use Forward+. Browser players see Ultra greyed out, with a link to the download.
- **Subtle surfaces.** Relief and shine support the painted look and never replace it. The relief comes from scans, recoloured and simplified until they look brushed. Characters stay clean and cel-shaded, as in Genshin, so that they stand out.
- **Releases** are made from version tags only.

## Sound

- **Orchestral, two tracks.** Calm outside of fights, driving within them. The two are in related keys, so that they can cross over.
- **The battle track keeps its place**, as in Genshin. A fight that starts within 90 seconds of the last one goes on where the music stopped, a later one starts from the top. The calm track plays through, rests with only the wind to hear, and plays again.
- **A takeover has a flourish:** the battle track's own last chord over a gong, while the score steps back.
- **Warnings can be heard.** The gold flash rings high, the red one low, so a parry can be timed by ear.
- **Every emblem has its own sound,** and so does each kind of reaction.
- **Free licences only,** and every author is named on the menu's Credits page and in the README, including those who do not ask for it.

## Loading

- **Shapes are packed ready-made.** Figures, ruins, islands, trees, banners and the meadow are built by code. An export does that once and packs the results, about two megabytes. In the editor they are built on the spot, so they are never out of date. Animations stay code: a pose costs almost nothing to work out.
- **Two bars that look like one.** The web page's bar covers the download, up to 40 %, and creeps on while the engine starts. The game takes over from there with the same picture, and moves on as shaders and sounds become ready.
- **Shaders are prepared behind the loading screen.** The world is shown one kind of surface at a time, and every effect a fight can show is drawn once, too small to see. Without this the first slash, projectile and field each stopped a browser for a moment.
- **The official engine stays.** Godot's browser renderer compiles four or five versions of every shader and uses one or two, which is most of what is left of the wait. Only an engine built for this game could skip them, and that was not worth maintaining.

## Decided for later

- **Voices** for the characters.
- **Breakable beliefs** for bosses and tougher enemies: the emblem works as a shield, its opposite cracks it fastest, its neighbours barely work, and breaking it staggers.
- Waves or runs, after the sandbox.
