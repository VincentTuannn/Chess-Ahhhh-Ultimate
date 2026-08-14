# chess.gd
# Main controller: PvE with AI, Balatro scoring, rounds, and card system.

extends Sprite2D

const BOARD_SIZE = 8
const CELL_WIDTH = 18
const AI_DELAY = 0.4

@onready var pieces = $Pieces
@onready var dots = $Dots
@onready var turn = $Turn

# Sub-systems
var board_data: BoardData
var move_gen: MoveGenerator
var move_exec: MoveExecutor
var renderer: BoardRenderer
var ai_player: AIPlayer
var card_mgr: CardManager

# UI overlays
var ui_layer: CanvasLayer
var score_board: ScoreBoard
var round_hud: RoundHUD
var round_result: RoundResult
var check_label: Label
var hand_ui: HandUI
var shop_ui: ShopUI
var side_popup: Control
var guide_panel: PanelContainer
var guide_toggle_btn: Button

# Adventure UI
var adv_hud: AdventureHUD
var left_panel: LeftPanel
var right_panel: RightPanel

# Game state
var white_turn: bool = true
var selecting: bool = false
var current_moves: Array = []
var selected_piece: Vector2 = Vector2(-1, -1)
var game_ended: bool = false
var ai_thinking: bool = false

# Adventure boss state
var active_boss_effect: String = ""
var yin_yang_mana_drain_pending: bool = false
var boss_phase: int = 0  # For final boss (Act 5-1)
var ai_draw_two_counter: int = 0  # Act 3-1 counter

# Card state
var selected_card: CardResource = null
var targeting_mode: bool = false
var extra_move_granted: bool = false

func _ready() -> void:
	var window_size = get_viewport_rect().size
	# Scale board to 3.5 and position it cleanly so the top pieces are fully visible
	position = Vector2(window_size.x / 2.0, (window_size.y / 2.0) - 35)
	scale = Vector2(3.5, 3.5)

	board_data = BoardData.new()
	move_gen = MoveGenerator.new(board_data)
	move_exec = MoveExecutor.new(board_data)
	renderer = BoardRenderer.new(pieces, dots, turn)
	card_mgr = CardManager.new()

	# Apply joker passives to scoring
	card_mgr.apply_joker_passives_to_scoring(GameManager.round_manager.scoring)

	renderer.setup_turn_indicator()
	_setup_ui()
	_update_hud()
	
	# Prompt mode selection at start of run
	_show_mode_selection()

