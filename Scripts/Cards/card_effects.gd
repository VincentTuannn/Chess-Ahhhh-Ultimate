# card_effects.gd
# All concrete card implementations including original spells/buffs and Phase 3 Multiverse piece summons.

class_name CardEffects

static func all_card_types() -> Array:
	return [
		create_ten_of_spades(),
		create_ace_of_hearts(),
		create_queen_of_clubs(),
		create_draw_two(),
		create_skip(),
		create_wild(),
		create_dark_hole(),
		create_monster_reborn(),
		create_trap_hole(),
		# Phase 3 Mercenaries
		create_summon_cannon(),
		create_summon_advisor(),
		create_summon_xiangqi_knight(),
		create_summon_go_stone(),
		create_summon_shogi_silver(),
		create_summon_shogi_dragon()
	]

# 1. Lá 10 Bích
static func create_ten_of_spades() -> CardResource:
	return TenOfSpadesCard.new()

class TenOfSpadesCard extends CardResource:
	func _init():
		super("Lá 10 Bích", "Lượt này: ăn quân bằng Xe hoặc Mã sẽ +50 Chips", 0,
			CardType.SPELL, TargetMode.NONE, Color(0.15, 0.15, 0.25))
		if ResourceLoader.exists("res://Assets/10_Spade.png"):
			artwork = load("res://Assets/10_Spade.png")

	func apply_effect(board_data: BoardData, _tr: int, _tc: int) -> bool:
		board_data.ten_of_spades_active = true
		return true

# 2. Lá Át Cơ
static func create_ace_of_hearts() -> CardResource:
	return AceOfHeartsCard.new()

class AceOfHeartsCard extends CardResource:
	func _init():
		super("Lá Át Cơ", "Hồi lại 1 lượt đi (Move) còn lại", 1,
			CardType.SPELL, TargetMode.NONE, Color(0.9, 0.1, 0.1))
		if ResourceLoader.exists("res://Assets/A_Heart.png"):
			artwork = load("res://Assets/A_Heart.png")

	func apply_effect(_board_data: BoardData, _tr: int, _tc: int) -> bool:
		GameManager.round_manager.moves_used = max(0, GameManager.round_manager.moves_used - 1)
		return true

# 3. Lá Đầm Tép
static func create_queen_of_clubs() -> CardResource:
	return QueenOfClubsCard.new()

class QueenOfClubsCard extends CardResource:
	func _init():
		super("Lá Đầm Tép", "Hậu di chuyển thêm 1 lần nữa trong lượt này", 1,
			CardType.SPELL, TargetMode.NONE, Color(0.2, 0.2, 0.2))
		if ResourceLoader.exists("res://Assets/Q_Club.png"):
			artwork = load("res://Assets/Q_Club.png")

	func apply_effect(board_data: BoardData, _tr: int, _tc: int) -> bool:
		board_data.queen_extra_move_pending = true
		return true

# 4. Lá +2
static func create_draw_two() -> CardResource:
	return DrawTwoCard.new()

class DrawTwoCard extends CardResource:
	func _init():
		super("Lá +2", "Cho phép bạn di chuyển 2 quân liên tiếp trong lượt này", 1,
			CardType.SPELL, TargetMode.NONE, Color(0.1, 0.5, 0.8))
		if ResourceLoader.exists("res://Assets/blue_plus2_1.png"):
			artwork = load("res://Assets/blue_plus2_1.png")

	func apply_effect(_board_data: BoardData, _tr: int, _tc: int) -> bool:
		return true

# 5. Lá Skip
static func create_skip() -> CardResource:
	return SkipCard.new()

