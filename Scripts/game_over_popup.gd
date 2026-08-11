# game_over_popup.gd
# Full-screen overlay popup shown on checkmate or stalemate.

class_name GameOverPopup
extends Control

var result_title: Label
var result_detail: Label
var score_summary: Label
var continue_btn: Button
var menu_btn: Button

signal new_game_requested
signal menu_requested

func _ready():
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()

func _build_ui():
	# Semi-transparent overlay
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.7)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)

	# Center container
	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	# Panel
	var panel = PanelContainer.new()
	var ps = StyleBoxFlat.new()
	ps.bg_color = Color(0.13, 0.12, 0.16)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		ps.set(c, 16)
	ps.content_margin_left = 50; ps.content_margin_right = 50
	ps.content_margin_top = 40; ps.content_margin_bottom = 40
	ps.border_width_left = 2; ps.border_width_right = 2
	ps.border_width_top = 2; ps.border_width_bottom = 2
	ps.border_color = Color(0.85, 0.7, 0.35, 0.7)
	panel.add_theme_stylebox_override("panel", ps)
	center.add_child(panel)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)

	# Result title
	result_title = Label.new()
	result_title.add_theme_font_size_override("font_size", 42)
	result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(result_title)

	# Result detail
	result_detail = Label.new()
	result_detail.add_theme_font_size_override("font_size", 20)
	result_detail.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75))
	result_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(result_detail)

	# Score summary
	score_summary = Label.new()
	score_summary.add_theme_font_size_override("font_size", 16)
	score_summary.add_theme_color_override("font_color", Color(0.6, 0.6, 0.65))
	score_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(score_summary)

	# Spacer
	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(0, 10)
	vbox.add_child(spacer)

	# Buttons
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 20)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(hbox)

	continue_btn = _make_btn("♟  Ván Mới", Vector2(180, 50),
		Color(0.18, 0.52, 0.33), Color(0.22, 0.62, 0.38))
	continue_btn.pressed.connect(func(): new_game_requested.emit())
	hbox.add_child(continue_btn)

	menu_btn = _make_btn("Về Menu", Vector2(160, 50),
		Color(0.35, 0.3, 0.25), Color(0.45, 0.38, 0.3))
	menu_btn.pressed.connect(func(): menu_requested.emit())
	hbox.add_child(menu_btn)

func show_result(winner: String, is_checkmate: bool):
	if is_checkmate:
		result_title.text = "♚  CHIẾU HẾT!  ♚"
		result_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
		if winner == "white":
			result_detail.text = "Bên Trắng thắng!"
			continue_btn.text = "♟  Ván Mới"
		else:
			result_detail.text = "Bên Đen thắng!"
			continue_btn.text = "♟  Ván Mới"
	else:
		result_title.text = "⚖  HÒA CỜ!  ⚖"
		result_title.add_theme_color_override("font_color", Color(0.7, 0.75, 0.85))
		result_detail.text = "Ván đấu hòa — Stalemate"
		continue_btn.text = "♟  Ván Mới"

	score_summary.text = "Tổng — Trắng: %d  |  Đen: %d  |  Hòa: %d" % [
		GameManager.white_wins, GameManager.black_wins, GameManager.draws]

	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP

func hide_popup():
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _make_btn(text: String, min_size: Vector2, col: Color, hover_col: Color) -> Button:
	var btn = Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size

	var sn = StyleBoxFlat.new()
	sn.bg_color = col
	for prop in ["corner_radius_top_left","corner_radius_top_right",
				  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		sn.set(prop, 10)
	sn.content_margin_left = 16; sn.content_margin_right = 16
	sn.content_margin_top = 8; sn.content_margin_bottom = 8

	var sh = sn.duplicate(); sh.bg_color = hover_col
	var sp = sn.duplicate(); sp.bg_color = col.darkened(0.2)

	btn.add_theme_stylebox_override("normal", sn)
	btn.add_theme_stylebox_override("hover", sh)
	btn.add_theme_stylebox_override("pressed", sp)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", Color.WHITE)
	return btn