func _setup_ui():
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 10
	add_child(ui_layer)

	var vp_size = get_viewport_rect().size

	# Round HUD — top-left
	round_hud = RoundHUD.new()
	round_hud.position = Vector2(10, 10)
	round_hud.size = Vector2(230, 0)
	ui_layer.add_child(round_hud)

	# Guide Toggle Button — placed under Round HUD
	guide_toggle_btn = Button.new()
	guide_toggle_btn.text = "📖 Xem Hướng Dẫn"
	guide_toggle_btn.position = Vector2(10, 220)
	guide_toggle_btn.custom_minimum_size = Vector2(230, 36)
	
	# Style the toggle button beautifully
	var ts = StyleBoxFlat.new()
	ts.bg_color = Color(0.12, 0.11, 0.16, 0.95)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		ts.set(c, 8)
	ts.border_width_left = 1; ts.border_width_right = 1
	ts.border_width_top = 1; ts.border_width_bottom = 1
	ts.border_color = Color(0.85, 0.7, 0.35, 0.5)
	guide_toggle_btn.add_theme_stylebox_override("normal", ts)
	guide_toggle_btn.add_theme_stylebox_override("hover", ts.duplicate())
	guide_toggle_btn.get_theme_stylebox("hover").bg_color = Color(0.18, 0.16, 0.23, 0.95)
	guide_toggle_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	guide_toggle_btn.add_theme_font_size_override("font_size", 12)
	guide_toggle_btn.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
	ui_layer.add_child(guide_toggle_btn)

	# Guide Panel Container
	guide_panel = PanelContainer.new()
	guide_panel.position = Vector2(10, 220)
	guide_panel.custom_minimum_size = Vector2(230, 310)
	
	var gs = StyleBoxFlat.new()
	gs.bg_color = Color(0.12, 0.11, 0.16, 0.95)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		gs.set(c, 12)
	gs.content_margin_left = 12; gs.content_margin_right = 12
	gs.content_margin_top = 10; gs.content_margin_bottom = 10
	gs.border_width_left = 1; gs.border_width_right = 1
	gs.border_width_top = 1; gs.border_width_bottom = 1
	gs.border_color = Color(0.85, 0.7, 0.35, 0.4)
	guide_panel.add_theme_stylebox_override("panel", gs)
	ui_layer.add_child(guide_panel)

	var guide_vbox = VBoxContainer.new()
	guide_vbox.add_theme_constant_override("separation", 6)
	guide_panel.add_child(guide_vbox)

	# Header (Title & Close Button)
	var header = HBoxContainer.new()
	guide_vbox.add_child(header)

	var guide_title = Label.new()
	guide_title.text = "📖 CỜ ĐA VŨ TRỤ"
	guide_title.add_theme_font_size_override("font_size", 12)
	guide_title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
	header.add_child(guide_title)

	var spacer_ctrl = Control.new()
	spacer_ctrl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer_ctrl)

	var close_btn = Button.new()
	close_btn.text = "✕ Đóng"
	close_btn.custom_minimum_size = Vector2(50, 20)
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
	header.add_child(close_btn)

	var guide_scroll = ScrollContainer.new()
	guide_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	guide_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	guide_vbox.add_child(guide_scroll)

	var guide_content = RichTextLabel.new()
	guide_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guide_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	guide_content.bbcode_enabled = true
	guide_content.text = "[color=#d8c280][b]⚔️ LÍNH ĐÁNH THUÊ (MERCENARIES)[/b][/color]\n" + \
		"[b]• Pháo (Xiangqi)[/b]: Đi như Xe, ăn phải nhảy qua đúng 1 quân.\n" + \
		"[b]• Sĩ (Xiangqi)[/b]: Đi chéo đúng 1 ô trong cung cấm.\n" + \
		"[b]• Mã (Xiangqi)[/b]: Đi chữ L, bị cản chân ở ô kề bên cạnh.\n" + \
		"[b]• Đá Vây (Go)[/b]: Chặn đường, vây kín 4 ô xung quanh để tiêu diệt đối thủ.\n" + \
		"[b]• Tướng Bạc (Shogi)[/b]: Đi 1 ô tiến hoặc chéo (5 hướng).\n" + \
		"[b]• Long Vương (Shogi)[/b]: Đi như Xe + Vua. Khi ăn quân địch sẽ nhận 1 thẻ bài triệu hồi quân đó dưới dạng quân mình.\n\n" + \
		"[color=#66ccff][b]🃏 BÀI TÂY / UNO / PHÉP[/b][/color]\n" + \
		"[b]• 10 Bích (0⚡)[/b]: Lượt này ăn quân bằng Xe hoặc Mã sẽ +50 Chips.\n" + \
		"[b]• Át Cơ (1⚡)[/b]: Hồi lại 1 lượt đi còn lại.\n" + \
		"[b]• Đầm Tép (1⚡)[/b]: Hậu được phép di chuyển thêm 1 lần trong lượt này.\n" + \
		"[b]• Lá +2 (1⚡)[/b]: Được đi 2 nước liên tiếp.\n" + \
		"[b]• Lá Skip (2⚡)[/b]: Đóng băng toàn bộ quân địch trong 1 lượt.\n" + \
		"[b]• Lá Wild (1⚡)[/b]: Đổi màu ô giúp Tượng đổi chéo linh hoạt.\n" + \
		"[b]• Hố Đen (3⚡)[/b]: Hủy diệt mọi quân tại ô mục tiêu & khóa ô trong 3 lượt.\n" + \
		"[b]• Tái Sinh (2⚡)[/b]: Hồi sinh quân ta vừa bị ăn về ô xuất phát trống.\n" + \
		"[b]• Bẫy Sập (1⚡)[/b]: Đặt bẫy ô trống tiêu diệt địch đi vào."
	guide_content.add_theme_font_size_override("normal_font_size", 10)
	guide_content.add_theme_font_size_override("bold_font_size", 10)
	guide_scroll.add_child(guide_content)

	# Toggle setup
	guide_panel.visible = false # Collapsed by default
	guide_toggle_btn.pressed.connect(func():
		guide_panel.visible = true
		guide_toggle_btn.visible = false
	)
	close_btn.pressed.connect(func():
		guide_panel.visible = false
		guide_toggle_btn.visible = true
	)

	# ScoreBoard — top-right
	score_board = ScoreBoard.new()
	score_board.position = Vector2(vp_size.x - 230, 10)
	score_board.size = Vector2(220, 0)
	ui_layer.add_child(score_board)

	# Hand UI — placed on the left side (collapsible, doesn't block board)
	hand_ui = HandUI.new(card_mgr)
	hand_ui.card_selected.connect(_on_card_selected)
	hand_ui.card_deselected.connect(_on_card_deselected)
	hand_ui.end_turn_pressed.connect(_on_end_turn_pressed)
	ui_layer.add_child(hand_ui)

	# ── Adventure UI ──────────────────────────────────────────────
	adv_hud = AdventureHUD.new()
	adv_hud.visible = false
	ui_layer.add_child(adv_hud)
	
	left_panel = LeftPanel.new()
	left_panel.position = Vector2(0, 58)
	left_panel.size.y = vp_size.y - 58
	left_panel.visible = false
	ui_layer.add_child(left_panel)
	
	right_panel = RightPanel.new()
	right_panel.position = Vector2(vp_size.x - 185, 58)
	right_panel.size.y = vp_size.y - 58
	right_panel.visible = false
	ui_layer.add_child(right_panel)

	# Shop UI
	shop_ui = ShopUI.new(card_mgr)
	shop_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shop_ui.shop_closed.connect(_on_shop_closed)
	ui_layer.add_child(shop_ui)

	# Round Result — full screen overlay
	round_result = RoundResult.new()
	round_result.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	round_result.continue_pressed.connect(_on_next_round)
	round_result.retry_pressed.connect(_on_retry)
	round_result.menu_pressed.connect(_on_menu)
	ui_layer.add_child(round_result)

	# Check alert label
	check_label = Label.new()
	check_label.add_theme_font_size_override("font_size", 32)
	check_label.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	check_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	check_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	check_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	check_label.position.y = 60
	check_label.visible = false
	ui_layer.add_child(check_label)

