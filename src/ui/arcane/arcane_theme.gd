class_name ArcaneTheme
## Turns the design tokens into a Godot theme. assets/theme.tres is this, saved, so that the
## editor shows it too. After a change run:
##   godot --headless --path . --script res://tools/sync_theme.gd

const PATH := "res://assets/theme.tres"


static func build() -> Theme:
	var theme := Theme.new()
	theme.default_font = Arcane.SANS
	theme.default_font_size = 16
	_add_text(theme)
	_add_buttons(theme)
	_add_panels(theme)
	_add_tabs(theme)
	_add_scrolling(theme)
	_add_sliders(theme)
	return theme


static func surface(fill: Color, border := Color.TRANSPARENT, radius := Arcane.RADIUS_MEDIUM, width := 1, margin := Vector2.ZERO) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(width if border.a > 0.0 else 0)
	box.set_corner_radius_all(radius)
	box.anti_aliasing_size = 0.8
	box.content_margin_left = margin.x
	box.content_margin_right = margin.x
	box.content_margin_top = margin.y
	box.content_margin_bottom = margin.y
	return box


static func _add_text(theme: Theme) -> void:
	theme.set_color(&"font_color", &"Label", Arcane.FOREGROUND)
	_add_label(theme, &"Title", Arcane.DISPLAY, 30, Arcane.FOREGROUND)
	_add_label(theme, &"Heading", Arcane.DISPLAY, 19, Arcane.FOREGROUND)
	_add_label(theme, &"Eyebrow", Arcane.EYEBROW, 12, Arcane.PRIMARY)
	_add_label(theme, &"Muted", Arcane.SANS, 15, Arcane.MUTED_FOREGROUND)
	_add_label(theme, &"Number", Arcane.MONO, 15, Arcane.FOREGROUND)
	_add_label(theme, &"ChoiceValue", Arcane.SANS_STRONG, 15, Arcane.FOREGROUND)
	theme.set_color(&"default_color", &"RichTextLabel", Arcane.FOREGROUND)
	theme.set_font(&"normal_font", &"RichTextLabel", Arcane.SANS)
	theme.set_font(&"bold_font", &"RichTextLabel", Arcane.SANS_STRONG)
	theme.set_font(&"mono_font", &"RichTextLabel", Arcane.MONO)
	theme.set_font(&"italics_font", &"RichTextLabel", Arcane.DISPLAY)
	for size_name: StringName in [&"normal_font_size", &"bold_font_size", &"mono_font_size", &"italics_font_size"]:
		theme.set_font_size(size_name, &"RichTextLabel", 16 if size_name != &"mono_font_size" else 14)
	theme.set_constant(&"line_separation", &"RichTextLabel", 5)
	theme.set_constant(&"table_h_separation", &"RichTextLabel", 34)
	theme.set_constant(&"table_v_separation", &"RichTextLabel", 9)
	theme.set_stylebox(&"focus", &"RichTextLabel", StyleBoxEmpty.new())


static func _add_label(theme: Theme, variation: StringName, font: Font, size: int, color: Color) -> void:
	theme.set_type_variation(variation, &"Label")
	theme.set_font(&"font", variation, font)
	theme.set_font_size(&"font_size", variation, size)
	theme.set_color(&"font_color", variation, color)


static func _add_buttons(theme: Theme) -> void:
	var margin := Vector2(16, 9)
	var outline := surface(Arcane.CARD.lerp(Arcane.INPUT, 0.4), Arcane.INPUT, Arcane.RADIUS_MEDIUM, 1, margin)
	theme.set_stylebox(&"normal", &"Button", outline)
	theme.set_stylebox(&"hover", &"Button", surface(Arcane.SECONDARY, Arcane.INPUT.lightened(0.12), Arcane.RADIUS_MEDIUM, 1, margin))
	var selected := surface(Arcane.CARD.lerp(Arcane.PRIMARY, 0.1), Color(Arcane.PRIMARY, 0.8), Arcane.RADIUS_MEDIUM, 1, margin)
	theme.set_stylebox(&"pressed", &"Button", selected)
	theme.set_stylebox(&"hover_pressed", &"Button", selected)
	theme.set_stylebox(&"disabled", &"Button", surface(Color(Arcane.MUTED, 0.6), Arcane.BORDER, Arcane.RADIUS_MEDIUM, 1, margin))
	theme.set_stylebox(&"focus", &"Button", _focus_ring())
	theme.set_font(&"font", &"Button", Arcane.SANS_STRONG)
	theme.set_font_size(&"font_size", &"Button", 15)
	theme.set_constant(&"h_separation", &"Button", 8)
	theme.set_constant(&"icon_max_width", &"Button", 17)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		theme.set_color(state, &"Button", Arcane.FOREGROUND)
	theme.set_color(&"font_disabled_color", &"Button", Color(Arcane.MUTED_FOREGROUND, 0.7))
	for state: StringName in [&"icon_normal_color", &"icon_hover_color", &"icon_focus_color"]:
		theme.set_color(state, &"Button", Arcane.MUTED_FOREGROUND)
	for state: StringName in [&"icon_pressed_color", &"icon_hover_pressed_color"]:
		theme.set_color(state, &"Button", Arcane.PRIMARY)
	_add_primary_button(theme, margin)
	_add_quiet_button(theme, Vector2(10, 7))


