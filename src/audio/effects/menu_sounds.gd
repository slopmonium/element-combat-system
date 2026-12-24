class_name MenuSounds
extends Node
## Gives the menu and the training panel their sounds. It finds the controls by itself, also those that a page adds
## later, so that no widget has to think of sound.

@export var menu: SandboxMenu
@export var training: TrainingPanel
@export var plain: PlainSounds

@export_group("Cues")
@export var opening: SoundCue
@export var closing: SoundCue
@export var page: SoundCue
@export var press: SoundCue
@export var focus: SoundCue


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	for change: Signal in [menu.opened, training.opened]:
		change.connect(func() -> void: plain.play(opening))
	for change: Signal in [menu.closed, training.closed]:
		change.connect(func() -> void: plain.play(closing))
	for root: Control in [menu, training]:
		for control in root.find_children("*", "Control", true, false):
			_attend(control)
	get_tree().node_added.connect(_on_node_added)
	get_viewport().gui_focus_changed.connect(_on_focus_changed)


func _on_node_added(node: Node) -> void:
	if node is Control and (menu.is_ancestor_of(node) or training.is_ancestor_of(node)):
		_attend(node)


func _attend(control: Control) -> void:
	if control is BaseButton:
		(control as BaseButton).pressed.connect(plain.play.bind(press))
	elif control is TabContainer:
		(control as TabContainer).tab_changed.connect(func(_tab: int) -> void: plain.play(page))
	elif control is ChoiceRow:
		(control as ChoiceRow).chosen.connect(func(_index: int) -> void: plain.play(press))
	elif control is Slider:
		(control as Slider).value_changed.connect(func(_value: float) -> void: plain.play(press))


## Pointers move the focus too, but there the press is heard already.
func _on_focus_changed(control: Control) -> void:
	if menu.visible and menu.is_ancestor_of(control) and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		plain.play(focus)
