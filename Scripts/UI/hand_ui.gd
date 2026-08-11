# hand_ui.gd
# Displays the player's hand of cards horizontally in a ScrollContainer at the bottom of the screen.

class_name HandUI
extends Control

var panel: PanelContainer
var cards_container: HBoxContainer
var card_manager: CardManager
var selected_card_ui: CardUI = null
var toggle_btn: Button
var is_expanded: bool = false
var scroll_container: ScrollContainer

signal card_selected(card: CardResource)
signal card_deselected

func _init(cm: CardManager):
	card_manager = cm

func _ready():
	_build_ui()
	card_manager.hand_changed.connect(_refresh_hand)
	_refresh_hand()
	collapse()  # Start collapsed

func _build_ui():
	# 1. Expand Toggle Button
	toggle_btn = Button.new()
	toggle_btn.text = "🃏 Bài (0)"
	toggle_btn.custom_minimum_size = Vector2(140, 40)
	toggle_btn.pressed.connect(expand)
	
	# Style the toggle button
	var ts = StyleBoxFlat.new()
	ts.bg_color = Color(0.18, 0.15, 0.22, 0.9)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		ts.set(c, 10)
	ts.border_width_left = 1; ts.border_width_right = 1
	ts.border_width_top = 1; ts.border_width_bottom = 1
	ts.border_color = Color(0.85, 0.7, 0.35, 0.7)
	toggle_btn.add_theme_stylebox_override("normal", ts)
	toggle_btn.add_theme_stylebox_override("hover", ts.duplicate())
	toggle_btn.get_theme_stylebox("hover").bg_color = Color(0.24, 0.2, 0.3, 0.9)
	toggle_btn.add_theme_stylebox_override("pressed", ts.duplicate())
	toggle_btn.get_theme_stylebox("pressed").bg_color = Color(0.12, 0.1, 0.15, 0.9)
	toggle_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	toggle_btn.add_theme_font_size_override("font_size", 14)
	add_child(toggle_btn)

	# 2. Expanded Panel
	panel = PanelContainer.new()
	var ps = StyleBoxFlat.new()
	ps.bg_color = Color(0.08, 0.08, 0.12, 0.92)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		ps.set(c, 12)
	ps.content_margin_left = 14; ps.content_margin_right = 14
	ps.content_margin_top = 8; ps.content_margin_bottom = 8
	ps.border_width_left = 2; ps.border_width_right = 2
	ps.border_width_top = 2; ps.border_width_bottom = 2
	ps.border_color = Color(0.4, 0.35, 0.25, 0.6)
	panel.add_theme_stylebox_override("panel", ps)
	add_child(panel)

	# VBox layout
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	# Header (Title & Collapse button)
	var header = HBoxContainer.new()
	vbox.add_child(header)

	var title_lbl = Label.new()
	title_lbl.text = "🃏 Danh sách thẻ bài của bạn"
	title_lbl.add_theme_font_size_override("font_size", 12)
	title_lbl.add_theme_color_override("font_color", Color(0.85, 0.7, 0.35))
	header.add_child(title_lbl)

	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	var close_btn = Button.new()
	close_btn.text = "✕ Thu nhỏ"
	close_btn.custom_minimum_size = Vector2(80, 22)
	close_btn.add_theme_font_size_override("font_size", 10)
	var cs = StyleBoxFlat.new()
	cs.bg_color = Color(0.3, 0.15, 0.15, 0.8)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		cs.set(c, 4)
	close_btn.add_theme_stylebox_override("normal", cs)
	close_btn.add_theme_stylebox_override("hover", cs.duplicate())
	close_btn.get_theme_stylebox("hover").bg_color = Color(0.4, 0.2, 0.2, 0.8)
	close_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	close_btn.pressed.connect(collapse)
	header.add_child(close_btn)

	# ScrollContainer for horizontal scrolling
	scroll_container = ScrollContainer.new()
	scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER # Hide bar but allow scrolling
	scroll_container.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll_container.custom_minimum_size = Vector2(0, 130)
	vbox.add_child(scroll_container)

	# HBoxContainer for horizontal cards list
	cards_container = HBoxContainer.new()
	cards_container.add_theme_constant_override("separation", 10)
	cards_container.alignment = BoxContainer.ALIGNMENT_CENTER
	scroll_container.add_child(cards_container)

func expand():
	is_expanded = true
	panel.visible = true
	toggle_btn.visible = false
	custom_minimum_size = Vector2(800, 185)
	if get_parent():
		var vp_size = get_viewport_rect().size
		# Centered at the bottom
		position = Vector2((vp_size.x - 800) / 2.0, vp_size.y - 190)

func collapse():
	is_expanded = false
	panel.visible = false
	toggle_btn.visible = true
	custom_minimum_size = Vector2(140, 40)
	if get_parent():
		var vp_size = get_viewport_rect().size
		# Collapsed button at bottom center
		position = Vector2((vp_size.x - 140) / 2.0, vp_size.y - 50)
	card_deselected.emit()

func _refresh_hand():
	if toggle_btn:
		toggle_btn.text = "🃏 Bài (%d)" % card_manager.hand.size()

	for ch in cards_container.get_children():
		ch.queue_free()

	selected_card_ui = null

	for card in card_manager.hand:
		var cui = CardUI.new(card)
		cui.card_clicked.connect(_on_card_clicked)
		cards_container.add_child(cui)

		if not card_manager.can_play(card):
			cui.set_disabled(true)

func _on_card_clicked(card_ui: CardUI):
	if not card_manager.can_play(card_ui.card_data):
		return

	if selected_card_ui == card_ui:
		card_ui.set_selected(false)
		selected_card_ui = null
		card_deselected.emit()
	else:
		if selected_card_ui:
			selected_card_ui.set_selected(false)
		card_ui.set_selected(true)
		selected_card_ui = card_ui
		card_selected.emit(card_ui.card_data)

func deselect():
	if selected_card_ui:
		selected_card_ui.set_selected(false)
		selected_card_ui = null
