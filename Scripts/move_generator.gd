# move_generator.gd
# Responsible for generating pseudo-legal moves and legal moves for all piece types.
# Handles special move logic: castling path validation, en passant, etc.

class_name MoveGenerator

var board_data: BoardData

func _init(data: BoardData):
	board_data = data

# Returns only legal moves (that don't leave own king in check).
func get_legal_moves(row: int, col: int) -> Array:
	var pseudo_moves = get_pseudo_legal_moves(row, col, board_data.grid)
	var legal_moves: Array = []
	var piece = board_data.get_piece(row, col)
	var is_white = BoardData.is_piece_white(piece)

	for m in pseudo_moves:
		var test_grid = board_data.duplicate_grid()
		var to_row = int(m.y)
		var to_col = int(m.x)
		var p = test_grid[row][col]
		test_grid[to_row][to_col] = p
		test_grid[row][col] = 0

		# Simulate en passant capture
		if abs(p) == 1 and col != to_col and board_data.get_piece(to_row, to_col) == 0:
			test_grid[row][to_col] = 0

		if not is_in_check(is_white, test_grid):
			legal_moves.append(m)

	# Filter castling moves: king can't castle through check or while in check
	if abs(piece) == 6:
		for m in legal_moves.duplicate():
			if abs(m.x - col) > 1:
				# Can't castle while in check
				if is_in_check(is_white, board_data.grid):
					legal_moves.erase(m)
				else:
					# Can't castle through an attacked square
					var pass_col = int(col + (1 if m.x > col else -1))
					var test_grid = board_data.duplicate_grid()
					test_grid[row][pass_col] = test_grid[row][col]
					test_grid[row][col] = 0
					if is_in_check(is_white, test_grid):
						legal_moves.erase(m)

	return legal_moves

# Returns all pseudo-legal moves (ignoring whether the king ends up in check).
func get_pseudo_legal_moves(row: int, col: int, current_grid: Array) -> Array:
	var piece = current_grid[row][col]
	var m: Array = []
	var is_white = BoardData.is_piece_white(piece)
	var type = abs(piece)

	if type == 1: # Pawn
		_gen_pawn_moves(row, col, piece, is_white, current_grid, m)
	elif type == 2: # Knight
		_gen_knight_moves(row, col, is_white, current_grid, m)
	elif type == 3 or type == 4 or type == 5: # Bishop, Rook, Queen
		_gen_sliding_moves(row, col, type, is_white, current_grid, m)
		if type == 3:
			var current_color = board_data.get_tile_color(row, col)
			var ortho_dirs = [[-1, 0], [1, 0], [0, -1], [0, 1]]
			for d in ortho_dirs:
				var nr = row + d[0]
				var nc = col + d[1]
				if BoardData.is_valid_pos(nr, nc):
					if board_data.get_tile_color(nr, nc) == current_color:
						var target = current_grid[nr][nc]
						if target == 0 or BoardData.is_piece_white(target) != is_white:
							m.append(Vector2(nc, nr))
	elif type == 6: # King
		_gen_king_moves(row, col, piece, is_white, current_grid, m)
	elif type == 7: # Xiangqi Cannon (Pháo)
		_gen_cannon_moves(row, col, is_white, current_grid, m)
	elif type == 8: # Xiangqi Advisor (Sĩ)
		_gen_advisor_moves(row, col, is_white, current_grid, m)
	elif type == 9: # Xiangqi Knight (Mã cản chân)
		_gen_xiangqi_knight_moves(row, col, is_white, current_grid, m)
	elif type == 10: # Go Stone
		pass # Go stones do not move once placed
	elif type == 11: # Shogi Silver General (Bạc tướng)
		_gen_shogi_silver_moves(row, col, is_white, current_grid, m)
	elif type == 12: # Shogi Dragon (Long Vương)
		_gen_shogi_dragon_moves(row, col, is_white, current_grid, m)

	return m

