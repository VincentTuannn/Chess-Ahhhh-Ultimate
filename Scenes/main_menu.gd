# main_menu.gd
# Main menu screen — title, play button, quit button, win record display.

extends Control

func _ready() -> void:
	_build_ui()

func _build_ui():
	# Dark background
	var bg = ColorRect.new()
	bg.color = Color(0.12, 0.11, 0.15)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Decorative border lines (top & bottom)
	var line_top = ColorRect.new()
	line_top.color = Color(0.85, 0.7, 0.35, 0.6)
	line_top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	line_top.custom_minimum_size.y = 3
	add_child(line_top)

	var line_bot = ColorRect.new()
	line_bot.color = Color(0.85, 0.7, 0.35, 0.6)
	line_bot.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	line_bot.custom_minimum_size.y = 3
	add_child(line_bot)

	# Center container
	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(vbox)

	# Chess icon row
	var icon_label = Label.new()
	icon_label.text = "♜ ♞ ♝ ♛ ♚ ♝ ♞ ♜"
	icon_label.add_theme_font_size_override("font_size", 32)
	icon_label.add_theme_color_override("font_color", Color(0.55, 0.5, 0.45, 0.5))
	icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(icon_label)

	# Title
	var title = Label.new()
	title.text = "♚  CHESS  ♚"
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.55))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	# Spacer
	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(0, 30)
	vbox.add_child(spacer)

	# Play button
	var play_btn = _make_button("♟  Chơi Ngay  ♟", Vector2(300, 60),
		Color(0.18, 0.52, 0.33), Color(0.22, 0.62, 0.38))
	play_btn.pressed.connect(_on_play_pressed)
	vbox.add_child(play_btn)

	# Quit button
	var quit_btn = _make_button("Thoát", Vector2(300, 48),
		Color(0.45, 0.18, 0.18), Color(0.55, 0.22, 0.22))
	quit_btn.pressed.connect(_on_quit_pressed)
	vbox.add_child(quit_btn)

	# Win record
	if GameManager.white_wins > 0 or GameManager.black_wins > 0 or GameManager.draws > 0:
		var spacer2 = Control.new()
		spacer2.custom_minimum_size = Vector2(0, 20)
		vbox.add_child(spacer2)
		var record = Label.new()
		record.text = "Trắng: %d  |  Đen: %d  |  Hòa: %d" % [
			GameManager.white_wins, GameManager.black_wins, GameManager.draws]
		record.add_theme_font_size_override("font_size", 16)
		record.add_theme_color_override("font_color", Color(0.5, 0.5, 0.55))
		record.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(record)

func _make_button(text: String, min_size: Vector2, col: Color, hover_col: Color) -> Button:
	var btn = Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size

	var sn = StyleBoxFlat.new()
	sn.bg_color = col
	for prop in ["corner_radius_top_left","corner_radius_top_right",
				  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		sn.set(prop, 10)
	sn.content_margin_left = 20; sn.content_margin_right = 20
	sn.content_margin_top = 10; sn.content_margin_bottom = 10

	var sh = sn.duplicate(); sh.bg_color = hover_col
	var sp = sn.duplicate(); sp.bg_color = col.darkened(0.2)

	btn.add_theme_stylebox_override("normal", sn)
	btn.add_theme_stylebox_override("hover", sh)
	btn.add_theme_stylebox_override("pressed", sp)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_font_size_override("font_size", 22)
	btn.add_theme_color_override("font_color", Color.WHITE)
	return btn

func _on_play_pressed():
	GameManager.reset_round()
	get_tree().change_scene_to_file("res://Scenes/board.tscn")

func _on_quit_pressed():
	get_tree().quit()
