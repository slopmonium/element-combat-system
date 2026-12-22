class_name FlatSheet
extends SwaySheet
## A sheet that hangs flat from a bar, such as a banner. Its columns are places along the bar.


func _init(name: StringName, hangs_from: StringName, width: float, height: float, across: int, down: int) -> void:
	var columns: PackedFloat32Array = []
	for column in across:
		columns.append((float(column) / (across - 1) - 0.5) * width)
	var outline: Array = []
	for row in down + 1:
		outline.append([-height * row / down, 0.0, 0.0, 0.0])
	super(name, hangs_from, columns, outline)


func place(column: int, row: int) -> Vector3:
	return Vector3(_columns[column], _outline[row][0], 0.0)


func _columns_near(at: Vector3) -> Dictionary:
	for index in _columns.size() - 1:
		if at.x <= _columns[index + 1]:
			var share := clampf(inverse_lerp(_columns[index], _columns[index + 1], at.x), 0.0, 1.0)
			return { index: 1.0 - share, index + 1: share }
	return { _columns.size() - 1: 1.0 }
