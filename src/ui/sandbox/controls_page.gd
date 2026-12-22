class_name ControlsPage
extends RichTextLabel
## The controls for every device, and how the systems fit together.

const TEXT := """[font_size=19][i]How it works[/i][/font_size]
Skills and some attacks leave an emblem's mark on an enemy. A different emblem hitting a marked enemy causes a reaction. Each reaction pushes the compass toward the emblem that triggered it, and an emblem far enough out rules the arena.
Swap characters as an enemy flashes gold to parry. A red flash cannot be parried, so dodge it. Interrupt enemies that are rallying: they are pushing the compass their way.

[font_size=19][i]Controls[/i][/font_size]
[table=4][cell][b]Action[/b][/cell][cell][b]Keyboard[/b][/cell][cell][b]Controller[/b][/cell][cell][b]Touch[/b][/cell]
[cell]Move[/cell][cell][code]W A S D[/code][/cell][cell][code]left stick[/code][/cell][cell]left side[/cell]
[cell]Camera[/cell][cell][code]mouse[/code][/cell][cell][code]right stick[/code][/cell][cell]drag on the right[/cell]
[cell]Attack, hold to charge[/cell][cell][code]left click[/code][/cell][cell][code]X[/code][/cell][cell]crossed blades[/cell]
[cell]Skill[/cell][cell][code]E[/code][/cell][cell][code]Y[/code][/cell][cell]emblem[/cell]
[cell]Ultimate[/cell][cell][code]Q[/code][/cell][cell][code]RT[/code][/cell][cell]ringed emblem[/cell]
[cell]Dodge, hold to sprint[/cell][cell][code]Shift[/code][/cell][cell][code]B[/code][/cell][cell]gust of wind[/cell]
[cell]Jump[/cell][cell][code]Space[/code][/cell][cell][code]A[/code][/cell][cell]double chevron[/cell]
[cell]Climb[/cell][cell]jump at a ledge[/cell][cell]jump at a ledge[/cell][cell]jump at a ledge[/cell]
[cell]Use what is close by[/cell][cell][code]F[/code][/cell][cell][code]LT[/code][/cell][cell]tap the offer[/cell]
[cell]Swap[/cell][cell][code]1 2 3[/code][/cell][cell][code]LB and RB[/code][/cell][cell]tap a portrait[/cell]
[cell]This menu[/cell][cell][code]Tab[/code][/cell][cell][code]Start[/code][/cell][cell]menu button[/cell][/table]"""


func _ready() -> void:
	bbcode_enabled = true
	text = TEXT
