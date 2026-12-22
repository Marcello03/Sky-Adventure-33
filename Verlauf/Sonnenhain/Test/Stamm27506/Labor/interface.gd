extends RefCounted

static func panel(color: String, border: String, radius := 12) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(color)
	box.border_color = Color(border)
	box.set_border_width_all(2)
	box.set_corner_radius_all(radius)
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 10
	box.content_margin_bottom = 10
	return box

static func theme() -> Theme:
	var result := Theme.new()
	result.default_font_size = 17
	result.set_stylebox("normal", "Button", panel("#243e40", "#5a7770", 8))
	result.set_stylebox("hover", "Button", panel("#3b5954", "#f1c58a", 8))
	result.set_stylebox("pressed", "Button", panel("#2a4947", "#f1c58a", 8))
	result.set_stylebox("disabled", "Button", panel("#263438", "#435651", 8))
	result.set_stylebox("panel", "PanelContainer", panel("#1b2c30", "#a88e64"))
	result.set_color("font_color", "Label", Color("#fff1d7"))
	return result

static func overlay(parent: Node, backdrop := Color("#142938dd")) -> CenterContainer:
	var layer := CanvasLayer.new()
	layer.layer = 10
	parent.add_child(layer)
	var tint := ColorRect.new()
	tint.color = backdrop
	layer.add_child(tint)
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.theme = theme()
	tint.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return center

static func title(parent: Node, value: String, size := 24) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	parent.add_child(label)
	return label

static func button(parent: Node, value: String, action: Callable, icon: Texture2D = null) -> Button:
	var control := Button.new()
	control.text = value
	control.icon = icon
	control.pressed.connect(action)
	parent.add_child(control)
	return control

static func card(parent: Node) -> VBoxContainer:
	var frame := PanelContainer.new()
	parent.add_child(frame)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 11)
	frame.add_child(list)
	return list