# ── Mode Selection Popup ──────────────────────────────────────────────────

func _show_mode_selection():
	game_ended = true # Pause game during selection
	
	side_popup = Control.new()
	side_popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(side_popup)
	
	var overlay = ColorRect.new()
	overlay.color = Color(0.08, 0.08, 0.12, 0.85)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	side_popup.add_child(overlay)
	
	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	side_popup.add_child(center)
	
	var panel = PanelContainer.new()
	var ps = StyleBoxFlat.new()
	ps.bg_color = Color(0.12, 0.11, 0.16)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		ps.set(c, 16)
	ps.content_margin_left = 50; ps.content_margin_right = 50
	ps.content_margin_top = 40; ps.content_margin_bottom = 40
	ps.border_width_left = 2; ps.border_width_right = 2
	ps.border_width_top = 2; ps.border_width_bottom = 2
	ps.border_color = Color(0.85, 0.7, 0.35, 0.7)
	panel.add_theme_stylebox_override("panel", ps)
	center.add_child(panel)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 20)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)
	
	var title = Label.new()
	title.text = "CHỌN CHẾ ĐỘ CHƠI"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	
	var desc = Label.new()
	desc.text = "Phiêu lưu vượt ải đầy thử thách hay giải trí thư giãn vô tận?"
	desc.add_theme_font_size_override("font_size", 13)
	desc.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(desc)
	
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 24)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(hbox)
	
	var btn_adv = _make_side_button("🏆 PHIÊU LƯU", Color(0.18, 0.35, 0.6), Color.WHITE)
	btn_adv.pressed.connect(func():
		GameManager.game_mode = GameManager.GameMode.ADVENTURE
		side_popup.queue_free()
		_show_side_selection()
	)
	hbox.add_child(btn_adv)
	
	var btn_cas = _make_side_button("🎮 GIẢI TRÍ", Color(0.18, 0.52, 0.33), Color.WHITE)
	btn_cas.pressed.connect(func():
		GameManager.game_mode = GameManager.GameMode.CASUAL
		side_popup.queue_free()
		_show_side_selection()
	)
	hbox.add_child(btn_cas)

# ── Side Selection Popup ──────────────────────────────────────────────────

func _show_side_selection():
	game_ended = true # Pause game during selection
	
	side_popup = Control.new()
	side_popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(side_popup)
	
	var overlay = ColorRect.new()
	overlay.color = Color(0.08, 0.08, 0.12, 0.85)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	side_popup.add_child(overlay)
	
	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	side_popup.add_child(center)
	
	var panel = PanelContainer.new()
	var ps = StyleBoxFlat.new()
	ps.bg_color = Color(0.12, 0.11, 0.16)
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		ps.set(c, 16)
	ps.content_margin_left = 50; ps.content_margin_right = 50
	ps.content_margin_top = 40; ps.content_margin_bottom = 40
	ps.border_width_left = 2; ps.border_width_right = 2
	ps.border_width_top = 2; ps.border_width_bottom = 2
	ps.border_color = Color(0.85, 0.7, 0.35, 0.7)
	panel.add_theme_stylebox_override("panel", ps)
	center.add_child(panel)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 20)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)
	
	var title = Label.new()
	title.text = "CHỌN QUÂN CỜ CỦA BẠN"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	
	var desc = Label.new()
	#desc.text = "Quân của bạn chọn sẽ luôn đi từ DƯỚI lên"
	desc.add_theme_font_size_override("font_size", 14)
	desc.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(desc)
	
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 24)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(hbox)
	
	# White button
	var btn_white = _make_side_button("🤍 QUÂN TRẮNG", Color(0.9, 0.9, 0.9), Color.BLACK)
	btn_white.pressed.connect(func(): _select_side(true))
	hbox.add_child(btn_white)
	
	# Black button
	var btn_black = _make_side_button("🖤 QUÂN ĐEN", Color(0.1, 0.1, 0.1), Color.WHITE)
	btn_black.pressed.connect(func(): _select_side(false))
	hbox.add_child(btn_black)

func _make_side_button(text: String, bg_col: Color, fg_col: Color) -> Button:
	var b = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(180, 80)
	var style = StyleBoxFlat.new()
	style.bg_color = bg_col
	for c in ["corner_radius_top_left","corner_radius_top_right",
			  "corner_radius_bottom_left","corner_radius_bottom_right"]:
		style.set(c, 12)
	style.border_width_left = 2; style.border_width_right = 2
	style.border_width_top = 2; style.border_width_bottom = 2
	style.border_color = Color(0.85, 0.7, 0.35, 0.5)
	b.add_theme_stylebox_override("normal", style)
	
	var style_hover = style.duplicate()
	style_hover.bg_color = bg_col.lightened(0.15) if bg_col.v < 0.5 else bg_col.darkened(0.15)
	b.add_theme_stylebox_override("hover", style_hover)
	
	b.add_theme_color_override("font_color", fg_col)
	b.add_theme_color_override("font_hover_color", fg_col)
	b.add_theme_font_size_override("font_size", 16)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b