# Returns true if the specified side's king is in check on the given grid.
func is_in_check(check_white: bool, check_grid: Array) -> bool:
	var king_val = 6 if check_white else -6
	var king_pos = Vector2(-1, -1)

	for r in range(BoardData.BOARD_SIZE):
		for c in range(BoardData.BOARD_SIZE):
			if check_grid[r][c] == king_val:
				king_pos = Vector2(c, r)
				break
		if king_pos.x != -1: break

	if king_pos.x == -1: return false

	for r in range(BoardData.BOARD_SIZE):
		for c in range(BoardData.BOARD_SIZE):
			var p = check_grid[r][c]
			if p != 0 and BoardData.is_piece_white(p) != check_white:
				var e_moves = get_pseudo_legal_moves(r, c, check_grid)
				if king_pos in e_moves:
					return true
	return false

# Check if any piece of the given side has at least one legal move.
func has_any_legal_move(is_white_side: bool) -> bool:
	for r in range(BoardData.BOARD_SIZE):
		for c in range(BoardData.BOARD_SIZE):
			var p = board_data.get_piece(r, c)
			if p != 0 and BoardData.is_piece_white(p) == is_white_side:
				if get_legal_moves(r, c).size() > 0:
					return true
	return false

# ── Private helpers ──────────────────────────────────────────────────────

func _gen_pawn_moves(row: int, col: int, piece: int, is_white: bool, grid: Array, out: Array):
	var dir = 1 if piece > 0 else -1
	var start_row = 1 if piece > 0 else 6

	# Forward
	if BoardData.is_valid_pos(row + dir, col) and grid[row + dir][col] == 0:
		out.append(Vector2(col, row + dir))
		if row == start_row and grid[row + 2 * dir][col] == 0:
			out.append(Vector2(col, row + 2 * dir))

	# Captures (including en passant)
	for d_col in [-1, 1]:
		var new_c = col + d_col
		var new_r = row + dir
		if BoardData.is_valid_pos(new_r, new_c):
			var target = grid[new_r][new_c]
			if target != 0 and BoardData.is_piece_white(target) != is_white:
				out.append(Vector2(new_c, new_r))
			elif board_data.en_passant_target == Vector2(new_c, new_r):
				out.append(Vector2(new_c, new_r))

func _gen_knight_moves(row: int, col: int, is_white: bool, grid: Array, out: Array):
	var offsets = [[-2, -1], [-2, 1], [-1, -2], [-1, 2], [1, -2], [1, 2], [2, -1], [2, 1]]
	for off in offsets:
		var nr = row + off[0]
		var nc = col + off[1]
		if BoardData.is_valid_pos(nr, nc):
			var target = grid[nr][nc]
			if target == 0 or BoardData.is_piece_white(target) != is_white:
				out.append(Vector2(nc, nr))

func _gen_sliding_moves(row: int, col: int, type: int, is_white: bool, grid: Array, out: Array):
	var dirs: Array = []
	if type == 3 or type == 5: dirs += [[-1, -1], [-1, 1], [1, -1], [1, 1]]
	if type == 4 or type == 5: dirs += [[-1, 0], [1, 0], [0, -1], [0, 1]]

	for d in dirs:
		var nr = row + d[0]
		var nc = col + d[1]
		while BoardData.is_valid_pos(nr, nc):
			var target = grid[nr][nc]
			if target == 0:
				out.append(Vector2(nc, nr))
			else:
				if BoardData.is_piece_white(target) != is_white:
					out.append(Vector2(nc, nr))
				break
			nr += d[0]
			nc += d[1]

