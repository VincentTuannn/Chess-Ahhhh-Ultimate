# shop_ui.gd
# Shop screen between rounds. Player spends gold to buy cards.

class_name ShopUI
extends Control

var card_manager: CardManager
var items_container: HBoxContainer
var gold_label: Label
var reroll_btn: Button
var skip_btn: Button
var shop_items: Array = []  # CardResource
const REROLL_COST = 2
const SHOP_SIZE = 3

signal shop_closed

func _init(cm: CardManager):
	card_manager = cm

func _ready():
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()

func _build_ui():
	# Full overlay
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.8)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)

	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel = PanelContainer.new()
	var ps = StyleBoxFlat.new()
	ps.bg_color = Color(0.1, 0.09, 0.14)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		ps.set(c, 16)
	ps.content_margin_left = 40; ps.content_margin_right = 40
	ps.content_margin_top = 30; ps.content_margin_bottom = 30
	ps.border_width_left = 2; ps.border_width_right = 2
	ps.border_width_top = 2; ps.border_width_bottom = 2
	ps.border_color = Color(0.85, 0.7, 0.35, 0.6)
	panel.add_theme_stylebox_override("panel", ps)
	center.add_child(panel)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)

	# Title
	var title = Label.new()
	title.text = "🏪  CỬA HÀNG  🏪"
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	# Gold display
	gold_label = Label.new()
	gold_label.add_theme_font_size_override("font_size", 18)
	gold_label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
	gold_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(gold_label)

	# Cards for sale
	items_container = HBoxContainer.new()
	items_container.add_theme_constant_override("separation", 16)
	items_container.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(items_container)

	# Buttons row
	var btn_box = HBoxContainer.new()
	btn_box.add_theme_constant_override("separation", 16)
	btn_box.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_box)

	reroll_btn = _btn("↻ Đổi hàng (2🪙)", Vector2(180, 44),
		Color(0.4, 0.35, 0.2), Color(0.5, 0.42, 0.25))
	reroll_btn.pressed.connect(_on_reroll)
	btn_box.add_child(reroll_btn)

	skip_btn = _btn("▶ Tiếp tục", Vector2(160, 44),
		Color(0.18, 0.52, 0.33), Color(0.22, 0.62, 0.38))
	skip_btn.pressed.connect(_on_skip)
	btn_box.add_child(skip_btn)

func open_shop(gold: int):
	_generate_items()
	_update_gold(gold)
	_display_items(gold)
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP

func _generate_items():
	shop_items.clear()
	var all_types = CardEffects.all_card_types()
	all_types.shuffle()
	for i in range(min(SHOP_SIZE, all_types.size())):
		shop_items.append(all_types[i])

func _display_items(gold: int):
	for ch in items_container.get_children():
		ch.queue_free()

	for i in range(shop_items.size()):
		var card = shop_items[i]
		var item_box = VBoxContainer.new()
		item_box.add_theme_constant_override("separation", 6)
		items_container.add_child(item_box)

		var cui = CardUI.new(card)
		item_box.add_child(cui)

		var price = _card_price(card)
		var buy_btn = _btn("Mua %d🪙" % price, Vector2(100, 32),
			Color(0.18, 0.45, 0.3), Color(0.22, 0.55, 0.35))
		if gold < price:
			buy_btn.disabled = true
			buy_btn.modulate = Color(0.5, 0.5, 0.5)
		buy_btn.pressed.connect(_on_buy.bind(i))
		item_box.add_child(buy_btn)

func _card_price(card: CardResource) -> int:
	match card.card_type:
		CardResource.CardType.JOKER: return 6
		CardResource.CardType.SPELL: return 3
		CardResource.CardType.TRAP: return 3
		CardResource.CardType.BUFF: return 4
	return 3

func _on_buy(index: int):
	if index >= shop_items.size():
		return
	var card = shop_items[index]
	var price = _card_price(card)
	var rm = GameManager.round_manager
	if rm.gold >= price:
		rm.gold -= price
		card_manager.add_card_to_deck(card)
		# If it's a joker, also activate it immediately
		if card.card_type == CardResource.CardType.JOKER:
			card_manager.jokers.append(card)
		shop_items.remove_at(index)
		_update_gold(rm.gold)
		_display_items(rm.gold)

func _on_reroll():
	var rm = GameManager.round_manager
	if rm.gold >= REROLL_COST:
		rm.gold -= REROLL_COST
		_generate_items()
		_update_gold(rm.gold)
		_display_items(rm.gold)

func _on_skip():
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	shop_closed.emit()

func _update_gold(gold: int):
	gold_label.text = "🪙 Vàng: %d" % gold

func _btn(text: String, sz: Vector2, col: Color, hcol: Color) -> Button:
	var b = Button.new()
	b.text = text; b.custom_minimum_size = sz
	var sn = StyleBoxFlat.new(); sn.bg_color = col
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		sn.set(c, 8)
	sn.content_margin_left = 10; sn.content_margin_right = 10
	sn.content_margin_top = 6; sn.content_margin_bottom = 6
	var sh = sn.duplicate(); sh.bg_color = hcol
	var sp = sn.duplicate(); sp.bg_color = col.darkened(0.2)
	b.add_theme_stylebox_override("normal", sn)
	b.add_theme_stylebox_override("hover", sh)
	b.add_theme_stylebox_override("pressed", sp)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_color_override("font_color", Color.WHITE)
	return b