func _select_side(is_white: bool):
	GameManager.player_is_white = is_white
	side_popup.queue_free()
	game_ended = false
	
	# Initialize AI with opposite side
	ai_player = AIPlayer.new(board_data, move_gen, not is_white)
	
	# Apply stage layout if in Adventure Mode
	_apply_stage_setup()
	
	var vp_size = get_viewport_rect().size
	if GameManager.game_mode == GameManager.GameMode.ADVENTURE:
		round_hud.visible = false
		score_board.visible = false
		guide_toggle_btn.visible = false
		guide_panel.visible = false
		
		adv_hud.visible = true
		left_panel.visible = true
		right_panel.visible = true
		
		hand_ui.set_adventure_mode(true)
		
		# Center board between left and right panels
		var board_w = vp_size.x - 185 * 2
		var board_h = vp_size.y - 58 - 155
		scale = Vector2(2.5, 2.5)
		position = Vector2(185 + board_w / 2.0, 58 + board_h / 2.0 - 15)
	else:
		round_hud.visible = true
		score_board.visible = true
		guide_toggle_btn.visible = true
		
		adv_hud.visible = false
		left_panel.visible = false
		right_panel.visible = false
		
		hand_ui.set_adventure_mode(false)
		
		scale = Vector2(3.5, 3.5)
		position = Vector2(vp_size.x / 2.0, (vp_size.y / 2.0) - 35)
	
	renderer.display_board(board_data.grid, board_data)
	
	# If player is black, White AI moves first
	if not is_white:
		white_turn = true
		_schedule_ai_move()
	else:
		white_turn = true

# ── Stage Setup (Adventure Mode) ─────────────────────────────────────────

func _apply_stage_setup():
	active_boss_effect = ""
	boss_phase = 0
	yin_yang_mana_drain_pending = false
	ai_draw_two_counter = 0
	board_data.portals.clear()

	if GameManager.game_mode != GameManager.GameMode.ADVENTURE:
		return

	var stage = GameManager.get_current_adventure_stage()
	if stage == null:
		return

	active_boss_effect = stage.boss_effect_id
	var ai_is_white = not GameManager.player_is_white
	var ai_sign = 1 if ai_is_white else -1   # sign of AI pieces

	match stage.boss_effect_id:
		"advisor_guard":
			# Act 1-2: Advisor (Sĩ) guards AI King  → place advisor next to AI King
			# Find AI king position
			for r in range(8):
				for c in range(8):
					if board_data.get_piece(r, c) == 6 * ai_sign:
						# Place Sĩ in one adjacent diagonal if empty
						for dr in [-1, 1]:
							for dc in [-1, 1]:
								var nr = r + dr; var nc = c + dc
								if BoardData.is_valid_pos(nr, nc) and board_data.get_piece(nr, nc) == 0:
									board_data.set_piece(nr, nc, 8 * ai_sign)
									return

		"xe_bao_boss":
			# Act 1-3: AI starts with 3 Rooks total (default is 2) — add an extra Rook
			# Find an open square in the AI back row area
			for c in [2, 3, 4, 5]:
				var r = 7 if ai_is_white else 0
				if board_data.get_piece(r, c) == 0:
					board_data.set_piece(r, c, 4 * ai_sign)
					break

		"cannon_ambush":
			# Act 2-1: AI gets a Cannon placed behind a pawn
			var pawn_row = 6 if ai_is_white else 1
			var cannon_row = 7 if ai_is_white else 0
			# Find an empty spot in back row to place cannon
			for c in [1, 2, 3, 4, 5, 6]:
				if board_data.get_piece(cannon_row, c) == 0:
					board_data.set_piece(cannon_row, c, 7 * ai_sign)
					break

		"freeze_zones":
			# Act 2-2: 2 tiles are frozen (no pieces can enter)
			# Place freeze effect on 2 center squares
			board_data.add_tile_effect(3, 3, "black_hole", 999)  # permanent for match
			board_data.add_tile_effect(4, 4, "black_hole", 999)

		"go_surround":
			# Act 4-1: AI scatters 4 Go Stones on strategic squares
			var go_positions = [[2,1], [2,6], [5,1], [5,6]]
			for pos in go_positions:
				if board_data.get_piece(pos[0], pos[1]) == 0:
					board_data.set_piece(pos[0], pos[1], 10 * ai_sign)

		"chessmaster_chaos":
			# Act 5-1: Setup AI with 2 Cannons, 2 Dragons, 4 Go Stones
			boss_phase = 1
			var chaos_layout = [
				[0, 1, 7 * ai_sign], [0, 6, 7 * ai_sign],  # 2 Cannons
				[1, 2, 12 * ai_sign], [1, 5, 12 * ai_sign], # 2 Dragons
				[2, 1, 10 * ai_sign], [2, 2, 10 * ai_sign],  # Go Stones
				[2, 5, 10 * ai_sign], [2, 6, 10 * ai_sign],
			]
			for entry in chaos_layout:
				var r = entry[0]; var c = entry[1]; var piece = entry[2]
				if board_data.get_piece(r, c) == 0:
					board_data.set_piece(r, c, piece)

		"magic_portals":
			# Act 3-2: Add 2 pairs of portals
			board_data.portals[Vector2(1, 3)] = Vector2(6, 4)
			board_data.portals[Vector2(6, 4)] = Vector2(1, 3)

		"silence_boss":
			# Act 3-3: Silence (disable) 2 random cards in player hand at start
			if card_mgr.hand.size() >= 2:
				_show_check_alert("🔇 Trùm khóa 2 lá bài của bạn!")
				# Mark first 2 cards as silenced by removing them
				card_mgr.hand.pop_back()
				if card_mgr.hand.size() > 0:
					card_mgr.hand.pop_back()
				card_mgr.hand_changed.emit()