## Gold marks the single most important action, so use it once per view.
static func _add_primary_button(theme: Theme, margin: Vector2) -> void:
	const NAME := &"PrimaryButton"
	theme.set_type_variation(NAME, &"Button")
	theme.set_stylebox(&"normal", NAME, surface(Arcane.PRIMARY, Color.TRANSPARENT, Arcane.RADIUS_MEDIUM, 0, margin))
	var hovered := surface(Arcane.PRIMARY.darkened(0.1), Color.TRANSPARENT, Arcane.RADIUS_MEDIUM, 0, margin)
	theme.set_stylebox(&"hover", NAME, hovered)
	theme.set_stylebox(&"pressed", NAME, hovered)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_focus_color", &"icon_normal_color", &"icon_hover_color", &"icon_pressed_color", &"icon_focus_color"]:
		theme.set_color(state, NAME, Arcane.PRIMARY_FOREGROUND)


## Shows its shape only when pointed at.
static func _add_quiet_button(theme: Theme, margin: Vector2) -> void:
	const NAME := &"QuietButton"
	theme.set_type_variation(NAME, &"Button")
	for state: StringName in [&"normal", &"disabled"]:
		theme.set_stylebox(state, NAME, surface(Color.TRANSPARENT, Color.TRANSPARENT, Arcane.RADIUS_MEDIUM, 0, margin))
	for state: StringName in [&"hover", &"pressed"]:
		theme.set_stylebox(state, NAME, surface(Color(Arcane.INPUT, 0.6), Color.TRANSPARENT, Arcane.RADIUS_MEDIUM, 0, margin))
	theme.set_color(&"font_color", NAME, Arcane.MUTED_FOREGROUND)
	theme.set_color(&"icon_disabled_color", NAME, Color(Arcane.MUTED_FOREGROUND, 0.3))


static func _add_panels(theme: Theme) -> void:
	var card := surface(Arcane.CARD, Arcane.BORDER, Arcane.RADIUS_CARD, 1, Vector2(26, 22))
	card.shadow_color = Color(0, 0, 0, 0.45)
	card.shadow_size = 24
	theme.set_stylebox(&"panel", &"PanelContainer", card)
	theme.set_type_variation(&"Inset", &"PanelContainer")
	theme.set_stylebox(&"panel", &"Inset", surface(Arcane.MUTED, Arcane.BORDER, Arcane.RADIUS_LARGE, 1, Vector2(16, 12)))
	var row := surface(Arcane.MUTED, Arcane.BORDER, Arcane.RADIUS_MEDIUM, 1, Vector2(14, 3))
	row.content_margin_right = 4
	theme.set_type_variation(&"ChoiceRow", &"PanelContainer")
	theme.set_stylebox(&"panel", &"ChoiceRow", row)
	var focused := row.duplicate() as StyleBoxFlat
	focused.border_color = Color(Arcane.PRIMARY, 0.8)
	theme.set_type_variation(&"ChoiceRowFocused", &"PanelContainer")
	theme.set_stylebox(&"panel", &"ChoiceRowFocused", focused)


static func _add_tabs(theme: Theme) -> void:
	var margin := Vector2(15, 8)
	theme.set_stylebox(&"tabbar_background", &"TabContainer", surface(Arcane.MUTED, Color.TRANSPARENT, Arcane.RADIUS_LARGE, 0))
	theme.set_stylebox(&"tab_selected", &"TabContainer", surface(Arcane.MUTED.lerp(Arcane.INPUT, 0.55), Arcane.INPUT.lightened(0.06), Arcane.RADIUS_MEDIUM, 1, margin))
	theme.set_stylebox(&"tab_unselected", &"TabContainer", surface(Color.TRANSPARENT, Color.TRANSPARENT, Arcane.RADIUS_MEDIUM, 0, margin))
	theme.set_stylebox(&"tab_hovered", &"TabContainer", surface(Color(Arcane.INPUT, 0.35), Color.TRANSPARENT, Arcane.RADIUS_MEDIUM, 0, margin))
	theme.set_stylebox(&"tab_focus", &"TabContainer", _focus_ring())
	theme.set_stylebox(&"panel", &"TabContainer", surface(Color.TRANSPARENT, Color.TRANSPARENT, 0, 0, Vector2(2, 18)))
	theme.set_font(&"font", &"TabContainer", Arcane.SANS_STRONG)
	theme.set_font_size(&"font_size", &"TabContainer", 15)
	theme.set_constant(&"side_margin", &"TabContainer", 0)
	theme.set_constant(&"icon_max_width", &"TabContainer", 16)
	theme.set_constant(&"icon_separation", &"TabContainer", 8)
	theme.set_color(&"font_selected_color", &"TabContainer", Arcane.FOREGROUND)
	theme.set_color(&"font_hovered_color", &"TabContainer", Arcane.FOREGROUND)
	theme.set_color(&"font_unselected_color", &"TabContainer", Arcane.MUTED_FOREGROUND)
	theme.set_color(&"icon_selected_color", &"TabContainer", Arcane.PRIMARY)
	theme.set_color(&"icon_hovered_color", &"TabContainer", Arcane.MUTED_FOREGROUND)
	theme.set_color(&"icon_unselected_color", &"TabContainer", Arcane.MUTED_FOREGROUND)
	_add_page_tabs(theme)


