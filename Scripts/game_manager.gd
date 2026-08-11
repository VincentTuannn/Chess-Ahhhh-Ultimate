# game_manager.gd
# Singleton autoload — tracks scores, captures, and win records across rounds.

extends Node

const PIECE_VALUES = {
	1: 1, 2: 3, 3: 3, 4: 5, 5: 9, 6: 0,
}

var white_captured: Array = []   # Black pieces captured by White
var black_captured: Array = []   # White pieces captured by Black
var white_wins: int = 0
var black_wins: int = 0
var draws: int = 0

signal capture_updated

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
