extends SceneTree
## Saves the theme built from the design tokens:
##   godot --headless --path . --script res://tools/sync_theme.gd


func _initialize() -> void:
	var error := ResourceSaver.save(ArcaneTheme.build(), ArcaneTheme.PATH)
	print("Saved %s" % ArcaneTheme.PATH if error == OK else "Could not save: %s" % error_string(error))
	quit(0 if error == OK else 1)