## The menu's own tabs, which have the whole width of the screen under them.
static func _add_page_tabs(theme: Theme) -> void:
	const NAME := &"PageTabs"
	theme.set_type_variation(NAME, &"TabContainer")
	theme.set_stylebox(&"tabbar_background", NAME, StyleBoxEmpty.new())
	theme.set_stylebox(&"panel", NAME, surface(Color.TRANSPARENT, Color.TRANSPARENT, 0, 0, Vector2(0, 8)))
	theme.set_constant(&"side_margin", NAME, 18)
	_add_touch_tabs(theme, NAME)


## The same for fingers on a small screen.
static func _add_touch_tabs(theme: Theme, base: StringName) -> void:
	const NAME := &"TouchTabs"
	var margin := Vector2(17, 18)
	theme.set_type_variation(NAME, base)
	theme.set_stylebox(&"tab_selected", NAME, surface(Arcane.MUTED.lerp(Arcane.INPUT, 0.55), Arcane.INPUT.lightened(0.06), Arcane.RADIUS_MEDIUM, 1, margin))
	theme.set_stylebox(&"tab_unselected", NAME, surface(Color.TRANSPARENT, Color.TRANSPARENT, Arcane.RADIUS_MEDIUM, 0, margin))
	theme.set_stylebox(&"tab_hovered", NAME, surface(Color.TRANSPARENT, Color.TRANSPARENT, Arcane.RADIUS_MEDIUM, 0, margin))
	theme.set_font_size(&"font_size", NAME, 20)


static func _add_scrolling(theme: Theme) -> void:
	theme.set_stylebox(&"scroll", &"VScrollBar", surface(Color.TRANSPARENT, Color.TRANSPARENT, 4, 0, Vector2(4, 0)))
	theme.set_stylebox(&"grabber", &"VScrollBar", surface(Arcane.INPUT, Color.TRANSPARENT, 4, 0))
	theme.set_stylebox(&"grabber_highlight", &"VScrollBar", surface(Arcane.INPUT.lightened(0.15), Color.TRANSPARENT, 4, 0))
	theme.set_stylebox(&"grabber_pressed", &"VScrollBar", surface(Arcane.INPUT.lightened(0.25), Color.TRANSPARENT, 4, 0))


static func _focus_ring() -> StyleBoxFlat:
	var ring := surface(Color.TRANSPARENT, Color(Arcane.PRIMARY, 0.55), Arcane.RADIUS_LARGE, 2)
	ring.draw_center = false
	ring.set_expand_margin_all(2)
	return ring


static func _add_sliders(theme: Theme) -> void:
	var groove := Vector2(0, 3)
	theme.set_stylebox(&"slider", &"HSlider", surface(Arcane.INPUT, Color.TRANSPARENT, 3, 0, groove))
	theme.set_stylebox(&"grabber_area", &"HSlider", surface(Color(Arcane.PRIMARY, 0.75), Color.TRANSPARENT, 3, 0, groove))
	theme.set_stylebox(&"grabber_area_highlight", &"HSlider", surface(Arcane.PRIMARY, Color.TRANSPARENT, 3, 0, groove))
	theme.set_icon(&"grabber", &"HSlider", _knob(Arcane.FOREGROUND))
	theme.set_icon(&"grabber_highlight", &"HSlider", _knob(Color.WHITE))
	theme.set_stylebox(&"focus", &"HSlider", StyleBoxEmpty.new())


## A round grip, smooth at its edge.
static func _knob(color: Color) -> Texture2D:
	var fill := Gradient.new()
	fill.set_color(0, color)
	fill.set_color(1, Color(color, 0.0))
	fill.set_offset(0, 0.86)
	fill.set_offset(1, 0.98)
	var knob := GradientTexture2D.new()
	knob.gradient = fill
	knob.fill = GradientTexture2D.FILL_RADIAL
	knob.fill_from = Vector2(0.5, 0.5)
	knob.fill_to = Vector2(1.0, 0.5)
	knob.width = 20
	knob.height = 20
	return knob