class SkipCard extends CardResource:
	func _init():
		super("Lá Skip", "Đóng băng toàn bộ quân địch trong lượt tiếp theo", 2,
			CardType.SPELL, TargetMode.NONE, Color(0.2, 0.7, 0.9))
		if ResourceLoader.exists("res://Assets/blue_skip_1.png"):
			artwork = load("res://Assets/blue_skip_1.png")

	func apply_effect(board_data: BoardData, _tr: int, _tc: int) -> bool:
		var player_is_white = GameManager.player_is_white
		for r in range(BoardData.BOARD_SIZE):
			for c in range(BoardData.BOARD_SIZE):
				var piece = board_data.get_piece(r, c)
				if piece != 0 and BoardData.is_piece_white(piece) != player_is_white:
					board_data.add_piece_modifier(r, c, "freeze", 1)
		return true

# 6. Lá Wild
static func create_wild() -> CardResource:
	return WildCard.new()

class WildCard extends CardResource:
	func _init():
		super("Lá Wild", "Đổi màu 1 ô bàn cờ giúp Tượng chuyển đường đi chéo", 1,
			CardType.SPELL, TargetMode.ANY_TILE, Color(0.8, 0.2, 0.8))
		if ResourceLoader.exists("res://Assets/wild_1.png"):
			artwork = load("res://Assets/wild_1.png")

	func apply_effect(board_data: BoardData, tr: int, tc: int) -> bool:
		var current_color = board_data.get_tile_color(tr, tc)
		var new_color = 1 if current_color == 0 else 0
		board_data.tile_color_overrides[Vector2(tc, tr)] = new_color
		return true

# 7. Lá Hố Đen
static func create_dark_hole() -> CardResource:
	return DarkHoleCard.new()

class DarkHoleCard extends CardResource:
	func _init():
		super("Lá Hố Đen", "Hủy diệt quân đứng trên ô và khóa ô đó trong 3 lượt", 3,
			CardType.SPELL, TargetMode.ANY_TILE, Color(0.1, 0.05, 0.2))
		if ResourceLoader.exists("res://Assets/dark_hole.png"):
			artwork = load("res://Assets/dark_hole.png")

	func apply_effect(board_data: BoardData, tr: int, tc: int) -> bool:
		board_data.set_piece(tr, tc, 0)
		board_data.add_tile_effect(tr, tc, "black_hole", 3)
		return true

# 8. Lá Tái Sinh
static func create_monster_reborn() -> CardResource:
	return MonsterRebornCard.new()

class MonsterRebornCard extends CardResource:
	func _init():
		super("Lá Tái Sinh", "Hồi sinh quân ta vừa bị ăn về hàng xuất phát trống", 2,
			CardType.SPELL, TargetMode.EMPTY_TILE, Color(0.1, 0.7, 0.4))
		if ResourceLoader.exists("res://Assets/monster_reborn.png"):
			artwork = load("res://Assets/monster_reborn.png")

	func is_valid_target(board_data: BoardData, row: int, col: int) -> bool:
		if not super.is_valid_target(board_data, row, col):
			return false
		if board_data.last_captured_player_piece == 0:
			return false
		var player_is_white = GameManager.player_is_white
		if player_is_white:
			return row == 0 or row == 1
		else:
			return row == 6 or row == 7

	func apply_effect(board_data: BoardData, tr: int, tc: int) -> bool:
		if board_data.last_captured_player_piece == 0:
			return false
		board_data.set_piece(tr, tc, board_data.last_captured_player_piece)
		board_data.last_captured_player_piece = 0
		return true

# 9. Lá Bẫy Sập
static func create_trap_hole() -> CardResource:
	return TrapCard.new()

class TrapCard extends CardResource:
	func _init():
		super("Lá Bẫy Sập", "Đặt bẫy ẩn lên 1 ô trống. Địch đi vào sẽ bị tiêu diệt", 1,
			CardType.TRAP, TargetMode.EMPTY_TILE, Color(0.9, 0.4, 0.3))
		if ResourceLoader.exists("res://Assets/trap_hole.png"):
			artwork = load("res://Assets/trap_hole.png")

	func apply_effect(board_data: BoardData, tr: int, tc: int) -> bool:
		board_data.add_tile_effect(tr, tc, "trap", -1)
		return true

# ── Phase 3: Generic SummonCard Class ────────────────────────────────────

