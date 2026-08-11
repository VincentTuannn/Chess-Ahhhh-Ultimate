# board_renderer.gd
# Handles all visual rendering: drawing pieces on the board and showing move dots.

class_name BoardRenderer

const CELL_WIDTH = 18
const BOARD_SIZE = 8

const TEXTURE_HOLDER = preload("res://Scenes/texture_holder.tscn")

# Piece textures
const BLACK_BISHOP = preload("res://Assets/black_bishop.png")
const BLACK_KING = preload("res://Assets/black_king.png")
const BLACK_KNIGHT = preload("res://Assets/black_knight.png")
const BLACK_PAWN = preload("res://Assets/black_pawn.png")
const BLACK_QUEEN = preload("res://Assets/black_queen.png")
const BLACK_ROOK = preload("res://Assets/black_rook.png")
const WHITE_BISHOP = preload("res://Assets/white_bishop.png")
const WHITE_KING = preload("res://Assets/white_king.png")
const WHITE_KNIGHT = preload("res://Assets/white_knight.png")
const WHITE_PAWN = preload("res://Assets/white_pawn.png")
const WHITE_QUEEN = preload("res://Assets/white_queen.png")
const WHITE_ROOK = preload("res://Assets/white_rook.png")
const DOT_TEXTURE = preload("res://Assets/Piece_move.png")
const TURN_BLACK = preload("res://Assets/turn-black.png")
const TURN_WHITE = preload("res://Assets/turn-white.png")

var pieces_node: Node2D
var dots_node: Node2D
var turn_node: Sprite2D

func _init(pieces: Node2D, dots: Node2D, turn: Sprite2D):
	pieces_node = pieces
	dots_node = dots
	turn_node = turn

func setup_turn_indicator():
	if turn_node:
		turn_node.texture = TURN_WHITE
		var turn_scale_factor = CELL_WIDTH / 164.0
		turn_node.scale = Vector2(turn_scale_factor, turn_scale_factor)
		turn_node.position = Vector2(0, -90)

func update_turn_indicator(is_white_turn: bool):
	if turn_node:
		turn_node.texture = TURN_WHITE if is_white_turn else TURN_BLACK

func cell_position(col: int, row: int) -> Vector2:
	var visual_col = col
	var visual_row = row
	if GameManager.player_is_white:
		visual_row = BOARD_SIZE - 1 - row
		visual_col = col
	else:
		visual_row = row
		visual_col = BOARD_SIZE - 1 - col
	return Vector2(
		(visual_col * CELL_WIDTH) + (CELL_WIDTH / 2) - (BOARD_SIZE * CELL_WIDTH / 2.0),
		(visual_row * CELL_WIDTH) + (CELL_WIDTH / 2) - (BOARD_SIZE * CELL_WIDTH / 2.0)
	)

func display_board(grid: Array):
	for child in pieces_node.get_children():
		child.queue_free()

	for i in BOARD_SIZE:
		for j in BOARD_SIZE:
			if grid[i][j] != 0:
				var holder = TEXTURE_HOLDER.instantiate()
				pieces_node.add_child(holder)
				holder.position = cell_position(j, i)
				holder.texture = _get_piece_texture(grid[i][j])

func show_dots(moves: Array):
	clear_dots()
	for m in moves:
		var holder = TEXTURE_HOLDER.instantiate()
		dots_node.add_child(holder)
		holder.texture = DOT_TEXTURE
		holder.position = cell_position(int(m.x), int(m.y))

func clear_dots():
	for child in dots_node.get_children():
		child.queue_free()

func _get_piece_texture(piece_value: int) -> Texture2D:
	match piece_value:
		-6: return BLACK_KING
		-5: return BLACK_QUEEN
		-4: return BLACK_ROOK
		-3: return BLACK_BISHOP
		-2: return BLACK_KNIGHT
		-1: return BLACK_PAWN
		6: return WHITE_KING
		5: return WHITE_QUEEN
		4: return WHITE_ROOK
		3: return WHITE_BISHOP
		2: return WHITE_KNIGHT
		1: return WHITE_PAWN
	return null
