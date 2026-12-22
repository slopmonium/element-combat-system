class_name CreditsPage
extends RichTextLabel
## Names everyone whose work the game uses.

const FOLDER := "res://data/credits"


func _ready() -> void:
	bbcode_enabled = true
	focus_mode = Control.FOCUS_ALL # so that up and down scroll it
	meta_clicked.connect(func(link: Variant) -> void: OS.shell_open(str(link)))
	var sections: PackedStringArray = []
	var credits := ResourceFolder.load_all(FOLDER)
	for kind: Credit.Kind in Credit.Kind.values():
		var lines: PackedStringArray = []
		for credit: Credit in credits:
			if credit.kind == kind:
				lines.append(_line(credit))
		if not lines.is_empty():
			sections.append("[font_size=19][i]%s[/i][/font_size]\n%s" % [Credit.kind_name(kind), "\n".join(lines)])
	text = "\n\n".join(sections)


## Up at the very top goes back to the tabs instead of ending here.
func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_up", true) and get_v_scroll_bar().value <= 0.0:
		var above := find_valid_focus_neighbor(SIDE_TOP)
		if above:
			above.grab_focus()
			accept_event()


static func _line(credit: Credit) -> String:
	var muted := Arcane.MUTED_FOREGROUND.to_html(false)
	var parts: PackedStringArray = [_linked(credit.title, credit.link), " by %s" % credit.author]
	parts.append("  [color=#%s]%s[/color]" % [muted, _linked(credit.licence, credit.licence_link)])
	if credit.changes:
		parts.append("[color=#%s], %s[/color]" % [muted, credit.changes])
	return "".join(parts)


static func _linked(words: String, link: String) -> String:
	return "[url=%s]%s[/url]" % [link, words] if link else words
