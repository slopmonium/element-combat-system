class_name TestCase
extends RefCounted
## Base for tests. Every method named test_* runs on a fresh instance.
## Tests that need a scene use [member tree] and may await.

var tree: SceneTree
var failures: PackedStringArray = []


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func check_equal(actual: Variant, expected: Variant, message: String) -> void:
	check(actual == expected, "%s: expected %s, got %s" % [message, expected, actual])


func check_near(actual: float, expected: float, message: String, tolerance := 0.001) -> void:
	check(absf(actual - expected) <= tolerance, "%s: expected %s, got %s" % [message, expected, actual])


func after_each() -> void:
	pass
