class_name LoadingSequence
extends RefCounted
## Takes loading steps one after another, and lets pictures be drawn in between, so that a
## bar can move meanwhile.

signal progressed(share: float, caption: String)

## Pictures are this far apart at most, unless a single step takes longer.
const PATIENCE_MS := 30.0

var _tree: SceneTree


func _init(tree: SceneTree) -> void:
	_tree = tree


## Reports progress as shares between [param from] and [param to] of everything there is.
func run(steps: Array[LoadingStep], from: float, to: float) -> void:
	var total := 0.0
	for step in steps:
		total += step.cost
	var done := 0.0
	var drawn_at := Time.get_ticks_msec()
	for step in steps:
		progressed.emit(lerpf(from, to, done / total), step.caption)
		if step.cost > PATIENCE_MS and not step.needs_picture:
			await _tree.process_frame # shows how far it is before keeping still
		step.work.call()
		done += step.cost
		if step.needs_picture or Time.get_ticks_msec() - drawn_at > PATIENCE_MS:
			await _tree.process_frame
			drawn_at = Time.get_ticks_msec()
	progressed.emit(to, steps[-1].caption if not steps.is_empty() else "")
