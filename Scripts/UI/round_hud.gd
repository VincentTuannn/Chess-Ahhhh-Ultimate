# round_hud.gd
# HUD overlay showing round info, score progress, moves remaining, and mana tracker.

class_name RoundHUD
extends Control

var blind_label: Label
var score_label: Label
var progress_bar: ProgressBar
var moves_label: Label
var combo_label: Label
var mana_pips_container: HBoxContainer
var mana_lbl: Label

func _ready():
	_build_ui()

func _build_ui():
	var panel = PanelContainer.new()
	var ps = StyleBoxFlat.new()
	ps.bg_color = Color(0.1, 0.1, 0.14, 0.92)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		ps.set(c, 8)
	ps.content_margin_left = 14; ps.content_margin_right = 14
	ps.content_margin_top = 10; ps.content_margin_bottom = 10
	ps.border_width_left = 1; ps.border_width_right = 1
	ps.border_width_top = 1; ps.border_width_bottom = 1
	ps.border_color = Color(0.85, 0.7, 0.35, 0.5)
	panel.add_theme_stylebox_override("panel", ps)
	add_child(panel)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	# Blind name
	blind_label = Label.new()
	blind_label.add_theme_font_size_override("font_size", 18)
	blind_label.add_theme_color_override("font_color", Color(0.95, 0.82, 0.4))
	blind_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(blind_label)

	# Score progress bar
	progress_bar = ProgressBar.new()
	progress_bar.custom_minimum_size = Vector2(200, 20)
	progress_bar.max_value = 100
	progress_bar.value = 0
	progress_bar.show_percentage = false

	# Style the progress bar
	var bg_style = StyleBoxFlat.new()
	bg_style.bg_color = Color(0.15, 0.15, 0.2)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		bg_style.set(c, 4)
	progress_bar.add_theme_stylebox_override("background", bg_style)

	var fill_style = StyleBoxFlat.new()
	fill_style.bg_color = Color(0.3, 0.75, 0.4)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		fill_style.set(c, 4)
	progress_bar.add_theme_stylebox_override("fill", fill_style)
	vbox.add_child(progress_bar)

	# Score text
	score_label = Label.new()
	score_label.add_theme_font_size_override("font_size", 14)
	score_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(score_label)

	# Moves remaining
	moves_label = Label.new()
	moves_label.add_theme_font_size_override("font_size", 13)
	moves_label.add_theme_color_override("font_color", Color(0.65, 0.65, 0.7))
	moves_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(moves_label)

	# Mana Display integrated here (Problem 3 fix)
	var mana_box = HBoxContainer.new()
	mana_box.alignment = BoxContainer.ALIGNMENT_CENTER
	mana_box.add_theme_constant_override("separation", 6)
	vbox.add_child(mana_box)

	var m_icon = Label.new()
	m_icon.text = "⚡"
	m_icon.add_theme_font_size_override("font_size", 14)
	m_icon.add_theme_color_override("font_color", Color(0.3, 0.7, 1.0))
	mana_box.add_child(m_icon)

	mana_pips_container = HBoxContainer.new()
	mana_pips_container.add_theme_constant_override("separation", 4)
	mana_box.add_child(mana_pips_container)

	mana_lbl = Label.new()
	mana_lbl.add_theme_font_size_override("font_size", 13)
	mana_lbl.add_theme_color_override("font_color", Color(0.4, 0.8, 1.0))
	mana_box.add_child(mana_lbl)

	# Last combo
	combo_label = Label.new()
	combo_label.add_theme_font_size_override("font_size", 12)
	combo_label.add_theme_color_override("font_color", Color(0.5, 0.8, 1.0))
	combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(combo_label)

func update_display(round_mgr: RoundManager):
	var rd = round_mgr.current_round
	if GameManager.game_mode == GameManager.GameMode.ADVENTURE:
		blind_label.text = "🗺️ %s" % rd.blind_name
	else:
		blind_label.text = "%s — Màn %d" % [rd.blind_name, rd.round_number]
	score_label.text = "%d / %d điểm" % [round_mgr.current_score, rd.target_score]
	progress_bar.max_value = rd.target_score
	progress_bar.value = min(round_mgr.current_score, rd.target_score)
	moves_label.text = "Lượt còn: %d / %d" % [round_mgr.moves_remaining(), rd.max_moves]

	# Color the progress bar based on progress
	var fill = progress_bar.get_theme_stylebox("fill") as StyleBoxFlat
	if fill:
		var pct = round_mgr.score_progress()
		if pct >= 1.0:
			fill.bg_color = Color(0.2, 0.85, 0.3)
		elif pct >= 0.6:
			fill.bg_color = Color(0.3, 0.75, 0.4)
		elif pct >= 0.3:
			fill.bg_color = Color(0.85, 0.7, 0.2)
		else:
			fill.bg_color = Color(0.85, 0.3, 0.2)

func update_mana(mana: int, max_mana: int):
	if mana_lbl:
		mana_lbl.text = "%d/%d" % [mana, max_mana]
	
	if mana_pips_container:
		for child in mana_pips_container.get_children():
			child.queue_free()
			
		for i in max_mana:
			var pip = ColorRect.new()
			pip.custom_minimum_size = Vector2(8, 14)
			if i < mana:
				pip.color = Color(0.25, 0.75, 1.0)
			else:
				pip.color = Color(0.2, 0.2, 0.25)
			mana_pips_container.add_child(pip)

func show_combo(chips: int, mult: float, total: int):
	combo_label.text = "+%d × %.1f = %d" % [chips, mult, total]
	combo_label.modulate.a = 1.0
	var tw = combo_label.create_tween()
	tw.tween_interval(2.0)
	tw.tween_property(combo_label, "modulate:a", 0.3, 0.5)
