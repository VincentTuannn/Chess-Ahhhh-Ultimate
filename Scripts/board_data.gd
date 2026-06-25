# board_data.gd
# Manages the board state array, piece values, and board-level queries.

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
