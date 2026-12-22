extends RefCounted

const FONT := preload("res://art/atlas/BricolageGrotesque.ttf")
const TEXTURES := {
	"belt": preload("res://art/voyage/belt.png"),
	"folio": preload("res://art/atlas/folio.png"),
	"well": preload("res://art/atlas/well.png"),
	"slot": preload("res://art/atlas/slot.png"),
	"selected": preload("res://art/atlas/selected.png"),
	"action": preload("res://art/atlas/action.png"),
	"disabled": preload("res://art/atlas/disabled.png")
}

static func relief(texture: String, border: float, horizontal: float, vertical: float) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = TEXTURES[texture]
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_texture_margin(side, border)
		style.set_content_margin(side, horizontal if side in [SIDE_LEFT, SIDE_RIGHT] else vertical)
	return style

static func apply_button(button: Button, kind := "slot", compact := false) -> void:
	var margin := 8.0 if compact else 13.0
	var margin_y := 4.0 if compact else 8.0
	button.add_theme_stylebox_override("normal", relief(kind, 13, margin, margin_y))
	button.add_theme_stylebox_override("hover", relief("selected", 13, margin, margin_y))
	button.add_theme_stylebox_override("pressed", relief("action", 13, margin, margin_y))
	button.add_theme_stylebox_override("disabled", relief("disabled", 13, margin, margin_y))
	button.add_theme_color_override("font_color", Color("#fbebce"))
	button.add_theme_color_override("font_disabled_color", Color("#baa990"))

static func set_frame(container: PanelContainer, kind: String) -> void:
	container.add_theme_stylebox_override("panel", relief(kind, 18, 22 if kind == "folio" else 14, 16 if kind == "folio" else 12))

static func display(label: Label, color := Color("#f8e8b6")) -> void:
	label.add_theme_font_override("font", FONT)
	label.add_theme_color_override("font_color", color)

static func picture(parent: Node, asset: Texture2D, dimensions: Vector2) -> TextureRect:
	var image := TextureRect.new()
	image.texture = asset
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.custom_minimum_size = dimensions
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(image)
	return image

static func slot_text(parent: Control, amount: String, at: Vector2, size: int) -> Label:
	var label := Label.new()
	label.text = amount
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.position = at
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color("#f4eee0"))
	label.add_theme_color_override("font_outline_color", Color("#211613"))
	label.add_theme_constant_override("outline_size", 4)
	parent.add_child(label)
	return label
