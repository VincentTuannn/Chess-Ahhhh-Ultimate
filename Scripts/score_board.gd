# score_board.gd
# Displays captured pieces and material advantage for both sides.

class_name ScoreBoard
extends Control

const PIECE_TEXTURES = {
	-1: preload("res://Assets/black_pawn.png"),
	-2: preload("res://Assets/black_knight.png"),
	-3: preload("res://Assets/black_bishop.png"),
	-4: preload("res://Assets/black_rook.png"),
	-5: preload("res://Assets/black_queen.png"),
	1: preload("res://Assets/white_pawn.png"),
	2: preload("res://Assets/white_knight.png"),
	3: preload("res://Assets/white_bishop.png"),
	4: preload("res://Assets/white_rook.png"),
	5: preload("res://Assets/white_queen.png"),
}

var white_captured_box: HBoxContainer
var black_captured_box: HBoxContainer
var white_score_lbl: Label
var black_score_lbl: Label
var advantage_lbl: Label
var wins_lbl: Label

func _ready():
	_build_ui()
	GameManager.capture_updated.connect(_refresh)
	_refresh()

func _build_ui():
	# Panel
	var panel = PanelContainer.new()
	var ps = StyleBoxFlat.new()
	ps.bg_color = Color(0.28, 0.22, 0.18, 0.94)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		ps.set(c, 8)
	ps.content_margin_left = 14; ps.content_margin_right = 14
	ps.content_margin_top = 10; ps.content_margin_bottom = 10
	ps.border_width_left = 1; ps.border_width_right = 1
	ps.border_width_top = 1; ps.border_width_bottom = 1
	ps.border_color = Color(0.55, 0.45, 0.3, 0.7)
	panel.add_theme_stylebox_override("panel", ps)
	add_child(panel)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	# Title
	var t = Label.new()
	t.text = "⚔ BẢNG ĐIỂM"
	t.add_theme_font_size_override("font_size", 15)
	t.add_theme_color_override("font_color", Color(0.9, 0.78, 0.45))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(t)

	var sep = HSeparator.new()
	vbox.add_child(sep)

	# White section
	var ws = _player_section("♔ Trắng", true)
	vbox.add_child(ws)

	# Black section
	var bs = _player_section("♚ Đen", false)
	vbox.add_child(bs)

	var sep2 = HSeparator.new()
	vbox.add_child(sep2)

	# Advantage
	advantage_lbl = Label.new()
	advantage_lbl.add_theme_font_size_override("font_size", 13)
	advantage_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(advantage_lbl)

	# Wins
	wins_lbl = Label.new()
	wins_lbl.add_theme_font_size_override("font_size", 11)
	wins_lbl.add_theme_color_override("font_color", Color(0.5, 0.5, 0.55))
	wins_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(wins_lbl)

func _player_section(title: String, is_white: bool) -> VBoxContainer:
	var sec = VBoxContainer.new()
	sec.add_theme_constant_override("separation", 2)

	var hdr = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	sec.add_child(hdr)

	var nl = Label.new()
	nl.text = title
	nl.add_theme_font_size_override("font_size", 14)
	nl.add_theme_color_override("font_color", Color(1, 1, 0.95) if is_white else Color(0.12, 0.1, 0.08))
	hdr.add_child(nl)

	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(spacer)

	var sl = Label.new()
	sl.add_theme_font_size_override("font_size", 14)
	sl.add_theme_color_override("font_color", Color(0.4, 0.85, 0.4))
	hdr.add_child(sl)

	var cap = HBoxContainer.new()
	cap.add_theme_constant_override("separation", 0)
	sec.add_child(cap)

	if is_white:
		white_score_lbl = sl
		white_captured_box = cap
	else:
		black_score_lbl = sl
		black_captured_box = cap

	return sec

func _refresh():
	_show_captures(white_captured_box, GameManager.white_captured)
	_show_captures(black_captured_box, GameManager.black_captured)

	var ws = GameManager.get_white_score()
	var bs = GameManager.get_black_score()
	white_score_lbl.text = "+%d" % ws if ws > 0 else ""
	black_score_lbl.text = "+%d" % bs if bs > 0 else ""

	var adv = GameManager.get_material_advantage()
	if adv > 0:
		advantage_lbl.text = "Trắng dẫn +%d" % adv
		advantage_lbl.add_theme_color_override("font_color", Color(0.5, 0.9, 0.5))
	elif adv < 0:
		advantage_lbl.text = "Đen dẫn +%d" % abs(adv)
		advantage_lbl.add_theme_color_override("font_color", Color(0.9, 0.5, 0.5))
	else:
		advantage_lbl.text = "Cân bằng"
		advantage_lbl.add_theme_color_override("font_color", Color(0.65, 0.65, 0.65))

	wins_lbl.text = "Thắng — Trắng: %d | Đen: %d | Hòa: %d" % [
		GameManager.white_wins, GameManager.black_wins, GameManager.draws]

func _show_captures(container: HBoxContainer, pieces: Array):
	for ch in container.get_children():
		ch.queue_free()

	# Sort by value (high value first)
	var sorted_pieces = pieces.duplicate()
	sorted_pieces.sort_custom(func(a, b): return abs(a) > abs(b))

	for pv in sorted_pieces:
		if PIECE_TEXTURES.has(pv):
			var tex_rect = TextureRect.new()
			tex_rect.texture = PIECE_TEXTURES[pv]
			tex_rect.custom_minimum_size = Vector2(20, 20)
			tex_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
			tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			container.add_child(tex_rect)