func _gen_king_moves(row: int, col: int, piece: int, is_white: bool, grid: Array, out: Array):
	var dirs = [[-1, -1], [-1, 0], [-1, 1], [0, -1], [0, 1], [1, -1], [1, 0], [1, 1]]
	for d in dirs:
		var nr = row + d[0]
		var nc = col + d[1]
		if BoardData.is_valid_pos(nr, nc):
			var target = grid[nr][nc]
			if target == 0 or BoardData.is_piece_white(target) != is_white:
				out.append(Vector2(nc, nr))

	# Castling
	if piece == 6 and not board_data.white_king_moved:
		if not board_data.white_rook_right_moved and grid[0][5] == 0 and grid[0][6] == 0:
			out.append(Vector2(6, 0))
		if not board_data.white_rook_left_moved and grid[0][1] == 0 and grid[0][2] == 0 and grid[0][3] == 0:
			out.append(Vector2(2, 0))
	elif piece == -6 and not board_data.black_king_moved:
		if not board_data.black_rook_right_moved and grid[7][5] == 0 and grid[7][6] == 0:
			out.append(Vector2(6, 7))
		if not board_data.black_rook_left_moved and grid[7][1] == 0 and grid[7][2] == 0 and grid[7][3] == 0:
			out.append(Vector2(2, 7))

func _gen_cannon_moves(row: int, col: int, is_white: bool, grid: Array, out: Array):
	var dirs = [[-1, 0], [1, 0], [0, -1], [0, 1]]
	for d in dirs:
		var nr = row + d[0]
		var nc = col + d[1]
		var jumped = false
		while BoardData.is_valid_pos(nr, nc):
			var target = grid[nr][nc]
			if not jumped:
				if target == 0:
					out.append(Vector2(nc, nr))
				else:
					jumped = true
			else:
				if target != 0:
					if BoardData.is_piece_white(target) != is_white:
						out.append(Vector2(nc, nr))
					break
			nr += d[0]
			nc += d[1]

func _gen_advisor_moves(row: int, col: int, is_white: bool, grid: Array, out: Array):
	var dirs = [[-1, -1], [-1, 1], [1, -1], [1, 1]]
	for d in dirs:
		var nr = row + d[0]
		var nc = col + d[1]
		if BoardData.is_valid_pos(nr, nc):
			var target = grid[nr][nc]
			if target == 0 or BoardData.is_piece_white(target) != is_white:
				out.append(Vector2(nc, nr))

func _gen_xiangqi_knight_moves(row: int, col: int, is_white: bool, grid: Array, out: Array):
	var moves_data = [
		[[-2, -1], [-1, 0]],
		[[-2, 1], [-1, 0]],
		[[-1, -2], [0, -1]],
		[[-1, 2], [0, 1]],
		[[1, -2], [0, -1]],
		[[1, 2], [0, 1]],
		[[2, -1], [1, 0]],
		[[2, 1], [1, 0]]
	]
	for data in moves_data:
		var off = data[0]
		var block = data[1]
		var br = row + block[0]
		var bc = col + block[1]
		if BoardData.is_valid_pos(br, bc) and grid[br][bc] != 0:
			continue
		var nr = row + off[0]
		var nc = col + off[1]
		if BoardData.is_valid_pos(nr, nc):
			var target = grid[nr][nc]
			if target == 0 or BoardData.is_piece_white(target) != is_white:
				out.append(Vector2(nc, nr))

func _gen_shogi_silver_moves(row: int, col: int, is_white: bool, grid: Array, out: Array):
	var dir = 1 if is_white else -1
	var offsets = [
		[dir, 0],
		[1, 1], [1, -1], [-1, 1], [-1, -1]
	]
	for off in offsets:
		var nr = row + off[0]
		var nc = col + off[1]
		if BoardData.is_valid_pos(nr, nc):
			var target = grid[nr][nc]
			if target == 0 or BoardData.is_piece_white(target) != is_white:
				out.append(Vector2(nc, nr))

func _gen_shogi_dragon_moves(row: int, col: int, is_white: bool, grid: Array, out: Array):
	_gen_sliding_moves(row, col, 4, is_white, grid, out)
	var diag_dirs = [[-1, -1], [-1, 1], [1, -1], [1, 1]]
	for d in diag_dirs:
		var nr = row + d[0]
		var nc = col + d[1]
		if BoardData.is_valid_pos(nr, nc):
			var target = grid[nr][nc]
			if target == 0 or BoardData.is_piece_white(target) != is_white:
				out.append(Vector2(nc, nr))
