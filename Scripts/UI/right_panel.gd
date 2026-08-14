# right_panel.gd
# Right sidebar panel for Adventure Mode only.
# Displays: Chips × Mult = Total formula, combo log, guide button.

class_name RightPanel
extends Control

const PANEL_W = 185.0
const MAX_LOG = 5

var chips_lbl: Label
var mult_lbl: Label
var total_lbl: Label
var combo_log_vbox: VBoxContainer
var log_entries: Array = []
var guide_panel: PanelContainer
var guide_toggle_btn: Button

func _ready():
	_build_ui()

func _build_ui():
	custom_minimum_size = Vector2(PANEL_W, 0)

	var bg = StyleBoxFlat.new()
	bg.bg_color = Color(0.07, 0.07, 0.11, 0.95)
	bg.border_width_left = 1
	bg.border_color = Color(0.85, 0.7, 0.35, 0.35)
	bg.content_margin_left = 10; bg.content_margin_right = 10
	bg.content_margin_top = 10; bg.content_margin_bottom = 10
	var bg_panel = PanelContainer.new()
	bg_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_panel.add_theme_stylebox_override("panel", bg)
	add_child(bg_panel)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	bg_panel.add_child(vbox)

	# ── Score formula section ──────────────────────
	var score_title = Label.new()
	score_title.text = "🔢 ĐIỂM COMBO"
	score_title.add_theme_font_size_override("font_size", 10)
	score_title.add_theme_color_override("font_color", Color(0.7, 0.65, 0.5))
	vbox.add_child(score_title)

	# Chips box
	var chips_box = _make_formula_box("💥 CHIPS", Color(0.2, 0.5, 1.0, 0.25), Color(0.5, 0.8, 1.0))
	vbox.add_child(chips_box)
	chips_lbl = chips_box.get_child(0).get_child(1) as Label

	# × symbol
	var x_lbl = Label.new()
	x_lbl.text = "×"
	x_lbl.add_theme_font_size_override("font_size", 18)
	x_lbl.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	x_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(x_lbl)

	# Mult box
	var mult_box = _make_formula_box("🔴 MULT", Color(0.8, 0.2, 0.2, 0.25), Color(1.0, 0.5, 0.4))
	vbox.add_child(mult_box)
	mult_lbl = mult_box.get_child(0).get_child(1) as Label

	# = total
	var total_sep = HSeparator.new()
	vbox.add_child(total_sep)

	total_lbl = Label.new()
	total_lbl.text = "= 0"
	total_lbl.add_theme_font_size_override("font_size", 20)
	total_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.4))
	total_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(total_lbl)

	# ── Combo log ──────────────────────────────────
	var sep = HSeparator.new()
	vbox.add_child(sep)

	var log_title = Label.new()
	log_title.text = "📜 LỊCH SỬ COMBO"
	log_title.add_theme_font_size_override("font_size", 10)
	log_title.add_theme_color_override("font_color", Color(0.7, 0.65, 0.5))
	vbox.add_child(log_title)

	combo_log_vbox = VBoxContainer.new()
	combo_log_vbox.add_theme_constant_override("separation", 2)
	vbox.add_child(combo_log_vbox)

	# ── Spacer to push guide to bottom ────────────
	var spacer = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(spacer)

	# ── Guide Section ──────────────────────────────
	var guide_sep = HSeparator.new()
	vbox.add_child(guide_sep)

	guide_toggle_btn = Button.new()
	guide_toggle_btn.text = "📖 Xem Hướng Dẫn"
	guide_toggle_btn.add_theme_font_size_override("font_size", 10)
	var gts = StyleBoxFlat.new()
	gts.bg_color = Color(0.12, 0.11, 0.18, 0.9)
	for c in ["corner_radius_top_left","corner_radius_top_right","corner_radius_bottom_left","corner_radius_bottom_right"]:
		gts.set(c, 6)
	gts.border_width_left = 1; gts.border_width_right = 1
	gts.border_width_top = 1; gts.border_width_bottom = 1
	gts.border_color = Color(0.85, 0.7, 0.35, 0.4)
	guide_toggle_btn.add_theme_stylebox_override("normal", gts)
	guide_toggle_btn.add_theme_stylebox_override("hover", gts.duplicate())
	guide_toggle_btn.get_theme_stylebox("hover").bg_color = Color(0.18, 0.16, 0.25, 0.9)
	guide_toggle_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	guide_toggle_btn.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
	vbox.add_child(guide_toggle_btn)

	# Guide content (collapsed by default)
	guide_panel = PanelContainer.new()
	guide_panel.visible = false
	var gps = StyleBoxFlat.new()
	gps.bg_color = Color(0.08, 0.08, 0.12, 0.95)
	gps.content_margin_left = 8; gps.content_margin_right = 8
	gps.content_margin_top = 6; gps.content_margin_bottom = 6
	guide_panel.add_theme_stylebox_override("panel", gps)
	vbox.add_child(guide_panel)

	var guide_scroll = ScrollContainer.new()
	guide_scroll.custom_minimum_size = Vector2(0, 180)
	guide_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	guide_panel.add_child(guide_scroll)

	var guide_rtl = RichTextLabel.new()
	guide_rtl.bbcode_enabled = true
	guide_rtl.add_theme_font_size_override("normal_font_size", 9)
	guide_rtl.add_theme_font_size_override("bold_font_size", 9)
	guide_rtl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guide_rtl.text = _build_guide_text()
	guide_scroll.add_child(guide_rtl)

	guide_toggle_btn.pressed.connect(func():
		guide_panel.visible = not guide_panel.visible
		guide_toggle_btn.text = "📖 Đóng Hướng Dẫn" if guide_panel.visible else "📖 Xem Hướng Dẫn"
	)

