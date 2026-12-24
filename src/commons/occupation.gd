class_name Occupation
extends Node3D
## Who holds which land. Puts up the camps, and lets a land's sign show when the last of its
## camps is cleared.

signal freed(land: Emblem.Id)

var _camps: Dictionary[Emblem.Id, Array] = {}
var _signs: Dictionary[Emblem.Id, LandSign] = {}


func begin(lands: Array[LandDefinition]) -> void:
	for land in lands:
		if land.camps.is_empty():
			continue
		_camps[land.emblem] = []
		for index in land.camps.size():
			_put_up(land, index)
		var sign := LandSign.new(land.emblem)
		sign.position = CommonsStonework.on_ground(CommonsPlan.spot(land.emblem, land.sign_at.x, land.sign_at.z), land.sign_at.y)
		sign.rotation.y = Court.yaw_of(land.emblem)
		add_child(sign)
		_signs[land.emblem] = sign


func camps() -> Array[Camp]:
	var result: Array[Camp] = []
	for land in _camps:
		result.append_array(_camps[land])
	return result


func is_free(land: Emblem.Id) -> bool:
	return _camps.get(land, []).all(func(camp: Camp) -> bool: return camp.is_cleared())


func _put_up(land: LandDefinition, index: int) -> void:
	var camp := Camp.new(land.emblem, land.camps[index])
	var site := CampSite.new("commons_camp_%d_%d" % [land.emblem, index], land.emblem, land.camps[index])
	site.position = camp.middle
	site.rotation.y = Court.yaw_of(land.emblem) + PI # its way in faces the court
	add_child(site)
	camp.cleared.connect(site.show_cleared)
	camp.cleared.connect(_on_cleared.bind(land.emblem))
	_camps[land.emblem].append(camp)


func _on_cleared(land: Emblem.Id) -> void:
	if is_free(land):
		_signs[land].show_free()
		freed.emit(land)
