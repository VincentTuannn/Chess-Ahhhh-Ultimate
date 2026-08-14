# board_renderer.gd
# Handles all visual rendering: drawing pieces on the board, overlays, tile effects, and showing move dots.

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

# Multiverse Piece textures (Phase 3)
const CANNON_WHITE = preload("res://Assets/white_xiangqi_cannon.png")
const CANNON_BLACK = preload("res://Assets/black_xiangqi_cannon.png")
const ADVISOR_WHITE = preload("res://Assets/white_xiangqi_advisor.png")
const ADVISOR_BLACK = preload("res://Assets/black_xiangqi_advisor.png")
const XIANGQI_KNIGHT_WHITE = preload("res://Assets/white_xiangqi_knight.png")
const XIANGQI_KNIGHT_BLACK = preload("res://Assets/black_xiangqi_knight.png")
const GO_STONE_WHITE = preload("res://Assets/white_go_stone.png")
const GO_STONE_BLACK = preload("res://Assets/black_go_stone.png")
const SHOGI_SILVER = preload("res://Assets/shogi_silver.png")
const SHOGI_DRAGON = preload("res://Assets/shogi_dragon.png")

# Board Overlay textures
const FREEZE_OVERLAY = preload("res://Assets/freeze_overlay.png")
const SHIELD_OVERLAY = preload("res://Assets/shield_overlay.png")
const TRAP_TILE = preload("res://Assets/trap_tile.png")
const BLACK_HOLE_TILE = preload("res://Assets/black_hole_tile.png")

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

func display_board(grid: Array, board_data: BoardData = null):
	for child in pieces_node.get_children():
		child.queue_free()

	for i in BOARD_SIZE:
		for j in BOARD_SIZE:
			var cell_pos = cell_position(j, i)

			# 1. Draw tile effects (Traps and Black Holes)
			if board_data != null:
				if board_data.is_black_hole(i, j):
					_create_sprite(BLACK_HOLE_TILE, cell_pos)
				elif board_data.is_trap(i, j):
					_create_sprite(TRAP_TILE, cell_pos)
				
				# Render tile color overrides (Wild card)
				if board_data.tile_color_overrides.has(Vector2(j, i)):
					var color_val = board_data.tile_color_overrides[Vector2(j, i)]
					var overlay = ColorRect.new()
					pieces_node.add_child(overlay)
					overlay.size = Vector2(CELL_WIDTH, CELL_WIDTH)
					overlay.position = cell_pos - Vector2(CELL_WIDTH / 2.0, CELL_WIDTH / 2.0)
					if color_val == 0:
						overlay.color = Color(0.5, 0.2, 0.8, 0.45) # purple tint for dark override
					else:
						overlay.color = Color(0.95, 0.85, 0.3, 0.45) # yellow tint for light override
				
				# Render portal overlays (Act 3-2)
				if board_data.portals.has(Vector2(j, i)):
					var p_overlay = ColorRect.new()
					pieces_node.add_child(p_overlay)
					p_overlay.size = Vector2(CELL_WIDTH, CELL_WIDTH)
					p_overlay.position = cell_pos - Vector2(CELL_WIDTH / 2.0, CELL_WIDTH / 2.0)
					p_overlay.color = Color(0.1, 0.6, 0.9, 0.45) # cyan tint for portals

			# 2. Draw piece itself
			if grid[i][j] != 0:
				_create_sprite(_get_piece_texture(grid[i][j]), cell_pos)

				# 3. Draw piece modifiers (Shields and Ice Freeze)
				if board_data != null:
					if board_data.is_frozen(i, j):
						_create_sprite(FREEZE_OVERLAY, cell_pos)
					if board_data.is_shielded(i, j):
						_create_sprite(SHIELD_OVERLAY, cell_pos)

func _create_sprite(tex: Texture2D, pos: Vector2) -> Sprite2D:
	if not tex:
		return null
	var sprite = TEXTURE_HOLDER.instantiate()
	pieces_node.add_child(sprite)
	sprite.position = pos
	sprite.texture = tex
	var tex_sz = tex.get_size()
	if tex_sz.x > 0:
		var factor = float(CELL_WIDTH) / tex_sz.x
		sprite.scale = Vector2(factor, factor)
	return sprite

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
		-12: return SHOGI_DRAGON
		-11: return SHOGI_SILVER
		-10: return GO_STONE_BLACK
		-9: return XIANGQI_KNIGHT_BLACK
		-8: return ADVISOR_BLACK
		-7: return CANNON_BLACK
		-6: return BLACK_KING
		-5: return BLACK_QUEEN
		-4: return BLACK_ROOK
		-3: return BLACK_BISHOP
		-2: return BLACK_KNIGHT
		-1: return BLACK_PAWN
		1: return WHITE_PAWN
		2: return WHITE_KNIGHT
		3: return WHITE_BISHOP
		4: return WHITE_ROOK
		5: return WHITE_QUEEN
		6: return WHITE_KING
		7: return CANNON_WHITE
		8: return ADVISOR_WHITE
		9: return XIANGQI_KNIGHT_WHITE
		10: return GO_STONE_WHITE
		11: return SHOGI_SILVER
		12: return SHOGI_DRAGON
	return null
