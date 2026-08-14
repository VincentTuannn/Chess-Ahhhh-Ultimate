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

# Card status states
var ten_of_spades_active := false
var queen_extra_move_pending := false
var last_captured_player_piece := 0
var tile_color_overrides: Dictionary = {} # Vector2 -> int (0 = dark/black, 1 = light/white)
var portals: Dictionary = {} # Vector2 -> Vector2 (magic portals)

# Tile effects: Dictionary of Vector2 -> { "type": String, "turns": int }
# Types: "trap", "black_hole"
var tile_effects: Dictionary = {}

# Piece modifiers: Dictionary of Vector2 -> { "type": String, "turns": int }
# Types: "freeze", "shield"
var piece_modifiers: Dictionary = {}

func _init():
	reset()

func get_tile_color(row: int, col: int) -> int:
	if tile_color_overrides.has(Vector2(col, row)):
		return tile_color_overrides[Vector2(col, row)]
	return (row + col) % 2

func is_advisor_near_king(is_white: bool) -> bool:
	var king_val = 6 if is_white else -6
	var adv_val = 8 if is_white else -8
	var king_pos = Vector2(-1, -1)
	for r in range(BOARD_SIZE):
		for c in range(BOARD_SIZE):
			if grid[r][c] == king_val:
				king_pos = Vector2(c, r)
				break
		if king_pos.x != -1:
			break
	
	if king_pos.x == -1:
		return false
		
	for dr in [-1, 0, 1]:
		for dc in [-1, 0, 1]:
			if dr == 0 and dc == 0:
				continue
			var nr = int(king_pos.y) + dr
			var nc = int(king_pos.x) + dc
			if is_valid_pos(nr, nc):
				if grid[nr][nc] == adv_val:
					return true
	return false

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
	ten_of_spades_active = false
	queen_extra_move_pending = false
	last_captured_player_piece = 0
	tile_color_overrides.clear()
	portals.clear()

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

# Checks all groups on the board. If a group of pieces of one side has 0 liberties (no orthogonally adjacent 0s), they are captured!
# Returns the list of captured piece values.
func check_go_captures(player_is_white: bool) -> Array:
	var captured_values: Array = []
	var visited = {} # Vector2 -> bool
	
	# We check opponent pieces first, then player pieces (suicide check)
	var sides_to_check = [not player_is_white, player_is_white]
	
	for check_white in sides_to_check:
		for r in range(BOARD_SIZE):
			for c in range(BOARD_SIZE):
				var piece = grid[r][c]
				if piece == 0:
					continue
				var pos = Vector2(c, r)
				if visited.has(pos):
					continue
				
				# If this piece belongs to the current side we are checking
				if is_piece_white(piece) == check_white:
					var group = []
					var liberties = []
					_flood_fill_group(pos, check_white, group, liberties, visited)
					
					if liberties.size() == 0:
						# Group has 0 liberties -> Captured!
						for p in group:
							var val = grid[int(p.y)][int(p.x)]
							# Don't capture kings in Go rules to avoid breaking chess checkmate conditions
							if abs(val) != 6:
								captured_values.append(val)
								grid[int(p.y)][int(p.x)] = 0
								if is_piece_white(val) == GameManager.player_is_white:
									last_captured_player_piece = val
	return captured_values

func _flood_fill_group(start: Vector2, is_white: bool, group: Array, liberties: Array, visited: Dictionary):
	var queue = [start]
	visited[start] = true
	
	while queue.size() > 0:
		var curr = queue.pop_back()
		group.append(curr)
		
		# Check orthogonal neighbors
		var dirs = [Vector2(0, 1), Vector2(0, -1), Vector2(1, 0), Vector2(-1, 0)]
		for d in dirs:
			var n = curr + d
			if is_valid_pos(int(n.y), int(n.x)):
				var val = grid[int(n.y)][int(n.x)]
				if val == 0:
					# This is a liberty. Store it uniquely.
					if not liberties.has(n):
						liberties.append(n)
				elif is_piece_white(val) == is_white:
					if not visited.has(n):
						visited[n] = true
						queue.append(n)
