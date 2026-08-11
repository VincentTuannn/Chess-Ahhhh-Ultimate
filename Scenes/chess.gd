# chess.gd
# Main controller: handles input, coordinates between BoardData,
# MoveGenerator, MoveExecutor, and BoardRenderer.

extends Sprite2D

const BOARD_SIZE = 8
const CELL_WIDTH = 18

@onready var pieces = $Pieces
@onready var dots = $Dots
@onready var turn = $Turn

# Sub-systems (initialized in _ready)
var board_data: BoardData
var move_gen: MoveGenerator
var move_exec: MoveExecutor
var renderer: BoardRenderer

# UI overlays
var ui_layer: CanvasLayer
var score_board: ScoreBoard
var game_over_popup: GameOverPopup

# Game state
var white_turn: bool = true
var selecting: bool = false
var current_moves: Array = []
var selected_piece: Vector2 = Vector2(-1, -1)
var game_ended: bool = false

func _ready() -> void:
	# Center and zoom the board
	var window_size = get_viewport_rect().size
	position = window_size / 2.0
	scale = Vector2(4, 4)

	# Initialize sub-systems
	board_data = BoardData.new()
	move_gen = MoveGenerator.new(board_data)
	move_exec = MoveExecutor.new(board_data)
	renderer = BoardRenderer.new(pieces, dots, turn)

	renderer.setup_turn_indicator()
	renderer.display_board(board_data.grid)

	# Setup UI overlay
	_setup_ui()

func _setup_ui():
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 10
	add_child(ui_layer)

	# ScoreBoard — top-right corner
	score_board = ScoreBoard.new()
	score_board.position = Vector2(get_viewport_rect().size.x - 230, 10)
	score_board.size = Vector2(220, 0)
	ui_layer.add_child(score_board)

	# GameOverPopup — full screen overlay
	game_over_popup = GameOverPopup.new()
	game_over_popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game_over_popup.new_game_requested.connect(_on_new_game)
	game_over_popup.menu_requested.connect(_on_menu)
	ui_layer.add_child(game_over_popup)

func _input(event):
	if game_ended:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _is_mouse_out():
			_clear_selection()
			return

		var cell = _mouse_to_cell()
		if cell.x < 0: return
		_handle_click(int(cell.y), int(cell.x))

# ── Input helpers ────────────────────────────────────────────────────────

func _mouse_to_cell() -> Vector2:
	var local_mouse = get_local_mouse_position()
	var col = int((local_mouse.x + (BOARD_SIZE * CELL_WIDTH / 2.0)) / CELL_WIDTH)
	var row = int((local_mouse.y + (BOARD_SIZE * CELL_WIDTH / 2.0)) / CELL_WIDTH)
	if col < 0 or col >= BOARD_SIZE or row < 0 or row >= BOARD_SIZE:
		return Vector2(-1, -1)
	return Vector2(col, row)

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
			_do_move(int(selected_piece.y), int(selected_piece.x), row, col)
		else:
			_try_select(row, col)

func _try_select(row: int, col: int):
	var piece = board_data.get_piece(row, col)
	if piece != 0 and BoardData.is_piece_white(piece) == white_turn:
		selected_piece = Vector2(col, row)
		current_moves = move_gen.get_legal_moves(row, col)
		selecting = true
		renderer.show_dots(current_moves)
	else:
		_clear_selection()

func _clear_selection():
	selected_piece = Vector2(-1, -1)
	current_moves.clear()
	selecting = false
	renderer.clear_dots()

func _do_move(from_row: int, from_col: int, to_row: int, to_col: int):
	# Track captured piece BEFORE the move
	var target_piece = board_data.get_piece(to_row, to_col)

	# Check for en passant capture
	var moving_piece = board_data.get_piece(from_row, from_col)
	var is_en_passant = abs(moving_piece) == 1 and from_col != to_col and target_piece == 0

	move_exec.execute(from_row, from_col, to_row, to_col)

	# Record capture in GameManager
	if target_piece != 0:
		GameManager.add_capture(target_piece)
	elif is_en_passant:
		# En passant: the captured pawn was on from_row, to_col
		var captured_pawn = -1 if moving_piece > 0 else 1
		# Determine the captured pawn value based on who moved
		if moving_piece > 0:
			GameManager.add_capture(-1)  # White captured black pawn
		else:
			GameManager.add_capture(1)   # Black captured white pawn

	# Switch turn
	white_turn = not white_turn
	renderer.update_turn_indicator(white_turn)
	_clear_selection()
	renderer.display_board(board_data.grid)

	# Check for checkmate / stalemate
	if not move_gen.has_any_legal_move(white_turn):
		game_ended = true
		if move_gen.is_in_check(white_turn, board_data.grid):
			var winner = "black" if white_turn else "white"
			GameManager.record_win(winner)
			game_over_popup.show_result(winner, true)
		else:
			GameManager.record_win("draw")
			game_over_popup.show_result("", false)

# ── Game flow callbacks ──────────────────────────────────────────────────

func _on_new_game():
	game_over_popup.hide_popup()
	board_data.reset()
	GameManager.reset_round()
	white_turn = true
	game_ended = false
	_clear_selection()
	renderer.update_turn_indicator(true)
	renderer.display_board(board_data.grid)

func _on_menu():
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
