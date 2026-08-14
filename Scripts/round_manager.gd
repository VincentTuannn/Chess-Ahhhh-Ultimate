# round_manager.gd
# Manages round progression, score tracking, and win/lose conditions.

class_name RoundManager
extends RefCounted

var current_round: RoundData
var current_score: int = 0
var moves_used: int = 0
var total_rounds_won: int = 0
var gold: int = 0
var high_score: int = 0

var scoring: ScoringSystem

func _init():
	scoring = ScoringSystem.new()
	start_round(1)

func start_round(round_num: int):
	current_round = RoundData.new(round_num)
	current_score = 0
	moves_used = 0
	scoring.reset()

func on_player_move():
	moves_used += 1

func add_score(amount: int):
	current_score += amount
	if current_score > high_score:
		high_score = current_score

func is_round_won() -> bool:
	return current_score >= current_round.target_score

func is_round_lost() -> bool:
	return moves_used >= current_round.max_moves and current_score < current_round.target_score

func moves_remaining() -> int:
	return max(0, current_round.max_moves - moves_used)

func score_progress() -> float:
	if current_round.target_score <= 0:
		return 1.0
	return clampf(float(current_score) / float(current_round.target_score), 0.0, 1.0)

func complete_round():
	total_rounds_won += 1
	# Gold reward scales with blind type
	match current_round.blind_type:
		RoundData.BlindType.SMALL: gold += 3
		RoundData.BlindType.BIG: gold += 5
		RoundData.BlindType.BOSS: gold += 8
	# Bonus gold for excess score
	var excess = current_score - current_round.target_score
	if excess > 0:
		gold += int(excess / 100)

func advance_to_next_round():
	if GameManager.game_mode == GameManager.GameMode.ADVENTURE:
		if GameManager.current_act == 5 and GameManager.current_stage == 1:
			# Loop or reset
			GameManager.current_act = 1
			GameManager.current_stage = 1
		else:
			# Act 5 only has 1 stage (the final boss)
			var max_stages = 1 if GameManager.current_act == 5 else 3
			if GameManager.current_stage < max_stages:
				GameManager.current_stage += 1
			else:
				GameManager.current_act += 1
				GameManager.current_stage = 1
	start_round(current_round.round_number + 1)
