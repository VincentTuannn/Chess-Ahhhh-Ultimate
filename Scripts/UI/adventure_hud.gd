# adventure_hud.gd
# Full-width top bar for Adventure mode only.
# Shows: Stage name | Score Progress Bar | Mana Pips | Moves | Gold

class_name AdventureHUD
extends Control

var stage_lbl: Label
var score_lbl: Label
var progress_bar: ProgressBar
var mana_pips_hbox: HBoxContainer
var moves_lbl: Label
var gold_lbl: Label
var combo_flash: Label

func _ready():
	_build_ui()

func _build_ui():
	set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	custom_minimum_size = Vector2(0, 58)

	var bg = StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.07, 0.12, 0.96)
	bg.border_width_bottom = 2
	bg.border_color = Color(0.85, 0.7, 0.35, 0.5)
	var bg_panel = PanelContainer.new()
	bg_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_panel.add_theme_stylebox_override("panel", bg)
	add_child(bg_panel)

	var hbox = HBoxContainer.new()
	hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 16)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	bg_panel.add_child(hbox)

	# ── Stage name ─────────────────────────────────
	stage_lbl = Label.new()
	stage_lbl.add_theme_font_size_override("font_size", 13)
	stage_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.4))
	stage_lbl.custom_minimum_size = Vector2(180, 0)
	stage_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hbox.add_child(stage_lbl)

	# ── Score section ──────────────────────────────
	var score_vbox = VBoxContainer.new()
	score_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	score_vbox.add_theme_constant_override("separation", 3)
	hbox.add_child(score_vbox)

	score_lbl = Label.new()
	score_lbl.add_theme_font_size_override("font_size", 11)
	score_lbl.add_theme_color_override("font_color", Color(0.8, 0.8, 0.85))
	score_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_vbox.add_child(score_lbl)

	progress_bar = ProgressBar.new()
	progress_bar.custom_minimum_size = Vector2(0, 14)
	progress_bar.show_percentage = false

	var bg_style = StyleBoxFlat.new()
	bg_style.bg_color = Color(0.14, 0.14, 0.2)
	for c in ["corner_radius_top_left","corner_radius_top_right","corner_radius_bottom_left","corner_radius_bottom_right"]:
		bg_style.set(c, 4)
	progress_bar.add_theme_stylebox_override("background", bg_style)

	var fill_style = StyleBoxFlat.new()
	fill_style.bg_color = Color(0.3, 0.75, 0.4)
	for c in ["corner_radius_top_left","corner_radius_top_right","corner_radius_bottom_left","corner_radius_bottom_right"]:
		fill_style.set(c, 4)
	progress_bar.add_theme_stylebox_override("fill", fill_style)
	score_vbox.add_child(progress_bar)

	# ── Moves ──────────────────────────────────────
	var moves_vbox = VBoxContainer.new()
	moves_vbox.add_theme_constant_override("separation", 2)
	hbox.add_child(moves_vbox)

	var moves_icon = Label.new()
	moves_icon.text = "⏱"
	moves_icon.add_theme_font_size_override("font_size", 18)
	moves_icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	moves_vbox.add_child(moves_icon)

	moves_lbl = Label.new()
	moves_lbl.add_theme_font_size_override("font_size", 12)
	moves_lbl.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0))
	moves_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	moves_vbox.add_child(moves_lbl)

	# ── Mana ───────────────────────────────────────
	var mana_vbox = VBoxContainer.new()
	mana_vbox.add_theme_constant_override("separation", 2)
	hbox.add_child(mana_vbox)

	var mana_title = Label.new()
	mana_title.text = "⚡ MANA"
	mana_title.add_theme_font_size_override("font_size", 10)
	mana_title.add_theme_color_override("font_color", Color(0.5, 0.8, 1.0))
	mana_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mana_vbox.add_child(mana_title)

	mana_pips_hbox = HBoxContainer.new()
	mana_pips_hbox.add_theme_constant_override("separation", 5)
	mana_pips_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	mana_vbox.add_child(mana_pips_hbox)

	# ── Gold ───────────────────────────────────────
	gold_lbl = Label.new()
	gold_lbl.add_theme_font_size_override("font_size", 14)
	gold_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.3))
	gold_lbl.custom_minimum_size = Vector2(80, 0)
	gold_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hbox.add_child(gold_lbl)

	# ── Combo flash ────────────────────────────────
	combo_flash = Label.new()
	combo_flash.add_theme_font_size_override("font_size", 13)
	combo_flash.add_theme_color_override("font_color", Color(1.0, 0.8, 0.3))
	combo_flash.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combo_flash.modulate.a = 0.0
	combo_flash.custom_minimum_size = Vector2(160, 0)
	hbox.add_child(combo_flash)

func update_display(round_mgr: RoundManager):
	var rd = round_mgr.current_round
	if GameManager.game_mode == GameManager.GameMode.ADVENTURE:
		stage_lbl.text = "🗺️ %s" % rd.blind_name
	else:
		stage_lbl.text = "Màn %d" % rd.round_number

	score_lbl.text = "%d / %d" % [round_mgr.current_score, rd.target_score]
	progress_bar.max_value = rd.target_score
	progress_bar.value = min(round_mgr.current_score, rd.target_score)
	moves_lbl.text = "%d / %d" % [round_mgr.moves_remaining(), rd.max_moves]
	gold_lbl.text = "💰 %d" % round_mgr.gold

	# Color progress fill based on percent
	var fill = progress_bar.get_theme_stylebox("fill") as StyleBoxFlat
	if fill:
		var pct = float(round_mgr.current_score) / max(1, rd.target_score)
		if pct >= 1.0:
			fill.bg_color = Color(0.2, 1.0, 0.4)
		elif pct >= 0.6:
			fill.bg_color = Color(0.3, 0.8, 0.4)
		elif pct >= 0.3:
			fill.bg_color = Color(0.85, 0.7, 0.2)
		else:
			fill.bg_color = Color(0.85, 0.3, 0.2)

func update_mana(mana: int, max_mana: int):
	for ch in mana_pips_hbox.get_children():
		ch.queue_free()
	for i in max_mana:
		var pip = PanelContainer.new()
		pip.custom_minimum_size = Vector2(18, 18)
		var ps = StyleBoxFlat.new()
		ps.bg_color = Color(0.15, 0.6, 1.0) if i < mana else Color(0.15, 0.15, 0.22)
		for c in ["corner_radius_top_left","corner_radius_top_right","corner_radius_bottom_left","corner_radius_bottom_right"]:
			ps.set(c, 9)
		if i < mana:
			ps.border_width_left = 1; ps.border_width_right = 1
			ps.border_width_top = 1; ps.border_width_bottom = 1
			ps.border_color = Color(0.4, 0.85, 1.0, 0.8)
		pip.add_theme_stylebox_override("panel", ps)
		mana_pips_hbox.add_child(pip)

func show_combo(chips: int, mult: float, total: int):
	combo_flash.text = "⚡%d × %.1f = %d" % [chips, mult, total]
	combo_flash.modulate.a = 1.0
	var tw = combo_flash.create_tween()
	tw.tween_interval(1.8)
	tw.tween_property(combo_flash, "modulate:a", 0.0, 0.4)