# ── Input & Clicking ─────────────────────────────────────────────────────

func _input(event):
	if game_ended or ai_thinking:
		return
	var player_turn = (white_turn == GameManager.player_is_white)
	if not player_turn:
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _is_mouse_out():
			if targeting_mode:
				_cancel_card_targeting()
			else:
				_clear_selection()
			return
		var cell = _mouse_to_cell()
		if cell.x < 0: return

		if targeting_mode:
			_handle_card_target(int(cell.y), int(cell.x))
		else:
			_handle_click(int(cell.y), int(cell.x))

# ── Input helpers ────────────────────────────────────────────────────────

func _mouse_to_cell() -> Vector2:
	var local_mouse = get_local_mouse_position()
	var col = int((local_mouse.x + (BOARD_SIZE * CELL_WIDTH / 2.0)) / CELL_WIDTH)
	var row = int((local_mouse.y + (BOARD_SIZE * CELL_WIDTH / 2.0)) / CELL_WIDTH)
	if col < 0 or col >= BOARD_SIZE or row < 0 or row >= BOARD_SIZE:
		return Vector2(-1, -1)
	
	# Flip click coordinate if player side demands it
	var grid_col = col
	var grid_row = row
	if GameManager.player_is_white:
		grid_row = BOARD_SIZE - 1 - row
		grid_col = col
	else:
		grid_row = row
		grid_col = BOARD_SIZE - 1 - col
	return Vector2(grid_col, grid_row)

func _is_mouse_out() -> bool:
	var local_mouse = get_local_mouse_position()
	var limit = (BOARD_SIZE * CELL_WIDTH) / 2.0
	return local_mouse.x < -limit or local_mouse.x > limit \
		or local_mouse.y < -limit or local_mouse.y > limit

# ── Click handling ───────────────────────────────────────────────────────

func _handle_click(row: int, col: int):
	if not selecting:
		_try_select(row, col)
	else:
		var clicked_pos = Vector2(col, row)
		if clicked_pos in current_moves:
			_do_player_move(int(selected_piece.y), int(selected_piece.x), row, col)
		else:
			_try_select(row, col)

func _try_select(row: int, col: int):
	var piece = board_data.get_piece(row, col)
	var is_player_piece = (piece > 0) if GameManager.player_is_white else (piece < 0)
	var player_turn = (white_turn == GameManager.player_is_white)
	
	if piece != 0 and is_player_piece and player_turn:
		if board_data.is_frozen(row, col):
			_show_check_alert("❄ Quân này đang bị đóng băng!")
			return
		selected_piece = Vector2(col, row)
		current_moves = _get_filtered_moves(row, col)
		selecting = true
		renderer.show_dots(current_moves)
	else:
		_clear_selection()

func _get_filtered_moves(row: int, col: int) -> Array:
	var moves = move_gen.get_legal_moves(row, col)
	var filtered: Array = []
	for m in moves:
		var tr = int(m.y)
		var tc = int(m.x)
		if board_data.is_black_hole(tr, tc) or board_data.is_frozen(tr, tc):
			continue
		var target = board_data.get_piece(tr, tc)
		if target != 0 and board_data.is_shielded(tr, tc):
			continue
		filtered.append(m)
	return filtered

func _clear_selection():
	selected_piece = Vector2(-1, -1)
	current_moves.clear()
	selecting = false
	renderer.clear_dots()

# ── Card system ──────────────────────────────────────────────────────────

func _on_card_selected(card: CardResource):
	_clear_selection()
	selected_card = card
	if card.needs_target():
		targeting_mode = true
		_show_check_alert("🎯 Chọn ô mục tiêu cho: %s" % card.card_name)
	else:
		_play_selected_card(-1, -1)

func _on_card_deselected():
	_cancel_card_targeting()

func _handle_card_target(row: int, col: int):
	if selected_card == null:
		_cancel_card_targeting()
		return
	_play_selected_card(row, col)

