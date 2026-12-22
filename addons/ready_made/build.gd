extends SceneTree
## Builds everything ReadyMade can hand out and saves it:
##   godot --headless --path . --script res://addons/ready_made/build.gd -- <folder>
## Exporting does this by itself.


func _initialize() -> void:
	_build.call_deferred()


func _build() -> void:
	var folder := OS.get_cmdline_user_args()[0]
	ReadyMade.start_collecting()
	for destination in Journey.all():
		var place: Place = (load(destination.scene) as PackedScene).instantiate()
		root.add_child(place)
		place.build_the_rest()
	for look in Cast.figures():
		FigureBuilder.prepare(look)
	quit(_save(ReadyMade.collection(), folder))


func _save(things: Dictionary[String, Resource], folder: String) -> Error:
	DirAccess.make_dir_recursive_absolute(folder)
	for old in DirAccess.get_files_at(folder):
		if old.get_extension() == "res":
			DirAccess.remove_absolute(folder.path_join(old))
	for title in things:
		var error := ResourceSaver.save(things[title], folder.path_join(title + ".res"), ResourceSaver.FLAG_COMPRESS)
		if error != OK:
			return error
	return OK if not things.is_empty() else FAILED
