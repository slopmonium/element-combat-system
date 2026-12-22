class_name RoadEnd
extends Landmark
## Where the road leaves the valley. One can go on from here, to wherever one came from.

var way_out := Usable.new()


func _raise(m: Masonry) -> void:
	m.block(Vector3(0.16, 2.6, 0.16), TarryPaint.TIMBER, Vector3(3.6, 1.2, 0))
	for board in 2:
		m.trim(Vector3(1.5, 0.34, 0.07), TarryPaint.BOARD.darkened(board * 0.1), Vector3(3.6 + (0.55 if board else -0.5), 2.1 - board * 0.42, 0.1), Vector3(0, 0, -4 + board * 7))
		m.trim(Vector3(0.9, 0.04, 0.02), TarryPaint.TIMBER, Vector3(3.6 + (0.5 if board else -0.45), 2.1 - board * 0.42, 0.15), Vector3(0, 0, -4 + board * 7))
	Household.lantern(m, Vector3(3.6, 2.5, -0.2), true, 1.1)


func _furnish() -> void:
	way_out.prompt = "Leave by the road"
	way_out.reach = 4.0
	way_out.position = Vector3(0, 1.0, 0)
	add_child(way_out)
