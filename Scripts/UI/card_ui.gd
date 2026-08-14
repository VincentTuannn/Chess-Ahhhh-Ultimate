# card_ui.gd
# Visual representation of a single card in the player's hand.

class_name CardUI
extends Control

var card_data: CardResource
var is_selected: bool = false
var base_y: float = 0.0
var _tooltip_node: Control = null

signal card_clicked(card_ui: CardUI)

const CARD_W = 90
const CARD_H = 125

func _init(card: CardResource = null):
	card_data = card
	custom_minimum_size = Vector2(CARD_W, CARD_H)
	mouse_filter = Control.MOUSE_FILTER_STOP

func _ready():
	_build()

func _build():
	if card_data == null:
		return

	# Card background (Problem 1 fix: use custom artwork if available)
	if card_data.artwork:
		var bg_tex = TextureRect.new()
		bg_tex.texture = card_data.artwork
		bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_tex.stretch_mode = TextureRect.STRETCH_SCALE
		bg_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg_tex)
		
		# Draw a thin gold border over the artwork for elegance
		var border = ReferenceRect.new()
		border.border_color = Color(0.85, 0.7, 0.35, 0.8)
		border.border_width = 2
		border.editor_only = false
		border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		border.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(border)
	else:
		var bg = Panel.new()
		var style = StyleBoxFlat.new()
		style.bg_color = card_data.color.darkened(0.5)
		for c in ["corner_radius_top_left","corner_radius_top_right",
				  "corner_radius_bottom_left","corner_radius_bottom_right"]:
			style.set(c, 8)
		style.border_width_left = 2; style.border_width_right = 2
		style.border_width_top = 2; style.border_width_bottom = 2
		style.border_color = card_data.color.lightened(0.2)
		bg.add_theme_stylebox_override("panel", style)
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg)

	var vbox = VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 2)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vbox)

	# Mana cost badge (top-right area)
	var cost_lbl = Label.new()
	cost_lbl.text = "⚡%d" % card_data.mana_cost if card_data.mana_cost > 0 else ""
	cost_lbl.add_theme_font_size_override("font_size", 13)
	cost_lbl.add_theme_color_override("font_color", Color(0.4, 0.8, 1.0))
	cost_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cost_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(cost_lbl)

	# Type icon (only show if not using artwork, to avoid cluttering beautiful art)
	if not card_data.artwork:
		var type_lbl = Label.new()
		match card_data.card_type:
			CardResource.CardType.SPELL: type_lbl.text = "✦"
			CardResource.CardType.TRAP: type_lbl.text = "⚠"
			CardResource.CardType.BUFF: type_lbl.text = "🛡"
			CardResource.CardType.JOKER: type_lbl.text = "🃏"
		type_lbl.add_theme_font_size_override("font_size", 24)
		type_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		type_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(type_lbl)
	else:
		# Add vertical spacer to push text down
		var spacer = Control.new()
		spacer.custom_minimum_size = Vector2(0, 30)
		spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(spacer)

	# Semi-transparent text background container for readability
	var text_panel = PanelContainer.new()
	var text_style = StyleBoxFlat.new()
	text_style.bg_color = Color(0.05, 0.05, 0.08, 0.75)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		text_style.set(c, 4)
	text_style.content_margin_left = 4; text_style.content_margin_right = 4
	text_style.content_margin_top = 2; text_style.content_margin_bottom = 2
	text_panel.add_theme_stylebox_override("panel", text_style)
	text_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(text_panel)

	var text_vbox = VBoxContainer.new()
	text_vbox.add_theme_constant_override("separation", 1)
	text_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_panel.add_child(text_vbox)

	# Card name
	var name_lbl = Label.new()
	name_lbl.text = card_data.card_name
	name_lbl.add_theme_font_size_override("font_size", 10)
	name_lbl.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4) if card_data.artwork else Color.WHITE)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_vbox.add_child(name_lbl)

	# Description
	var desc_lbl = Label.new()
	desc_lbl.text = card_data.description
	desc_lbl.add_theme_font_size_override("font_size", 8)
	desc_lbl.add_theme_color_override("font_color", Color(0.8, 0.8, 0.85))
	desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_vbox.add_child(desc_lbl)

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		card_clicked.emit(self)

func _notification(what):
	if what == NOTIFICATION_MOUSE_ENTER:
		if not is_selected:
			var tw = create_tween()
			tw.tween_property(self, "scale", Vector2(1.18, 1.18), 0.08)
			tw.parallel().tween_property(self, "position:y", base_y - 16, 0.08)
		_show_tooltip()
	elif what == NOTIFICATION_MOUSE_EXIT:
		if not is_selected:
			var tw = create_tween()
			tw.tween_property(self, "scale", Vector2(1.0, 1.0), 0.08)
			tw.parallel().tween_property(self, "position:y", base_y, 0.08)
		_hide_tooltip()

func _show_tooltip():
	if _tooltip_node or card_data == null:
		return
	_tooltip_node = Control.new()
	_tooltip_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tooltip_node.z_index = 100

	var panel = PanelContainer.new()
	var ps = StyleBoxFlat.new()
	ps.bg_color = Color(0.08, 0.08, 0.13, 0.97)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		ps.set(c, 7)
	ps.border_width_left = 1; ps.border_width_right = 1
	ps.border_width_top = 1; ps.border_width_bottom = 1
	ps.border_color = card_data.color.lightened(0.3)
	ps.content_margin_left = 8; ps.content_margin_right = 8
	ps.content_margin_top = 6; ps.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", ps)
	_tooltip_node.add_child(panel)

	var tip_vbox = VBoxContainer.new()
	tip_vbox.add_theme_constant_override("separation", 3)
	panel.add_child(tip_vbox)

	var name_lbl = Label.new()
	name_lbl.text = card_data.card_name
	name_lbl.add_theme_font_size_override("font_size", 12)
	name_lbl.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
	tip_vbox.add_child(name_lbl)

	if card_data.mana_cost > 0:
		var cost_lbl = Label.new()
		cost_lbl.text = "⚡ %d Mana" % card_data.mana_cost
		cost_lbl.add_theme_font_size_override("font_size", 10)
		cost_lbl.add_theme_color_override("font_color", Color(0.4, 0.8, 1.0))
		tip_vbox.add_child(cost_lbl)

	var desc_lbl = Label.new()
	desc_lbl.text = card_data.description
	desc_lbl.add_theme_font_size_override("font_size", 10)
	desc_lbl.add_theme_color_override("font_color", Color(0.8, 0.8, 0.85))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	desc_lbl.custom_minimum_size = Vector2(160, 0)
	tip_vbox.add_child(desc_lbl)

	# Position tooltip above card
	_tooltip_node.position = Vector2(-20, -120)
	add_child(_tooltip_node)

func _hide_tooltip():
	if _tooltip_node:
		_tooltip_node.queue_free()
		_tooltip_node = null

func set_selected(selected: bool):
	is_selected = selected
	_hide_tooltip()
	if is_selected:
		var tw = create_tween()
		tw.tween_property(self, "scale", Vector2(1.1, 1.1), 0.1)
		tw.parallel().tween_property(self, "position:y", base_y - 22, 0.1)
		modulate = Color(1.25, 1.25, 1.25)
	else:
		var tw = create_tween()
		tw.tween_property(self, "scale", Vector2(1.0, 1.0), 0.1)
		tw.parallel().tween_property(self, "position:y", base_y, 0.1)
		modulate = Color.WHITE

func set_disabled(disabled: bool):
	modulate = Color(0.5, 0.5, 0.5) if disabled else Color.WHITE
