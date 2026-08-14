# move_executor.gd
# Executes a validated move on the board: updates the grid, handles castling,
# en passant captures, pawn promotion, and castling rights tracking.

class_name MoveExecutor

var board_data: BoardData

func _init(data: BoardData):
	board_data = data

# Execute a move. Returns a dictionary with metadata about what happened.
func execute(from_row: int, from_col: int, to_row: int, to_col: int) -> Dictionary:
	var piece = board_data.get_piece(from_row, from_col)
	var target_piece = board_data.get_piece(to_row, to_col)
	var result = {
		"is_castling": false,
		"is_en_passant": false,
		"is_promotion": false,
	}

	# Detect special moves
	if abs(piece) == 6 and abs(to_col - from_col) > 1:
		result.is_castling = true
	if abs(piece) == 1 and from_col != to_col and target_piece == 0:
		result.is_en_passant = true

	# Update castling rights
	_update_castling_rights(piece, from_col)

	# Move piece
	board_data.set_piece(to_row, to_col, piece)
	board_data.set_piece(from_row, from_col, 0)

	# Check portal teleportation
	var landing_pos = Vector2(to_col, to_row)
	if board_data.portals.has(landing_pos):
		var dest = board_data.portals[landing_pos]
		if board_data.get_piece(int(dest.y), int(dest.x)) == 0:
			var p = board_data.get_piece(to_row, to_col)
			board_data.set_piece(int(dest.y), int(dest.x), p)
			board_data.set_piece(to_row, to_col, 0)
			to_row = int(dest.y)
			to_col = int(dest.x)

	# Handle castling rook movement
	if result.is_castling:
		_handle_castling_rook(to_row, to_col)

	# Handle en passant capture
	if result.is_en_passant:
		board_data.set_piece(from_row, to_col, 0)

	# Update en passant target for next turn
	board_data.en_passant_target = Vector2(-1, -1)
	if abs(piece) == 1 and abs(to_row - from_row) == 2:
		var dir = 1 if piece > 0 else -1
		board_data.en_passant_target = Vector2(to_col, from_row + dir)

	# Pawn promotion (auto-promote to Queen)
	if abs(piece) == 1:
		if (piece > 0 and to_row == 7) or (piece < 0 and to_row == 0):
			board_data.set_piece(to_row, to_col, 5 if piece > 0 else -5)
			result.is_promotion = true

	return result

# ── Private helpers ──────────────────────────────────────────────────────

func _update_castling_rights(piece: int, from_col: int):
	if piece == 6:
		board_data.white_king_moved = true
	elif piece == -6:
		board_data.black_king_moved = true
	elif piece == 4:
		if from_col == 0: board_data.white_rook_left_moved = true
		if from_col == 7: board_data.white_rook_right_moved = true
	elif piece == -4:
		if from_col == 0: board_data.black_rook_left_moved = true
		if from_col == 7: board_data.black_rook_right_moved = true

func _handle_castling_rook(to_row: int, to_col: int):
	if to_col == 6: # Kingside
		board_data.set_piece(to_row, 5, board_data.get_piece(to_row, 7))
		board_data.set_piece(to_row, 7, 0)
	elif to_col == 2: # Queenside
		board_data.set_piece(to_row, 3, board_data.get_piece(to_row, 0))
		board_data.set_piece(to_row, 0, 0)
