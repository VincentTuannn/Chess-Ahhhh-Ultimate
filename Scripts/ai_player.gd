# ai_player.gd
# Simple greedy AI for the black side.
# Evaluates all legal moves and picks the best one based on:
#   capture value, giving check, piece safety, and some randomness.

class_name AIPlayer
extends RefCounted

var board_data: BoardData
var move_gen: MoveGenerator
var ai_is_white: bool = false

const PIECE_WEIGHT = { 
	1: 10, 2: 30, 3: 30, 4: 50, 5: 90, 6: 900,
	7: 45, 8: 20, 9: 25, 10: 5, 11: 25, 12: 95
}

func _init(bd: BoardData, mg: MoveGenerator, is_white: bool = false):
	board_data = bd
	move_gen = mg
	ai_is_white = is_white

# Returns {"from": Vector2(col,row), "to": Vector2(col,row)} or empty dict
func get_best_move() -> Dictionary:
	var all_moves: Array = []  # [{from, to, score}]

	for r in range(BoardData.BOARD_SIZE):
		for c in range(BoardData.BOARD_SIZE):
			var p = board_data.get_piece(r, c)
			if p != 0 and (BoardData.is_piece_white(p) == ai_is_white):
				if board_data.is_frozen(r, c):
					continue
				var moves = move_gen.get_legal_moves(r, c)
				for m in moves:
					var tr = int(m.y)
					var tc = int(m.x)
					if board_data.is_black_hole(tr, tc) or board_data.is_frozen(tr, tc):
						continue
					var target_p = board_data.get_piece(tr, tc)
					if target_p != 0 and board_data.is_shielded(tr, tc):
						continue
					
					var score = _evaluate_move(r, c, tr, tc)
					all_moves.append({
						"from": Vector2(c, r),
						"to": m,
						"score": score
					})

	if all_moves.is_empty():
		return {}

	# Act 1-1 random move logic
	if GameManager.game_mode == GameManager.GameMode.ADVENTURE and GameManager.current_act == 1 and GameManager.current_stage == 1:
		var chosen = all_moves[randi() % all_moves.size()]
		return {"from": chosen.from, "to": chosen.to}

	# Sort by score descending
	all_moves.sort_custom(func(a, b): return a.score > b.score)

	# Pick from top candidates with some randomness
	var top_score = all_moves[0].score
	var candidates: Array = []
	for mv in all_moves:
		if mv.score >= top_score - 5:  # Within 5 points of best
			candidates.append(mv)
		else:
			break

	var chosen = candidates[randi() % candidates.size()]
	return {"from": chosen.from, "to": chosen.to}

func _evaluate_move(from_r: int, from_c: int, to_r: int, to_c: int) -> float:
	var score: float = 0.0
	var piece = board_data.get_piece(from_r, from_c)
	var target = board_data.get_piece(to_r, to_c)

	# Capture value (MVV-LVA)
	var target_is_opponent = (target < 0) if ai_is_white else (target > 0)
	if target != 0 and target_is_opponent:
		var victim_val = PIECE_WEIGHT.get(abs(target), 0)
		var attacker_val = PIECE_WEIGHT.get(abs(piece), 0)
		score += victim_val * 2.0 - attacker_val * 0.1

	# Simulate move and check if it gives check
	var test_grid = board_data.duplicate_grid()
	test_grid[to_r][to_c] = test_grid[from_r][from_c]
	test_grid[from_r][from_c] = 0
	if move_gen.is_in_check(not ai_is_white, test_grid):  # Opponent in check
		score += 25.0

	# Center control bonus
	var center_dist = abs(to_r - 3.5) + abs(to_c - 3.5)
	score += (7.0 - center_dist) * 0.5

	# Avoid moving to squares attacked by opponent pawns
	for dc in [-1, 1]:
		var pr = to_r - 1 if ai_is_white else to_r + 1
		var pc = to_c + dc
		if BoardData.is_valid_pos(pr, pc):
			var opp_pawn = -1 if ai_is_white else 1
			if board_data.get_piece(pr, pc) == opp_pawn:
				score -= 15.0

	# Small random noise for variety
	score += randf() * 3.0

	return score
