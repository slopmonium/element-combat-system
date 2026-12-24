extends TestCase
## Widgets paint themselves again when what they show has changed, and only then.

var _widget: Painted


func after_each() -> void:
	_widget.free()


func test_paints_again_only_after_a_change() -> void:
	_widget = Painted.new()
	tree.root.add_child(_widget)
	await _show([1.0, "one"], 5)
	var before := _widget.times
	await _show([1.0, "one"], 5)
	check_equal(_widget.times, before, "nothing new")
	await _show([0.5, "one"], 5)
	check_equal(_widget.times, before + 1, "once for a change")


func _show(what: Array, pictures: int) -> void:
	for picture in pictures:
		_widget.repainter.keep(_widget, what.duplicate())
		await tree.process_frame


class Painted:
	extends Control
	var repainter := Repainter.new()
	var times := 0

	func _draw() -> void:
		times += 1
