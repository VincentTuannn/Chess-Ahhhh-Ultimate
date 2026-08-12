# scoring_system.gd
# Calculates Balatro-style chips × multiplier scores.

class_name ScoringSystem
extends RefCounted

# Base chips earned per piece type captured
var BASE_CHIPS = {
	1: 10,   # Pawn
	2: 30,   # Knight
	3: 30,   # Bishop
	4: 50,   # Rook
	5: 90,   # Queen
	6: 0,    # King
	7: 45,   # Xiangqi Cannon
	8: 20,   # Xiangqi Advisor
	9: 25,   # Xiangqi Knight
	10: 5,   # Go Stone
	11: 25,  # Shogi Silver General
	12: 95,  # Shogi Dragon
}

const CHECK_BONUS = 50
const CHECKMATE_MULTIPLIER = 5.0

var multiplier: float = 1.0

func get_capture_chips(piece_value: int) -> int:
	return BASE_CHIPS.get(abs(piece_value), 0)

func calculate_capture_score(piece_value: int) -> Dictionary:
	var chips = get_capture_chips(piece_value)
	var score = int(chips * multiplier)
	return {"chips": chips, "mult": multiplier, "score": score}

func calculate_check_score() -> Dictionary:
	var score = int(CHECK_BONUS * multiplier)
	return {"chips": CHECK_BONUS, "mult": multiplier, "score": score}

func calculate_checkmate_bonus(current_total: int) -> int:
	return int(current_total * CHECKMATE_MULTIPLIER)

func reset():
	multiplier = 1.0
