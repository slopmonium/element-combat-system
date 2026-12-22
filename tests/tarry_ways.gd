class_name TarryWays
## The ways through Tarry, for a [Wayfarer] to walk.


static func town() -> Array[Vector3]:
	return [Vector3(0, 10, 60), Vector3(0, 10, 24), Vector3(0, 5, 13), Vector3(6.5, 5, 4), Vector3(0, 5, -10), Vector3(0, 0, -22)]


static func scaffold() -> Array[Vector3]:
	var foot := Vector3(-10, 0, -69)
	var ways: Array[Vector3] = [Vector3(-17.4, 0, -62), Vector3(-17, 0, -66.3)]
	for storey in Scaffold.STOREYS:
		var way := 1.0 if storey % 2 == 0 else -1.0
		var lane := way * (Scaffold.SIZE.y - Scaffold.LANE) / 2.0
		var low := storey * Scaffold.STOREY
		ways.append(foot + Vector3(-way * 4.6, low, lane))
		ways.append(foot + Vector3(way * 3.4, low + Scaffold.STOREY, lane))
		ways.append(foot + Vector3(way * 4.3, low + Scaffold.STOREY, 0))
	return ways


static func to_house() -> Array[Vector3]:
	return [scaffold()[-1], Vector3(-14.6, 16.6, -67.8), _stone(0), _clod("first"), _stone(1), _stone(2), _clod("second"), _stone(3), Vector3(-23, 25, -35.8)]


static func to_church() -> Array[Vector3]:
	return [Vector3(-23, 25, -35.8), Vector3(-18.4, 25, -33.8), Vector3(-17.9, 25, -31), Vector3(-18.4, 26.2, -29.6), Vector3(-20.5, 30.6, -29.8), Vector3(-20.6, 31.2, -31.2), RopeBridge.FROM, RopeBridge.FROM + Vector3(1.6, 0, 0.7), RopeBridge.frame_at(0.28).origin, RopeBridge.frame_at(0.5).origin, RopeBridge.frame_at(0.75).origin, RopeBridge.TO, _clod("orchard") + Vector3(-1, 0, 1), _clod("orchard") + Vector3(3, 0, 0.6), _stone(13), _clod("ledge"), _clod("shelf"), _stone(4), Vector3(22, 45.4, -39)]


static func to_star() -> Array[Vector3]:
	return [Vector3(22, 45.4, -39), Vector3(22, 45.5, -44), Vector3(18.6, 45.5, -52.6), Vector3(18.4, 47.1, -54.9), Vector3(20.8, 48.7, -55.2), Vector3(23.3, 50.2, -55.4), _stone(5), _clod("high"), _clod("higher"), _clod("last"), Vector3(0, 58, -55.2), Vector3(-11, 58, -44), Vector3(0, 58, -32.8)]


static func to_painter() -> Array[Vector3]:
	return [_clod("first"), _stone(6), _stone(7), _stone(8), _stone(9), _stone(14), Vector3(-20, 29.6, -83.6), Vector3(-24, 32.0, -87.5), Vector3(-28, 33.0, -88), Vector3(-31.5, 34.6, -86), Vector3(-33, 33.6, -81.5), Vector3(-36, 34, -77), Vector3(-40.5, 34.5, -72.5), PaintersSeat.PLACE + Vector3(0.8, 0.2, -0.6)]


static func to_nest() -> Array[Vector3]:
	return [Vector3(23.3, 50.2, -55.4), _stone(10), _stone(11), _stone(12), Vector3(40, 34.3, -70), Vector3(41.4, 36, -72.4)]


## Down to the table and up again beside the scaffold.
static func through_the_crater() -> Array[Vector3]:
	var low := -Hollow.DEPTH
	return [Vector3(0, 0, -21), Vector3(0, low, -30.5), Vector3(0, low, -40), Vector3(0, low, -30.5), Vector3(-10.5, low, -34.5), Vector3(-14, low, -44), Vector3(-24.5, 0, -47)]


static func to_pit() -> Array[Vector3]:
	return [Vector3(-16, 0, -26.5), Vector3(-19, 0, -28.6), Vector3(-24.2, 0.1, -28.6), Vector3(-24.2, 0.1, -24.2), Vector3(-29.6, 0.1, -24.1), Vector3(-32.1, 0.1, -24.4), Vector3(-32.1, -4.6, -32.4), Vector3(-25, -4.6, -32.2), Vector3(-20.4, -4.6, -31.6), Vector3(-10.8, -9, -38.8), Vector3(-4, -9, -42)]


static func tower() -> Array[Vector3]:
	var foot := Transform3D(Basis(Vector3.UP, PI), Vector3(-34, 10, 45))
	var ways: Array[Vector3] = [Vector3(-29.5, 10, 41.4)]
	for step in MeasurerHouse.STEPS:
		ways.append(foot * MeasurerHouse.step_at(step).origin)
	ways.append(foot * Vector3(0.4, MeasurerHouse.TALL + 0.27, -0.2))
	return ways


static func _clod(title: String) -> Vector3:
	return HungRoute.CLODS[title][0]


static func _stone(index: int) -> Vector3:
	var stone := HungRoute.STONES[index]
	return Vector3(stone.x, stone.y, stone.z)