func _play_selected_card(row: int, col: int):
	if selected_card == null:
		return

	var card = selected_card
	var success = card_mgr.play_card(card, board_data, row, col)

	if success:
		if card is CardEffects.DrawTwoCard:
			extra_move_granted = true

		# Check Go captures
		var captured = board_data.check_go_captures(GameManager.player_is_white)
		for p_val in captured:
			GameManager.add_capture(p_val)
			_score_capture(p_val, -1, -1)

		_show_check_alert("✦ %s đã được sử dụng!" % card.card_name)

		# Yin-Yang Boss (Act 4-3): using a spell will drain 1 max mana next turn
		if active_boss_effect == "yin_yang_boss":
			yin_yang_mana_drain_pending = true

		renderer.display_board(board_data.grid, board_data)
		_cancel_card_targeting()
		_update_hud()
	else:
		_show_check_alert("✖ Không thể sử dụng ở đây!")

func _cancel_card_targeting():
	selected_card = null
	targeting_mode = false
	hand_ui.deselect()
	renderer.clear_dots()

func _on_end_turn_pressed():
	if (white_turn != GameManager.player_is_white) or game_ended or ai_thinking:
		return
	
	var rm = GameManager.round_manager
	rm.on_player_move()
	
	_clear_selection()
	_cancel_card_targeting()
	
	white_turn = not white_turn
	renderer.update_turn_indicator(white_turn)
	_update_hud()
	
	if _check_end_conditions():
		return
		
	_schedule_ai_move()

# ── Player move (White/Black) ───────────────────────────────────────────

func _do_player_move(from_row: int, from_col: int, to_row: int, to_col: int):
	var rm = GameManager.round_manager
	var target_piece = board_data.get_piece(to_row, to_col)
	var moving_piece = board_data.get_piece(from_row, from_col)
	var is_en_passant = abs(moving_piece) == 1 and from_col != to_col and target_piece == 0

	move_exec.execute(from_row, from_col, to_row, to_col)
	board_data.move_modifier(from_row, from_col, to_row, to_col)

	if board_data.trigger_trap(to_row, to_col):
		pass

	# Long Vương Drop Skill
	if abs(moving_piece) == 12 and target_piece != 0:
		var sum_card = CardEffects.create_dynamic_summon(abs(target_piece))
		if card_mgr.hand.size() < card_mgr.max_hand_size:
			card_mgr.hand.append(sum_card)
			card_mgr.hand_changed.emit()
			_show_check_alert("⚔️ Long Vương thu phục: %s" % sum_card.card_name)

	# Queen Extra Move Skill
	var is_queen = abs(moving_piece) == 5
	if is_queen and board_data.queen_extra_move_pending:
		extra_move_granted = true
		board_data.queen_extra_move_pending = false

	if target_piece != 0:
		GameManager.add_capture(target_piece)
		_score_capture(target_piece, to_row, to_col, abs(moving_piece))
	elif is_en_passant:
		GameManager.add_capture(-1 if GameManager.player_is_white else 1)
		_score_capture(-1 if GameManager.player_is_white else 1, to_row, to_col, abs(moving_piece))

	# Check Go captures after moving
	var captured = board_data.check_go_captures(GameManager.player_is_white)
	for p_val in captured:
		GameManager.add_capture(p_val)
		_score_capture(p_val, -1, -1, 0)

	if extra_move_granted:
		extra_move_granted = false
		_clear_selection()
		renderer.display_board(board_data.grid, board_data)
		_update_hud()
		return
	else:
		rm.on_player_move()

	if rm.moves_used > 0 and rm.moves_used % 3 == 0:
		card_mgr.draw_cards(1)

	# Yin-Yang Boss (Act 4-3): next turn max mana drain if used a spell
	if yin_yang_mana_drain_pending:
		yin_yang_mana_drain_pending = false
		card_mgr.max_mana = max(1, card_mgr.max_mana - 1)
		_show_check_alert("☯ Âm Dương Đảo Lộn! Mana tối đa -1")

	# Act 5-1: Update boss phase based on score
	if active_boss_effect == "chessmaster_chaos":
		var cur_score = rm.current_score
		if boss_phase < 2 and cur_score >= 200000:
			boss_phase = 2
			# Phase 2: Remove all cards from hand & deal 4 new ones
			card_mgr.hand.clear()
			card_mgr.draw_cards(4)
			# Make all white tiles dangerous — mark them as traps
			for r in range(8):
				for c in range(8):
					if (r + c) % 2 == 0 and not board_data.has_tile_effect(r, c):
						board_data.add_tile_effect(r, c, "black_hole", 9999)
			_show_check_alert("👑 GIAI ĐOẠN 2: Đảo Ngược Thực Tại! Ô Trắng là Bẫy!")
			renderer.display_board(board_data.grid, board_data)
		elif boss_phase < 3 and cur_score >= 400000:
			boss_phase = 3
			_show_check_alert("💀 GIAI ĐOẠN 3: Cuộc Chiếu Bí Tử Thần!")

	# Toggle turn
	white_turn = not white_turn
	renderer.update_turn_indicator(white_turn)
	_clear_selection()
	renderer.display_board(board_data.grid, board_data)
	_update_hud()

	if _check_end_conditions():
		return

	# Check bonus if player gives check to AI
	if move_gen.is_in_check(not GameManager.player_is_white, board_data.grid):
		var check_info = rm.scoring.calculate_check_score()
		rm.add_score(check_info.score)
		_show_check_alert("⚠ CHIẾU! +%d điểm" % check_info.score)
		_update_hud()
		round_hud.show_combo(check_info.chips, check_info.mult, check_info.score)

	if rm.is_round_won():
		_round_won()
		return

	_schedule_ai_move()

