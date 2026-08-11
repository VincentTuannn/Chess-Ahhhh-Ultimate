# mana_bar.gd
# Displays current mana as a row of crystals/pips.

class_name ManaBar
extends Control

var card_manager: CardManager
var mana_label: Label
var pips_container: HBoxContainer

func _init(cm: CardManager):
	card_manager = cm

func _ready():
	_build_ui()
	card_manager.mana_changed.connect(_refresh)
	_refresh()

func _build_ui():
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	add_child(hbox)

	var icon = Label.new()
	icon.text = "⚡"
	icon.add_theme_font_size_override("font_size", 18)
	hbox.add_child(icon)

	pips_container = HBoxContainer.new()
	pips_container.add_theme_constant_override("separation", 3)
	hbox.add_child(pips_container)

	mana_label = Label.new()
	mana_label.add_theme_font_size_override("font_size", 16)
	mana_label.add_theme_color_override("font_color", Color(0.4, 0.8, 1.0))
	hbox.add_child(mana_label)

func _refresh():
	# Update pips
	for ch in pips_container.get_children():
		ch.queue_free()

	for i in range(card_manager.max_mana):
		var pip = ColorRect.new()
		pip.custom_minimum_size = Vector2(10, 14)
		if i < card_manager.mana:
			pip.color = Color(0.3, 0.7, 1.0)
		else:
			pip.color = Color(0.2, 0.2, 0.25)
		pips_container.add_child(pip)

	mana_label.text = "%d/%d" % [card_manager.mana, card_manager.max_mana]
