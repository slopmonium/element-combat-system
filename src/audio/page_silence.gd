class_name PageSilence
extends Node
## Silences the game while its browser tab or app is in the background. The game itself
## stands still there, but the browser would go on playing the music.

const MASTER := 0

var _on_change: JavaScriptObject # must be kept, or the browser calls into nothing


func _ready() -> void:
	if not OS.has_feature("web"):
		return
	_on_change = JavaScriptBridge.create_callback(_follow_page)
	JavaScriptBridge.get_interface("document").addEventListener("visibilitychange", _on_change)


func _follow_page(_event: Array) -> void:
	AudioServer.set_bus_mute(MASTER, JavaScriptBridge.get_interface("document").hidden)
