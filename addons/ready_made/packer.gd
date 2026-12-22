@tool
extends EditorExportPlugin
## Adds everything ReadyMade can hand out to an exported game. The game itself builds it, in
## a process of its own, because game scripts do not run inside the editor.

const BUILDER := "res://addons/ready_made/build.gd"
const FOLDER := "res://ready_made"


func _get_name() -> String:
	return "ReadyMade"


func _export_begin(_features: PackedStringArray, _is_debug: bool, _path: String, _flags: int) -> void:
	var output := []
	var place := ProjectSettings.globalize_path("res://.godot/ready_made")
	var arguments := ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--script", BUILDER, "--", place]
	if OS.execute(OS.get_executable_path(), arguments, output, true) != OK:
		push_error("Nothing is packed ready-made, so the game will start slower:\n%s" % "\n".join(output))
		return
	var files := DirAccess.get_files_at(place)
	for file in files:
		add_file(FOLDER.path_join(file), FileAccess.get_file_as_bytes(place.path_join(file)), false)
	print("Packed %d ready-made shapes" % files.size())