# ── AI move ─────────────────────────────────────────────────────────────

func _schedule_ai_move():
	ai_thinking = true
	var timer = get_tree().create_timer(AI_DELAY)
	timer.timeout.connect(_do_ai_move)

func _do_ai_move():
	if game_ended:
		ai_thinking = false
		return

	var move = ai_player.get_best_move()
	if move.is_empty():
		ai_thinking = false
		_check_end_conditions()
		return

	var from_r = int(move.from.y)
	var from_c = int(move.from.x)
	var to_r = int(move.to.y)
	var to_c = int(move.to.x)

	if board_data.is_frozen(from_r, from_c):
		var alt = _get_ai_unfrozen_move()
		if alt.is_empty():
			ai_thinking = false
			white_turn = GameManager.player_is_white
			renderer.update_turn_indicator(white_turn)
			board_data.tick_effects()
			card_mgr.on_new_turn()
			_update_hud()
			return
		from_r = int(alt.from.y); from_c = int(alt.from.x)
		to_r = int(alt.to.y); to_c = int(alt.to.x)

	var target_piece = board_data.get_piece(to_r, to_c)

	if target_piece != 0 and board_data.is_shielded(to_r, to_c):
		board_data.piece_modifiers.erase(Vector2(to_c, to_r))
		board_data.set_piece(from_r, from_c, 0)
	else:
		if board_data.is_trap(to_r, to_c):
			board_data.set_piece(from_r, from_c, 0)
			board_data.trigger_trap(to_r, to_c)
			_show_check_alert("💥 Quân địch dính bẫy!")
		else:
			move_exec.execute(from_r, from_c, to_r, to_c)
			if target_piece != 0:
				GameManager.add_capture(target_piece)
				board_data.last_captured_player_piece = target_piece

	# Check Go captures after AI moves
	board_data.check_go_captures(GameManager.player_is_white)

	# End of turn ticks
	board_data.tick_effects()
	card_mgr.on_new_turn()

	white_turn = GameManager.player_is_white
	ai_thinking = false
	renderer.update_turn_indicator(white_turn)
	renderer.display_board(board_data.grid, board_data)

	if _check_end_conditions():
		return

	if move_gen.is_in_check(GameManager.player_is_white, board_data.grid):
		_show_check_alert("⚠ CHIẾU! — Bạn bị chiếu tướng")

	# Act 3-1: AI gets a second move every 3 turns
	if active_boss_effect == "uno_draw_two":
		ai_draw_two_counter += 1
		if ai_draw_two_counter % 3 == 0:
			_show_check_alert("🎴 UNO +2! Địch đi thêm 1 lượt!")
			var extra_move = ai_player.get_best_move()
			if not extra_move.is_empty():
				var er = int(extra_move.from.y); var ec = int(extra_move.from.x)
				var etr = int(extra_move.to.y); var etc = int(extra_move.to.x)
				move_exec.execute(er, ec, etr, etc)
				renderer.display_board(board_data.grid, board_data)

	# Act 5-1 Phase 3: AI gets 2 moves per turn
	if active_boss_effect == "chessmaster_chaos" and boss_phase >= 3:
		_show_check_alert("💀 GIAI ĐOẠN 3: Địch đi 2 quân!")
		var extra_move2 = ai_player.get_best_move()
		if not extra_move2.is_empty():
			var er2 = int(extra_move2.from.y); var ec2 = int(extra_move2.from.x)
			var etr2 = int(extra_move2.to.y); var etc2 = int(extra_move2.to.x)
			move_exec.execute(er2, ec2, etr2, etc2)
			renderer.display_board(board_data.grid, board_data)

	_update_hud()

func _get_ai_unfrozen_move() -> Dictionary:
	var ai_is_white = not GameManager.player_is_white
	for r in range(BOARD_SIZE):
		for c in range(BOARD_SIZE):
			var p = board_data.get_piece(r, c)
			var is_ai = (p > 0) if ai_is_white else (p < 0)
			if p != 0 and is_ai and not board_data.is_frozen(r, c):
				var moves = move_gen.get_legal_moves(r, c)
				if moves.size() > 0:
					return {"from": Vector2(c, r), "to": moves[0]}
	return {}

# ── Scoring ──────────────────────────────────────────────────────────────

