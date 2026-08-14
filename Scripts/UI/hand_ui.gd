# hand_ui.gd
# Displays the player's hand of cards.
# Casual mode: collapsible side panel (original behavior)
# Adventure mode: always-visible bottom dock with arc fan layout

class_name HandUI
extends Control

var panel: PanelContainer
var cards_container: HBoxContainer
var card_manager: CardManager
var selected_card_ui: CardUI = null
var toggle_btn: Button
var is_expanded: bool = false
var scroll_container: ScrollContainer
var is_adventure_mode: bool = false
var end_turn_btn: Button  # Adventure mode only

signal card_selected(card: CardResource)
signal card_deselected
signal end_turn_pressed

func _init(cm: CardManager):
	card_manager = cm

func _ready():
	_build_ui()
	card_manager.hand_changed.connect(_refresh_hand)
	_refresh_hand()
	collapse()  # Start collapsed (casual mode default)

func _build_ui():
	# 1. Expand Toggle Button (casual mode)
	toggle_btn = Button.new()
	toggle_btn.text = "🃏 Bài (0)"
	toggle_btn.custom_minimum_size = Vector2(140, 40)
	toggle_btn.pressed.connect(expand)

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

	# 2. Panel (casual mode expanded / adventure mode always visible)
	panel = PanelContainer.new()
	var ps = StyleBoxFlat.new()
	ps.bg_color = Color(0.07, 0.07, 0.11, 0.95)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		ps.set(c, 12)
	ps.content_margin_left = 14; ps.content_margin_right = 14
	ps.content_margin_top = 8; ps.content_margin_bottom = 8
	ps.border_width_left = 1; ps.border_width_right = 1
	ps.border_width_top = 1; ps.border_width_bottom = 1
	ps.border_color = Color(0.85, 0.7, 0.35, 0.4)
	panel.add_theme_stylebox_override("panel", ps)
	add_child(panel)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	# Header (casual mode only shows close button)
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

	# End turn button (only used in adventure mode, positioned in header right)
	end_turn_btn = _make_end_turn_btn()
	end_turn_btn.visible = false
	header.add_child(end_turn_btn)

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
	scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll_container.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll_container.custom_minimum_size = Vector2(0, 130)
	vbox.add_child(scroll_container)

	cards_container = HBoxContainer.new()
	cards_container.add_theme_constant_override("separation", 10)
	cards_container.alignment = BoxContainer.ALIGNMENT_CENTER
	scroll_container.add_child(cards_container)

func _make_end_turn_btn() -> Button:
	var b = Button.new()
	b.text = "⏭ Kết Thúc Lượt"
	b.custom_minimum_size = Vector2(130, 28)
	b.add_theme_font_size_override("font_size", 11)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.4, 0.22)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		style.set(c, 8)
	style.border_width_left = 1; style.border_width_right = 1
	style.border_width_top = 1; style.border_width_bottom = 1
	style.border_color = Color(0.3, 0.75, 0.4, 0.6)
	b.add_theme_stylebox_override("normal", style)
	var hover_style = style.duplicate()
	hover_style.bg_color = Color(0.22, 0.52, 0.28)
	b.add_theme_stylebox_override("hover", hover_style)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", Color(0.9, 1.0, 0.9))
	b.pressed.connect(func(): end_turn_pressed.emit())
	return b

# ── Mode switching ────────────────────────────────────────────────────────

func set_adventure_mode(enabled: bool):
	is_adventure_mode = enabled
	if enabled:
		_switch_to_adventure_dock()
	else:
		collapse()

func _switch_to_adventure_dock():
	is_expanded = true
	toggle_btn.visible = false
	panel.visible = true
	end_turn_btn.visible = true

	var vp = get_viewport_rect().size
	# Position at the bottom center (accounting for left/right 185px panels)
	const LEFT_W = 185.0
	const RIGHT_W = 185.0
	var dock_w = vp.x - LEFT_W - RIGHT_W
	var dock_h = 155.0
	position = Vector2(LEFT_W, vp.y - dock_h)
	size = Vector2(dock_w, dock_h)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll_container.custom_minimum_size = Vector2(0, 115)

func expand():
	is_expanded = true
	panel.visible = true
	toggle_btn.visible = false
	custom_minimum_size = Vector2(280, 185)
	if get_parent():
		var vp_size = get_viewport_rect().size
		position = Vector2(16, vp_size.y - 200)

func collapse():
	is_expanded = false
	panel.visible = false
	toggle_btn.visible = true
	custom_minimum_size = Vector2(140, 40)
	if get_parent():
		var vp_size = get_viewport_rect().size
		position = Vector2(16, vp_size.y - 56)
	card_deselected.emit()

func _refresh_hand():
	if toggle_btn:
		toggle_btn.text = "🃏 Bài (%d)" % card_manager.hand.size()

	for ch in cards_container.get_children():
		ch.queue_free()

	selected_card_ui = null

	var n = card_manager.hand.size()
	for i in n:
		var card = card_manager.hand[i]
		var cui = CardUI.new(card)
		cui.card_clicked.connect(_on_card_clicked)
		cards_container.add_child(cui)

		if not card_manager.can_play(card):
			cui.set_disabled(true)

		if is_adventure_mode:
			# Apply arc fan layout: slight rotation + y offset
			var center = (n - 1) / 2.0
			var offset = i - center
			var angle_deg = offset * 2.5
			var y_dip = abs(offset) * 3.5  # center cards sit higher
			cui.rotation = deg_to_rad(angle_deg)
			cui.base_y = y_dip
			cui.position.y = y_dip
		else:
			cui.base_y = 0.0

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
