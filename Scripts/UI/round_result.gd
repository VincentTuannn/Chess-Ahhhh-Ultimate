# round_result.gd
# Full-screen overlay for round win/lose/checkmate results.

class_name RoundResult
extends Control

signal continue_pressed
signal retry_pressed
signal menu_pressed

var title_lbl: Label
var detail_lbl: Label
var score_lbl: Label
var gold_lbl: Label
var btn_continue: Button
var btn_retry: Button
var btn_menu: Button

func _ready():
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()

func _build_ui():
	# Overlay
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.75)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)

	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel = PanelContainer.new()
	var ps = StyleBoxFlat.new()
	ps.bg_color = Color(0.12, 0.11, 0.16)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		ps.set(c, 16)
	ps.content_margin_left = 60; ps.content_margin_right = 60
	ps.content_margin_top = 40; ps.content_margin_bottom = 40
	ps.border_width_left = 2; ps.border_width_right = 2
	ps.border_width_top = 2; ps.border_width_bottom = 2
	ps.border_color = Color(0.85, 0.7, 0.35, 0.7)
	panel.add_theme_stylebox_override("panel", ps)
	center.add_child(panel)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)

	title_lbl = Label.new()
	title_lbl.add_theme_font_size_override("font_size", 38)
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title_lbl)

	detail_lbl = Label.new()
	detail_lbl.add_theme_font_size_override("font_size", 18)
	detail_lbl.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75))
	detail_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(detail_lbl)

	score_lbl = Label.new()
	score_lbl.add_theme_font_size_override("font_size", 22)
	score_lbl.add_theme_color_override("font_color", Color(0.4, 0.85, 0.4))
	score_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(score_lbl)

	gold_lbl = Label.new()
	gold_lbl.add_theme_font_size_override("font_size", 16)
	gold_lbl.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
	gold_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(gold_lbl)

	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	vbox.add_child(spacer)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(hbox)

	btn_continue = _btn("▶  Màn Tiếp", Vector2(180, 48),
		Color(0.18, 0.52, 0.33), Color(0.22, 0.62, 0.38))
	btn_continue.pressed.connect(func(): continue_pressed.emit())
	hbox.add_child(btn_continue)

	btn_retry = _btn("↻  Chơi Lại", Vector2(170, 48),
		Color(0.5, 0.35, 0.15), Color(0.6, 0.42, 0.18))
	btn_retry.pressed.connect(func(): retry_pressed.emit())
	hbox.add_child(btn_retry)

	btn_menu = _btn("Về Menu", Vector2(140, 48),
		Color(0.35, 0.28, 0.25), Color(0.45, 0.35, 0.3))
	btn_menu.pressed.connect(func(): menu_pressed.emit())
	hbox.add_child(btn_menu)

func show_win(round_mgr: RoundManager):
	title_lbl.text = "✦  ROUND CLEARED!  ✦"
	title_lbl.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
	var rd = round_mgr.current_round
	detail_lbl.text = "%s — Màn %d hoàn thành!" % [rd.blind_name, rd.round_number]
	score_lbl.text = "Điểm: %d / %d" % [round_mgr.current_score, rd.target_score]
	gold_lbl.text = "🪙 Vàng: %d" % round_mgr.gold
	btn_continue.visible = true
	btn_retry.visible = false
	_show()

func show_lose(round_mgr: RoundManager, reason: String):
	title_lbl.text = "✖  GAME OVER  ✖"
	title_lbl.add_theme_color_override("font_color", Color(0.9, 0.3, 0.3))
	detail_lbl.text = reason
	score_lbl.text = "Điểm: %d / %d" % [round_mgr.current_score, round_mgr.current_round.target_score]
	gold_lbl.text = "Tổng màn đã qua: %d" % round_mgr.total_rounds_won
	btn_continue.visible = false
	btn_retry.visible = true
	_show()

func show_checkmate_win(round_mgr: RoundManager):
	title_lbl.text = "♚  CHIẾU HẾT!  ♚"
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
	detail_lbl.text = "Bonus x5 điểm! ROUND CLEARED!"
	score_lbl.text = "Điểm: %d / %d" % [round_mgr.current_score, round_mgr.current_round.target_score]
	gold_lbl.text = "🪙 Vàng: %d" % round_mgr.gold
	btn_continue.visible = true
	btn_retry.visible = false
	_show()

func _show():
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP

func hide_result():
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _btn(text: String, sz: Vector2, col: Color, hcol: Color) -> Button:
	var b = Button.new()
	b.text = text; b.custom_minimum_size = sz
	var sn = StyleBoxFlat.new(); sn.bg_color = col
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		sn.set(c, 10)
	sn.content_margin_left = 14; sn.content_margin_right = 14
	sn.content_margin_top = 8; sn.content_margin_bottom = 8
	var sh = sn.duplicate(); sh.bg_color = hcol
	var sp = sn.duplicate(); sp.bg_color = col.darkened(0.2)
	b.add_theme_stylebox_override("normal", sn)
	b.add_theme_stylebox_override("hover", sh)
	b.add_theme_stylebox_override("pressed", sp)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_font_size_override("font_size", 16)
	b.add_theme_color_override("font_color", Color.WHITE)
	return b
