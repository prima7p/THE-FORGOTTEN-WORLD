class_name UIThemeHelper
extends RefCounted


static func make_panel_style(
	bg: Color = Color(0.28, 0.19, 0.12, 0.94),
	border: Color = Color(0.76, 0.56, 0.30, 1.0),
	border_w: int = 2,
	pad: int = 12
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(5)
	sb.shadow_color = Color(0.05, 0.03, 0.02, 0.45)
	sb.shadow_size = 4
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = pad
	sb.content_margin_bottom = pad
	return sb


static func style_button(btn: Button, accent: Color = Color(0.84, 0.64, 0.34, 1.0)) -> void:
	var normal := make_panel_style(Color(0.36, 0.24, 0.15, 0.96), accent, 2, 8)
	var hover := make_panel_style(Color(0.48, 0.33, 0.20, 0.98), Color(1.0, 0.88, 0.52, 1.0), 2, 8)
	var pressed := make_panel_style(Color(0.24, 0.16, 0.10, 1.0), accent, 2, 8)
	var disabled := make_panel_style(Color(0.22, 0.18, 0.15, 0.7), Color(0.45, 0.38, 0.32, 0.8), 1, 8)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.add_theme_color_override("font_color", Color(0.99, 0.95, 0.84))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.72))
	btn.add_theme_color_override("font_disabled_color", Color(0.65, 0.58, 0.5))
