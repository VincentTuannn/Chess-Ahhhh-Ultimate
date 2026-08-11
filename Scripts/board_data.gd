# board_data.gd
# Manages the board state array, piece values, tile effects, and piece modifiers.

class_name BoardData

const BOARD_SIZE = 8

# Piece value mapping:
# -6 = black king, -5 = black queen, -4 = black rook
# -3 = black bishop, -2 = black knight, -1 = black pawn
#  0 = empty
#  1 = white pawn, 2 = white knight, 3 = white bishop
#  4 = white rook, 5 = white queen, 6 = white king

var grid: Array = []

# Advanced rules state
var white_king_moved := false
var black_king_moved := false
var white_rook_left_moved := false
var white_rook_right_moved := false
var black_rook_left_moved := false
var black_rook_right_moved := false
var en_passant_target := Vector2(-1, -1)

# Tile effects: Dictionary of Vector2 -> { "type": String, "turns": int }
# Types: "trap", "black_hole"
var tile_effects: Dictionary = {}

# Piece modifiers: Dictionary of Vector2 -> { "type": String, "turns": int }
# Types: "freeze", "shield"
var piece_modifiers: Dictionary = {}

func _init():
	reset()

func reset():
	grid = [
		[4, 2, 3, 5, 6, 3, 2, 4],
		[1, 1, 1, 1, 1, 1, 1, 1],
		[0, 0, 0, 0, 0, 0, 0, 0],
		[0, 0, 0, 0, 0, 0, 0, 0],
		[0, 0, 0, 0, 0, 0, 0, 0],
		[0, 0, 0, 0, 0, 0, 0, 0],
		[-1, -1, -1, -1, -1, -1, -1, -1],
		[-4, -2, -3, -5, -6, -3, -2, -4]
	]
	white_king_moved = false
	black_king_moved = false
	white_rook_left_moved = false
	white_rook_right_moved = false
	black_rook_left_moved = false
	black_rook_right_moved = false
	en_passant_target = Vector2(-1, -1)
	tile_effects.clear()
	piece_modifiers.clear()

func get_piece(row: int, col: int) -> int:
	return grid[row][col]

func set_piece(row: int, col: int, value: int):
	grid[row][col] = value

func duplicate_grid() -> Array:
	return grid.duplicate(true)

static func is_valid_pos(row: int, col: int) -> bool:
	return row >= 0 and row < BOARD_SIZE and col >= 0 and col < BOARD_SIZE

static func is_piece_white(piece: int) -> bool:
	return piece > 0

# ── Tile Effects ─────────────────────────────────────────────────────────

func add_tile_effect(row: int, col: int, type: String, turns: int):
	tile_effects[Vector2(col, row)] = {"type": type, "turns": turns}

func has_tile_effect(row: int, col: int) -> bool:
	return tile_effects.has(Vector2(col, row))

func get_tile_effect(row: int, col: int) -> Dictionary:
	return tile_effects.get(Vector2(col, row), {})

func is_black_hole(row: int, col: int) -> bool:
	var effect = get_tile_effect(row, col)
	return effect.get("type", "") == "black_hole"

func is_trap(row: int, col: int) -> bool:
	var effect = get_tile_effect(row, col)
	return effect.get("type", "") == "trap"

# ── Piece Modifiers ──────────────────────────────────────────────────────

func add_piece_modifier(row: int, col: int, type: String, turns: int):
	piece_modifiers[Vector2(col, row)] = {"type": type, "turns": turns}

func has_piece_modifier(row: int, col: int, type: String) -> bool:
	var mod = piece_modifiers.get(Vector2(col, row), {})
	return mod.get("type", "") == type

func is_frozen(row: int, col: int) -> bool:
	return has_piece_modifier(row, col, "freeze")

func is_shielded(row: int, col: int) -> bool:
	return has_piece_modifier(row, col, "shield")

# ── Turn tick — decrement effect durations ───────────────────────────────

func tick_effects():
	# Tick tile effects
	var expired_tiles: Array = []
	for pos in tile_effects:
		if tile_effects[pos].turns > 0:
			tile_effects[pos].turns -= 1
			if tile_effects[pos].turns <= 0:
				expired_tiles.append(pos)
	for pos in expired_tiles:
		tile_effects.erase(pos)

	# Tick piece modifiers
	var expired_mods: Array = []
	for pos in piece_modifiers:
		if piece_modifiers[pos].turns > 0:
			piece_modifiers[pos].turns -= 1
			if piece_modifiers[pos].turns <= 0:
				expired_mods.append(pos)
	for pos in expired_mods:
		piece_modifiers.erase(pos)

# When a piece moves, transfer its modifier to new position
func move_modifier(from_row: int, from_col: int, to_row: int, to_col: int):
	var from_key = Vector2(from_col, from_row)
	var to_key = Vector2(to_col, to_row)
	if piece_modifiers.has(from_key):
		piece_modifiers[to_key] = piece_modifiers[from_key]
		piece_modifiers.erase(from_key)

# Check and trigger trap when a piece lands on it
func trigger_trap(row: int, col: int) -> bool:
	if is_trap(row, col):
		tile_effects.erase(Vector2(col, row))
		return true
	return false
