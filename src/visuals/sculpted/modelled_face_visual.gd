class_name ModelledFaceVisual
extends SculptedVisual
## A sculpted character whose face is modelled as well, instead of being drawn by the shader.
## An experiment, see tools/figures/modelled_face.

const OUTLINE := preload("res://assets/shaders/figure/outline_with_face.gdshader")

## What the face does when nothing happens: a blend shape's name, or nothing to be calm.
@export var at_rest: StringName = FaceShapes.CALM
@export var in_action: StringName = &"determined"

var _face: FaceShapes


func configure(definition: ActorDefinition, tint: Color) -> void:
	super(definition, tint)
	(_material.next_pass as ShaderMaterial).shader = OUTLINE
	_face = FaceShapes.found_in(_body)


func _process(delta: float) -> void:
	super(delta)
	if _face and is_visible_in_tree():
		var closed: float = _material.get_shader_parameter(&"closed")
		_face.advance(delta, in_action if _clip and not _defeated else at_rest, closed > 0.5)
