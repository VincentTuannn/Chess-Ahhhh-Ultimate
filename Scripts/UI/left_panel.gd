# left_panel.gd
# Left sidebar panel for Adventure Mode only.
# Displays: Stage/Act info, Boss effect, Active status effects.

class_name LeftPanel
extends Control

const PANEL_W = 185.0
const TOP_BAR_H = 58.0

var boss_icon_lbl: Label
var boss_name_lbl: Label
var boss_desc_rtl: RichTextLabel
var effects_vbox: VBoxContainer

func _ready():
	_build_ui()

func _build_ui():
	custom_minimum_size = Vector2(PANEL_W, 0)
	# The parent (chess.gd) sets position

	var bg = StyleBoxFlat.new()
	bg.bg_color = Color(0.07, 0.07, 0.11, 0.95)
	bg.border_width_right = 1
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

	# ── Act header ─────────────────────────────────
	var act_sep_style = StyleBoxFlat.new()
	act_sep_style.bg_color = Color(0.85, 0.7, 0.35, 0.15)

	var act_lbl = Label.new()
	act_lbl.text = "🏔️ CHẶNG HIỆN TẠI"
	act_lbl.add_theme_font_size_override("font_size", 10)
	act_lbl.add_theme_color_override("font_color", Color(0.7, 0.65, 0.5))
	vbox.add_child(act_lbl)

	# ── Boss icon + name ───────────────────────────
	boss_icon_lbl = Label.new()
	boss_icon_lbl.add_theme_font_size_override("font_size", 32)
	boss_icon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_icon_lbl.text = "👑"
	vbox.add_child(boss_icon_lbl)

	boss_name_lbl = Label.new()
	boss_name_lbl.add_theme_font_size_override("font_size", 13)
	boss_name_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.4))
	boss_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	boss_name_lbl.text = "—"
	vbox.add_child(boss_name_lbl)

	# ── Boss description ───────────────────────────
	var sep1 = HSeparator.new()
	vbox.add_child(sep1)

	var effect_title = Label.new()
	effect_title.text = "⚠️ HIỆU ỨNG TRÙM"
	effect_title.add_theme_font_size_override("font_size", 10)
	effect_title.add_theme_color_override("font_color", Color(0.9, 0.5, 0.3))
	vbox.add_child(effect_title)

	boss_desc_rtl = RichTextLabel.new()
	boss_desc_rtl.bbcode_enabled = true
	boss_desc_rtl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	boss_desc_rtl.custom_minimum_size = Vector2(0, 80)
	boss_desc_rtl.add_theme_font_size_override("normal_font_size", 10)
	boss_desc_rtl.text = "[color=#aaaaaa]Không có hiệu ứng đặc biệt[/color]"
	vbox.add_child(boss_desc_rtl)

	# ── Active status effects ──────────────────────
	var sep2 = HSeparator.new()
	vbox.add_child(sep2)

	var status_title = Label.new()
	status_title.text = "🔔 TRẠNG THÁI"
	status_title.add_theme_font_size_override("font_size", 10)
	status_title.add_theme_color_override("font_color", Color(0.7, 0.9, 0.5))
	vbox.add_child(status_title)

	effects_vbox = VBoxContainer.new()
	effects_vbox.add_theme_constant_override("separation", 3)
	vbox.add_child(effects_vbox)

func update_for_stage(boss_effect_id: String, stage_name: String):
	boss_name_lbl.text = stage_name

	var icon_map = {
		"": "🏁",
		"advisor_guard": "🛡️",
		"xe_bao_boss": "🚂",
		"cannon_ambush": "💣",
		"freeze_zones": "❄️",
		"knightstorm_boss": "🐴",
		"uno_draw_two": "🃏",
		"magic_portals": "🌀",
		"silence_boss": "🔇",
		"go_surround": "⭕",
		"drop_cards": "🔄",
		"yin_yang_boss": "☯️",
		"chessmaster_chaos": "💀"
	}
	boss_icon_lbl.text = icon_map.get(boss_effect_id, "👹")

	var desc_map = {
		"": "[color=#aaaaaa]Màn thường — Địch đi ngẫu nhiên.[/color]",
		"advisor_guard": "[color=#88ccff]Địch có thêm [b]Sĩ Cờ Tướng[/b] bảo vệ Vua.[/color]",
		"xe_bao_boss": "[color=#ff8866]Địch có [b]3 Xe[/b]. Xe địch rất hung hãng.[/color]",
		"cannon_ambush": "[color=#ffaa44]Địch ẩn [b]Pháo Cờ Tướng[/b] sau hàng Tốt.[/color]",
		"freeze_zones": "[color=#66ddff][b]2 ô trung tâm[/b] bị khóa vĩnh viễn trong trận.[/color]",
		"knightstorm_boss": "[color=#ffdd66]Bão Mã: Mã địch [b]không bị cản chân[/b], luôn ưu tiên chiếu bạn.[/color]",
		"uno_draw_two": "[color=#ff9966]Mỗi [b]3 lượt[/b] địch được đi thêm 1 nước UNO +2.[/color]",
		"magic_portals": "[color=#aa88ff]Bàn cờ có [b]2 Cổng Dịch Chuyển[/b] màu lam.[/color]",
		"silence_boss": "[color=#dd66dd]Trùm [b]khóa 2 lá bài[/b] trên tay bạn ngay đầu trận.[/color]",
		"go_surround": "[color=#88ff88]Địch rải [b]4 Đá Vây[/b] chặn đường. Bị bao vây 4 phía sẽ mất quân.[/color]",
		"drop_cards": "[color=#ff8844]Địch có thể [b]thả quân đã ăn[/b] trở lại bàn cờ.[/color]",
		"yin_yang_boss": "[color=#ff66ff]Âm Dương: Dùng phép → Mana tối đa [b]-1[/b] lượt sau.[/color]",
		"chessmaster_chaos": "[color=#ff4444][b]3 Giai Đoạn[/b]: Triệu Hồi → Đảo Thực Tại → Chiếu Bí Tử Thần.\nĐạt 200k/400k Chips để mở giai đoạn.[/color]"
	}
	boss_desc_rtl.text = desc_map.get(boss_effect_id, "[color=#aaaaaa]Hiệu ứng bí ẩn...[/color]")

func add_status(text: String, color: Color = Color(0.8, 0.8, 0.8)):
	var lbl = Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", color)
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	effects_vbox.add_child(lbl)

func clear_statuses():
	for ch in effects_vbox.get_children():
		ch.queue_free()
