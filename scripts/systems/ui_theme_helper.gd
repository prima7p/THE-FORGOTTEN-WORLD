class_name UIThemeHelper
extends RefCounted


static func make_panel_style(
	bg: Color = Color(0.09, 0.1, 0.15, 0.95),
	border: Color = Color(0.86, 0.72, 0.36, 1.0),
	border_w: int = 2,
	pad: int = 12
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = pad
	sb.content_margin_bottom = pad
	return sb


static func style_button(btn: Button, accent: Color = Color(0.86, 0.72, 0.36, 1.0)) -> void:
	var normal := make_panel_style(Color(0.15, 0.17, 0.25, 0.96), accent, 2, 8)
	var hover := make_panel_style(Color(0.23, 0.26, 0.38, 0.98), Color(1.0, 0.9, 0.55, 1.0), 2, 8)
	var pressed := make_panel_style(Color(0.11, 0.13, 0.19, 1.0), accent, 2, 8)
	var disabled := make_panel_style(Color(0.12, 0.12, 0.15, 0.7), Color(0.38, 0.38, 0.44, 0.8), 1, 8)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.add_theme_color_override("font_color", Color(0.97, 0.95, 0.86))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.72))
	btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.55, 0.6))
