# game_manager.gd
# Singleton autoload — tracks scores, captures, round progression, and run state.

extends Node

const PIECE_VALUES = {
	1: 1, 2: 3, 3: 3, 4: 5, 5: 9, 6: 0,
}

# Per-round captures
var white_captured: Array = []
var black_captured: Array = []

# Legacy win records (kept for menu display)
var white_wins: int = 0
var black_wins: int = 0
var draws: int = 0

# Round system
var round_manager: RoundManager
var high_score: int = 0
var best_round: int = 0

var player_is_white: bool = true

signal capture_updated

func _ready():
	round_manager = RoundManager.new()

func add_capture(piece_value: int):
	if piece_value == 0:
		return
	if piece_value < 0:
		white_captured.append(piece_value)
	else:
		black_captured.append(piece_value)
	capture_updated.emit()

func get_material_value(piece: int) -> int:
	return PIECE_VALUES.get(abs(piece), 0)

func get_white_score() -> int:
	var s = 0
	for p in white_captured:
		s += get_material_value(p)
	return s

func get_black_score() -> int:
	var s = 0
	for p in black_captured:
		s += get_material_value(p)
	return s

func get_material_advantage() -> int:
	return get_white_score() - get_black_score()

func record_win(winner: String):
	match winner:
		"white": white_wins += 1
		"black": black_wins += 1
		"draw": draws += 1

func reset_round():
	white_captured.clear()
	black_captured.clear()
	capture_updated.emit()

func reset_all():
	reset_round()
	white_wins = 0
	black_wins = 0
	draws = 0

func start_new_run():
	reset_all()
	round_manager = RoundManager.new()

func update_best():
	if round_manager.current_round.round_number > best_round:
		best_round = round_manager.current_round.round_number
	if round_manager.current_score > high_score:
		high_score = round_manager.current_score
