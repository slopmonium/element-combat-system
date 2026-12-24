class_name DrapeFabric
extends Resource
## How a skirt, a mantle or long hair falls when it is simulated as cloth. A [SwayFabric] is
## cheaper and does for whatever only swings.

## Joints are named after it: title, column and row, such as "skirt_0_2".
@export var title: StringName
## How strongly it is drawn back to the shape it was modelled in, at its top and at its hem.
@export var hold_top := 220.0
@export var hold_hem := 12.0
## How steeply it can point up, as a sine. Without a limit it would turn inside out.
@export var steepest := 0.15
## How far it can bend at one joint, in degrees. 0 for cloth, which folds as it likes. Something
## thick, such as a braid, would look broken where it bends sharply.
@export var most_bent := 0.0
## How much the air slows it down.
@export var drag := 3.0
@export var gravity := 9.8
## How much of the body's own movement carries it along at once. The rest trails behind.
@export_range(0.0, 1.0) var carried := 0.5
## How thick it is where it lies on something.
@export var thickness := 0.015
## How much thicker it is at its hem, such as a skirt that is tight around the hips and wide below.
@export var flared := 0.0
## The parts of the body it lies on, as named in [SculptedDrape].
@export var lies_on: Array[StringName] = []
## How far it can have got into them and still be pushed out. More than that suits a skirt, which a
## fast leg may leave behind, but would throw hair about.
@export var deepest := 0.6
## How far beside them it is still held up, because it is stretched over them. 0 for strands.
@export var spread := 0.05
## How much of a slip along its hem is undone in each step. Pleats stay where they were sewn on.
@export_range(0.0, 1.0) var sewn := 0.12
## How far behind the torso's joint the rim of a hood is that this hangs over. 0 if there is none.
@export var hood := 0.0
## The title of another one that it lies on, which has to come before it.
@export var over: StringName
## How far two columns can be apart, compared to how they were modelled, and how close. 0 for
## hair, whose strands go their own way.
@export var widest := 1.12
@export var closest := 0.35
## How it opens when somebody asks for wings. Null for what never does.
@export var wings: WingSpread
