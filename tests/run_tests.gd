extends SceneTree
## Headless test runner:
##   godot --headless --path . --fixed-fps 60 --script res://tests/run_tests.gd [-- filter]
## The filter is part of a test's label, such as "unit/", "test_compass" or one test's name.

const FOLDERS: PackedStringArray = ["res://tests/unit", "res://tests/integration"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var filter := args[0] if not args.is_empty() else ""
	var passed := 0
	var failed := 0
	for path in _test_files():
		var script: GDScript = load(path)
		if script == null or not script.can_instantiate():
			printerr("FAIL %s does not load" % path)
			failed += 1
			continue
		for method in script.get_script_method_list():
			var test_name: String = method.name
			var label := "%s.%s" % [path.trim_prefix("res://tests/").get_basename(), test_name]
			if not test_name.begins_with("test_") or (filter and not label.contains(filter)):
				continue
			var test: TestCase = script.new()
			test.tree = self
			await test.call(test_name)
			await test.after_each()
			if test.failures.is_empty():
				passed += 1
				print("  ok  ", label)
			else:
				failed += 1
				for failure in test.failures:
					printerr("FAIL  %s: %s" % [label, failure])
	print("%d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 or passed == 0 else 0)


func _test_files() -> PackedStringArray:
	var files: PackedStringArray = []
	for folder in FOLDERS:
		for file in DirAccess.get_files_at(folder):
			if file.begins_with("test_") and file.ends_with(".gd"):
				files.append(folder.path_join(file))
	return files
