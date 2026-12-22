@tool
extends EditorPlugin

const Packer := preload("res://addons/ready_made/packer.gd")

var _packer := Packer.new()


func _enter_tree() -> void:
	add_export_plugin(_packer)


func _exit_tree() -> void:
	remove_export_plugin(_packer)
