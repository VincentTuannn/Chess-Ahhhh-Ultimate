# card_effects.gd
# All concrete card implementations.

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
	]

# ── SPELL: Double Move ──────────────────────────────────────────────────

static func create_double_move() -> CardResource:
	return DoubleMoveCard.new()

class DoubleMoveCard extends CardResource:
	func _init():
		super("Đi Đôi", "Được đi thêm 1 nước trong lượt này", 3,
			CardType.SPELL, TargetMode.NONE, Color(0.3, 0.6, 0.9))

	func apply_effect(board_data: BoardData, _tr: int, _tc: int) -> bool:
		# Effect handled by chess.gd — grants extra move
		return true

# ── SPELL: Freeze ────────────────────────────────────────────────────────

static func create_freeze() -> CardResource:
	return FreezeCard.new()

class FreezeCard extends CardResource:
	func _init():
		super("Đóng Băng", "Đóng băng 1 quân địch trong 2 lượt", 2,
			CardType.SPELL, TargetMode.ENEMY_PIECE, Color(0.4, 0.8, 0.95))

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

	func apply_passive(scoring: ScoringSystem) -> void:
		scoring.multiplier += 0.5

# ── JOKER: Chip Boost ───────────────────────────────────────────────────

static func create_chip_boost() -> CardResource:
	return ChipBoostCard.new()

class ChipBoostCard extends CardResource:
	func _init():
		super("Joker +Chips", "Mỗi quân ăn thêm +10 Chips", 0,
			CardType.JOKER, TargetMode.NONE, Color(0.2, 0.8, 0.6))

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

	func apply_effect(board_data: BoardData, tr: int, tc: int) -> bool:
		var piece = board_data.get_piece(tr, tc)
		if abs(piece) == 1:  # Only targets pawns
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
