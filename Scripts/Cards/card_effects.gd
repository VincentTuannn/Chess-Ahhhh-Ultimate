# card_effects.gd
# All concrete card implementations including original spells/buffs and Phase 3 Multiverse piece summons.

class_name CardEffects

# ── Factory: Create all available card types ─────────────────────────────

static func all_card_types() -> Array:
	return [
		create_double_move(),
		create_freeze(),
		create_trap(),
		create_black_hole(),
		create_shield(),
		create_mult_boost(),
		create_chip_boost(),
		create_sniper(),
		# Phase 3 Mercenaries
		create_summon_cannon(),
		create_summon_advisor(),
		create_summon_xiangqi_knight(),
		create_summon_go_stone(),
		create_summon_shogi_silver(),
		create_summon_shogi_dragon()
	]

# ── SPELL: Double Move ──────────────────────────────────────────────────

static func create_double_move() -> CardResource:
	return DoubleMoveCard.new()

class DoubleMoveCard extends CardResource:
	func _init():
		super("Đi Đôi", "Được đi thêm 1 nước trong lượt này", 3,
			CardType.SPELL, TargetMode.NONE, Color(0.3, 0.6, 0.9))
		if ResourceLoader.exists("res://Assets/blue_plus2_1.png"):
			artwork = load("res://Assets/blue_plus2_1.png")

	func apply_effect(board_data: BoardData, _tr: int, _tc: int) -> bool:
		return true

# ── SPELL: Freeze ────────────────────────────────────────────────────────

static func create_freeze() -> CardResource:
	return FreezeCard.new()

class FreezeCard extends CardResource:
	func _init():
		super("Đóng Băng", "Đóng băng 1 quân địch trong 2 lượt", 2,
			CardType.SPELL, TargetMode.ENEMY_PIECE, Color(0.4, 0.8, 0.95))
		if ResourceLoader.exists("res://Assets/blue_skip_1.png"):
			artwork = load("res://Assets/blue_skip_1.png")

	func apply_effect(board_data: BoardData, tr: int, tc: int) -> bool:
		board_data.add_piece_modifier(tr, tc, "freeze", 2)
		return true

# ── TRAP: Hidden Trap ────────────────────────────────────────────────────

static func create_trap() -> CardResource:
	return TrapCard.new()

class TrapCard extends CardResource:
	func _init():
		super("Bẫy Ẩn", "Đặt bẫy ẩn — quân địch đi vào sẽ bị tiêu diệt", 2,
			CardType.TRAP, TargetMode.EMPTY_TILE, Color(0.9, 0.4, 0.3))
		if ResourceLoader.exists("res://Assets/trap_hole.png"):
			artwork = load("res://Assets/trap_hole.png")

	func apply_effect(board_data: BoardData, tr: int, tc: int) -> bool:
		board_data.add_tile_effect(tr, tc, "trap", -1)
		return true

# ── SPELL: Black Hole ────────────────────────────────────────────────────

static func create_black_hole() -> CardResource:
	return BlackHoleCard.new()

class BlackHoleCard extends CardResource:
	func _init():
		super("Hố Đen", "Xóa 1 ô bàn cờ trong 3 lượt — không ai đi vào", 4,
			CardType.SPELL, TargetMode.EMPTY_TILE, Color(0.2, 0.1, 0.3))
		if ResourceLoader.exists("res://Assets/dark_hole.png"):
			artwork = load("res://Assets/dark_hole.png")

	func apply_effect(board_data: BoardData, tr: int, tc: int) -> bool:
		board_data.add_tile_effect(tr, tc, "black_hole", 3)
		return true

# ── BUFF: Shield ─────────────────────────────────────────────────────────

static func create_shield() -> CardResource:
	return ShieldCard.new()

class ShieldCard extends CardResource:
	func _init():
		super("Khiên Bảo Vệ", "Bảo vệ 1 quân khỏi bị ăn trong 2 lượt", 2,
			CardType.BUFF, TargetMode.FRIENDLY_PIECE, Color(0.3, 0.8, 0.4))
		if ResourceLoader.exists("res://Assets/art_shield.png"):
			artwork = load("res://Assets/art_shield.png")

	func apply_effect(board_data: BoardData, tr: int, tc: int) -> bool:
		board_data.add_piece_modifier(tr, tc, "shield", 2)
		return true

# ── JOKER: Multiplier Boost ─────────────────────────────────────────────

static func create_mult_boost() -> CardResource:
	return MultBoostCard.new()

class MultBoostCard extends CardResource:
	func _init():
		super("Joker ×Mult", "Vĩnh viễn +0.5 Multiplier", 0,
			CardType.JOKER, TargetMode.NONE, Color(0.9, 0.7, 0.2))
		if ResourceLoader.exists("res://Assets/wild_1.png"):
			artwork = load("res://Assets/wild_1.png")

	func apply_passive(scoring: ScoringSystem) -> void:
		scoring.multiplier += 0.5

# ── JOKER: Chip Boost ───────────────────────────────────────────────────

static func create_chip_boost() -> CardResource:
	return ChipBoostCard.new()

class ChipBoostCard extends CardResource:
	func _init():
		super("Joker +Chips", "Mỗi quân ăn thêm +10 Chips", 0,
			CardType.JOKER, TargetMode.NONE, Color(0.2, 0.8, 0.6))
		if ResourceLoader.exists("res://Assets/wild_draw4_1.png"):
			artwork = load("res://Assets/wild_draw4_1.png")

	func apply_passive(scoring: ScoringSystem) -> void:
		for key in scoring.BASE_CHIPS:
			scoring.BASE_CHIPS[key] += 10

# ── SPELL: Sniper ────────────────────────────────────────────────────────

static func create_sniper() -> CardResource:
	return SniperCard.new()

class SniperCard extends CardResource:
	func _init():
		super("Bắn Tỉa", "Tiêu diệt 1 quân Tốt địch bất kỳ", 3,
			CardType.SPELL, TargetMode.ENEMY_PIECE, Color(0.8, 0.2, 0.2))
		if ResourceLoader.exists("res://Assets/art_sniper.png"):
			artwork = load("res://Assets/art_sniper.png")

	func apply_effect(board_data: BoardData, tr: int, tc: int) -> bool:
		var piece = board_data.get_piece(tr, tc)
		if abs(piece) == 1:
			board_data.set_piece(tr, tc, 0)
			return true
		return false

	func is_valid_target(board_data: BoardData, row: int, col: int) -> bool:
		if not BoardData.is_valid_pos(row, col):
			return false
		var piece = board_data.get_piece(row, col)
		var player_is_white = GameManager.player_is_white
		var target_pawn = -1 if player_is_white else 1
		return piece == target_pawn

# ── Phase 3: Generic SummonCard Class ────────────────────────────────────

class SummonCard extends CardResource:
	var piece_id: int

	func _init(p_name: String, p_desc: String, p_cost: int, p_piece_id: int, p_color: Color, filename_base: String):
		super(p_name, p_desc, p_cost, CardType.SPELL, TargetMode.EMPTY_TILE, p_color)
		piece_id = p_piece_id
		
		# Load piece texture dynamically based on side selection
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