func _make_formula_box(title: String, bg_col: Color, num_col: Color) -> PanelContainer:
	var pc = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = bg_col
	for c in ["corner_radius_top_left","corner_radius_top_right","corner_radius_bottom_left","corner_radius_bottom_right"]:
		style.set(c, 6)
	style.content_margin_left = 8; style.content_margin_right = 8
	style.content_margin_top = 4; style.content_margin_bottom = 4
	pc.add_theme_stylebox_override("panel", style)

	var inner = VBoxContainer.new()
	inner.add_theme_constant_override("separation", 1)
	pc.add_child(inner)

	var title_lbl = Label.new()
	title_lbl.text = title
	title_lbl.add_theme_font_size_override("font_size", 9)
	title_lbl.add_theme_color_override("font_color", Color(0.7, 0.7, 0.75))
	inner.add_child(title_lbl)

	var num_lbl = Label.new()
	num_lbl.text = "0"
	num_lbl.add_theme_font_size_override("font_size", 22)
	num_lbl.add_theme_color_override("font_color", num_col)
	num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inner.add_child(num_lbl)

	return pc

func show_combo(chips: int, mult: float, total: int):
	# Update formula display with bounce animation
	chips_lbl.text = str(chips)
	mult_lbl.text = "%.1f" % mult
	total_lbl.text = "= %d" % total

	# Animate total_lbl bounce
	var tw = total_lbl.create_tween()
	tw.tween_property(total_lbl, "scale", Vector2(1.3, 1.3), 0.1)
	tw.tween_property(total_lbl, "scale", Vector2(1.0, 1.0), 0.15)

	# Add to log
	var entry = "+%d × %.1f = %d" % [chips, mult, total]
	log_entries.push_front(entry)
	if log_entries.size() > MAX_LOG:
		log_entries.pop_back()
	_refresh_log()

func _refresh_log():
	for ch in combo_log_vbox.get_children():
		ch.queue_free()
	for i in log_entries.size():
		var lbl = Label.new()
		lbl.text = log_entries[i]
		var alpha = 1.0 - i * 0.18
		lbl.add_theme_color_override("font_color", Color(0.9, 0.85, 0.5, alpha))
		lbl.add_theme_font_size_override("font_size", 10)
		combo_log_vbox.add_child(lbl)

func _build_guide_text() -> String:
	return "[color=#d8c280][b]⚔️ LÍNH ĐÁNH THUÊ[/b][/color]\n" + \
		"[b]• Pháo[/b]: Đi như Xe, ăn phải nhảy qua 1 quân.\n" + \
		"[b]• Sĩ[/b]: Đi chéo 1 ô.\n" + \
		"[b]• Mã XQ[/b]: Đi chữ L, bị cản chân.\n" + \
		"[b]• Đá Vây[/b]: Vây 4 phía để tiêu diệt.\n" + \
		"[b]• Tướng Bạc[/b]: Đi tiến hoặc chéo (5 hướng).\n" + \
		"[b]• Long Vương[/b]: Đi Xe + Vua, ăn → nhận thẻ triệu hồi.\n\n" + \
		"[color=#66ccff][b]🃏 PHÉP BÀI[/b][/color]\n" + \
		"[b]• 10 Bích (0⚡)[/b]: Xe/Mã ăn → +50 Chips.\n" + \
		"[b]• Át Cơ (1⚡)[/b]: Hồi 1 lượt đi.\n" + \
		"[b]• Đầm Tép (1⚡)[/b]: Hậu đi thêm 1 lần.\n" + \
		"[b]• Lá +2 (1⚡)[/b]: Đi 2 nước liên tiếp.\n" + \
		"[b]• Lá Skip (2⚡)[/b]: Đóng băng toàn bộ địch 1 lượt.\n" + \
		"[b]• Hố Đen (3⚡)[/b]: Phá ô + khóa 3 lượt.\n" + \
		"[b]• Tái Sinh (2⚡)[/b]: Hồi sinh quân vừa mất.\n" + \
		"[b]• Bẫy Sập (1⚡)[/b]: Đặt bẫy ẩn tiêu diệt địch."