func _score_capture(piece_value: int, _to_row: int, _to_col: int, moving_piece_type: int = 0):
	var rm = GameManager.round_manager
	var info = rm.scoring.calculate_capture_score(piece_value)
	
	# 10 Spades card bonus (+50 Chips)
	if board_data.ten_of_spades_active and moving_piece_type in [2, 4, 9]:
		info.chips += 50
		info.score = int(info.chips * info.mult)
		
	# Advisor near King passive (+10 Multiplier)
	if board_data.is_advisor_near_king(GameManager.player_is_white):
		info.mult += 10.0
		info.score = int(info.chips * info.mult)

	# Act 5-1 Phase 3: double score on any capture
	if active_boss_effect == "chessmaster_chaos" and boss_phase >= 3:
		info.mult *= 2.0
		info.score = int(info.chips * info.mult)
		
	rm.add_score(info.score)
	var screen_center = get_viewport_rect().size / 2.0
	ScorePopup.spawn(ui_layer, Vector2(screen_center.x, screen_center.y - 50),
		info.chips, info.mult, info.score)
	_update_hud()
	
	if GameManager.game_mode == GameManager.GameMode.ADVENTURE:
		right_panel.show_combo(info.chips, info.mult, info.score)
	else:
		round_hud.show_combo(info.chips, info.mult, info.score)

# ── End conditions ───────────────────────────────────────────────────────

func _check_end_conditions() -> bool:
	var rm = GameManager.round_manager
	var player_turn = (white_turn == GameManager.player_is_white)
	if not move_gen.has_any_legal_move(white_turn):
		game_ended = true
		if move_gen.is_in_check(white_turn, board_data.grid):
			if player_turn:
				GameManager.update_best()
				round_result.show_lose(rm, "Bạn đã bị chiếu hết!")
			else:
				var bonus = rm.scoring.calculate_checkmate_bonus(rm.current_score)
				rm.add_score(bonus)
				_round_won_checkmate()
		else:
			GameManager.update_best()
			round_result.show_lose(rm, "Hòa cờ — Stalemate")
		return true
	if player_turn and rm.is_round_lost():
		game_ended = true
		GameManager.update_best()
		round_result.show_lose(rm, "Hết lượt! Không đủ điểm.")
		return true
	return false

func _round_won():
	game_ended = true
	var rm = GameManager.round_manager
	rm.complete_round()
	GameManager.update_best()
	round_result.show_win(rm)

func _round_won_checkmate():
	game_ended = true
	var rm = GameManager.round_manager
	rm.complete_round()
	GameManager.update_best()
	round_result.show_checkmate_win(rm)

# ── HUD ──────────────────────────────────────────────────────────────────

func _update_hud():
	if GameManager.game_mode == GameManager.GameMode.ADVENTURE:
		adv_hud.update_display(GameManager.round_manager)
		adv_hud.update_mana(card_mgr.mana, card_mgr.max_mana)
		
		var stage = GameManager.get_current_adventure_stage()
		if stage:
			left_panel.update_for_stage(stage.boss_effect_id, stage.stage_name)
			left_panel.clear_statuses()
			if board_data.ten_of_spades_active:
				left_panel.add_status("🃏 10 Bích: Xe/Mã +50 Chips", Color(0.6, 0.8, 1.0))
			if board_data.queen_extra_move_pending:
				left_panel.add_status("👑 Đầm Tép: Hậu đi 2 lần", Color(0.8, 0.6, 1.0))
			if yin_yang_mana_drain_pending:
				left_panel.add_status("☯️ Bị Hút Mana vào lượt sau", Color(1.0, 0.4, 0.4))
	else:
		round_hud.update_display(GameManager.round_manager)
		round_hud.update_mana(card_mgr.mana, card_mgr.max_mana)

# ── Game flow callbacks ──────────────────────────────────────────────────

func _on_next_round():
	round_result.hide_result()
	shop_ui.open_shop(GameManager.round_manager.gold)

func _on_shop_closed():
	GameManager.round_manager.advance_to_next_round()
	card_mgr.on_round_start()
	card_mgr.apply_joker_passives_to_scoring(GameManager.round_manager.scoring)
	_reset_board_keep_side()

func _on_retry():
	round_result.hide_result()
	GameManager.start_new_run()
	card_mgr.reset()
	_reset_board()

func _on_menu():
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func _reset_board():
	board_data.reset()
	GameManager.reset_round()
	move_gen = MoveGenerator.new(board_data)
	move_exec = MoveExecutor.new(board_data)
	white_turn = true
	game_ended = false
	ai_thinking = false
	extra_move_granted = false
	targeting_mode = false
	selected_card = null
	_clear_selection()
	renderer.update_turn_indicator(true)
	_update_hud()
	_show_mode_selection()

func _reset_board_keep_side():
	board_data.reset()
	GameManager.reset_round()
	move_gen = MoveGenerator.new(board_data)
	move_exec = MoveExecutor.new(board_data)
	ai_player = AIPlayer.new(board_data, move_gen, not GameManager.player_is_white)
	white_turn = true
	game_ended = false
	ai_thinking = false
	extra_move_granted = false
	targeting_mode = false
	selected_card = null
	_clear_selection()
	renderer.update_turn_indicator(true)

	# Apply the new stage's layout/boss effects
	_apply_stage_setup()
	
	renderer.display_board(board_data.grid, board_data)
	_update_hud()
	
	if not GameManager.player_is_white:
		_schedule_ai_move()

func _show_check_alert(msg: String):
	check_label.text = msg
	check_label.visible = true
	check_label.modulate.a = 1.0
	var tween = create_tween()
	tween.tween_interval(1.5)
	tween.tween_property(check_label, "modulate:a", 0.0, 0.5)
	tween.tween_callback(func(): check_label.visible = false)