class SummonCard extends CardResource:
	var piece_id: int

	func _init(p_name: String, p_desc: String, p_cost: int, p_piece_id: int, p_color: Color, filename_base: String):
		super(p_name, p_desc, p_cost, CardType.SPELL, TargetMode.EMPTY_TILE, p_color)
		piece_id = p_piece_id
		
		var player_is_white = GameManager.player_is_white
		var side = "white" if player_is_white else "black"
		var art_path = ""
		
		if filename_base in ["shogi_silver", "shogi_dragon"]:
			art_path = "res://Assets/%s.png" % filename_base
		else:
			art_path = "res://Assets/%s_%s.png" % [side, filename_base]
			
		if ResourceLoader.exists(art_path):
			artwork = load(art_path)

	func apply_effect(board_data: BoardData, tr: int, tc: int) -> bool:
		var p_val = piece_id if GameManager.player_is_white else -piece_id
		board_data.set_piece(tr, tc, p_val)
		return true

# ── Phase 3: Piece Summon Creation Helpers ───────────────────────────────

static func create_summon_cannon() -> CardResource:
	return SummonCard.new("Mượn Pháo", "Triệu hồi Pháo cờ tướng lên ô trống", 3, 7, Color(0.9, 0.2, 0.2), "xiangqi_cannon")

static func create_summon_advisor() -> CardResource:
	return SummonCard.new("Mượn Sĩ", "Triệu hồi Sĩ cờ tướng lên ô trống", 2, 8, Color(0.7, 0.5, 0.2), "xiangqi_advisor")

static func create_summon_xiangqi_knight() -> CardResource:
	return SummonCard.new("Mượn Mã", "Triệu hồi Mã cờ tướng (bị cản chân) lên ô trống", 3, 9, Color(0.3, 0.7, 0.9), "xiangqi_knight")

static func create_summon_go_stone() -> CardResource:
	return SummonCard.new("Đá Cờ Vây", "Triệu hồi Đá Go. Chặn đường & kích hoạt vây bắt", 1, 10, Color(0.5, 0.5, 0.5), "go_stone")

static func create_summon_shogi_silver() -> CardResource:
	return SummonCard.new("Tướng Bạc", "Triệu hồi Bạc Tướng Shogi đi 5 hướng", 2, 11, Color(0.8, 0.8, 0.8), "shogi_silver")

static func create_summon_shogi_dragon() -> CardResource:
	return SummonCard.new("Long Vương", "Triệu hồi Long Vương Shogi (Xe + Vua)", 4, 12, Color(0.9, 0.8, 0.1), "shogi_dragon")

static func create_dynamic_summon(piece_type: int) -> CardResource:
	var name = "Triệu hồi "
	var desc = "Triệu hồi quân ta lên ô trống"
	var filename = ""
	var cost = 2
	match piece_type:
		1:
			name += "Tốt"
			filename = "pawn"
			cost = 1
		2:
			name += "Mã"
			filename = "knight"
			cost = 2
		3:
			name += "Tượng"
			filename = "bishop"
			cost = 2
		4:
			name += "Xe"
			filename = "rook"
			cost = 3
		5:
			name += "Hậu"
			filename = "queen"
			cost = 4
		7:
			name += "Pháo"
			filename = "xiangqi_cannon"
			cost = 3
		8:
			name += "Sĩ"
			filename = "xiangqi_advisor"
			cost = 2
		9:
			name += "Mã Cờ Tướng"
			filename = "xiangqi_knight"
			cost = 3
		10:
			name += "Đá Vây"
			filename = "go_stone"
			cost = 1
		11:
			name += "Bạc Tướng"
			filename = "shogi_silver"
			cost = 2
		12:
			name += "Long Vương"
			filename = "shogi_dragon"
			cost = 4
		_:
			name += "Quân cờ"
			filename = "pawn"
			cost = 2
	return SummonCard.new(name, desc, cost, piece_type, Color(0.5, 0.7, 0.5), filename)
