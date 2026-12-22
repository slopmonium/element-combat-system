class_name ControlsPage
extends RichTextLabel
## The controls for every device, and how the systems fit together.

const TEXT := """[b]How it works[/b]
Skills and some attacks leave an emblem's mark on an enemy. A different emblem hitting a marked enemy causes a reaction. Each reaction pushes the compass toward the emblem that triggered it, and an emblem far enough out rules the arena.
Swap characters as an enemy flashes gold to parry. A red flash cannot be parried, so dodge it. Interrupt enemies that are rallying: they are pushing the compass their way.

[table=4][cell][b]Action[/b][/cell][cell][b]Keyboard[/b][/cell][cell][b]Controller[/b][/cell][cell][b]Touch[/b][/cell]
[cell]Move[/cell][cell]W A S D[/cell][cell]left stick[/cell][cell]left side[/cell]
[cell]Camera[/cell][cell]mouse[/cell][cell]right stick[/cell][cell]drag on the right[/cell]
[cell]Attack, hold to charge[/cell][cell]left click[/cell][cell]X[/cell][cell]crossed blades[/cell]
[cell]Skill[/cell][cell]E[/cell][cell]Y[/cell][cell]emblem[/cell]
[cell]Ultimate[/cell][cell]Q[/cell][cell]RT[/cell][cell]emblem with rays[/cell]
[cell]Dodge, hold to sprint    [/cell][cell]Shift[/cell][cell]B[/cell][cell]chevrons[/cell]
[cell]Jump[/cell][cell]Space[/cell][cell]A[/cell][cell]arrow[/cell]
[cell]Swap[/cell][cell]1 2 3    [/cell][cell]LB and RB    [/cell][cell]tap a portrait[/cell]
[cell]This menu[/cell][cell]Tab[/cell][cell]Start[/cell][cell]menu button[/cell][/table]"""


func _ready() -> void:
	bbcode_enabled = true
	text = TEXT
