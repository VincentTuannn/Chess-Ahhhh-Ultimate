# round_data.gd
# Data container for a single round (blind).

class_name RoundData
extends RefCounted

enum BlindType { SMALL, BIG, BOSS }

var round_number: int
var blind_type: BlindType
var blind_name: String
var target_score: int
var max_moves: int      # Player moves allowed

func _init(rnd: int = 1):
	round_number = rnd
	_generate()

func _generate():
	if GameManager.game_mode == GameManager.GameMode.ADVENTURE:
		var stage = GameManager.get_current_adventure_stage()
		if stage != null:
			# Act 5-1 is a BOSS stage, and stage 3 of any act is a BOSS stage.
			if stage.stage_number == 3 or stage.act_number == 5:
				blind_type = BlindType.BOSS
			elif stage.stage_number == 2:
				blind_type = BlindType.BIG
			else:
				blind_type = BlindType.SMALL
			
			blind_name = "Chặng %d-%d: %s" % [stage.act_number, stage.stage_number, stage.stage_name]
			target_score = stage.target_chips
			max_moves = stage.max_moves
			return

	# Every 3 rounds cycle: Small → Big → Boss
	var cycle_pos = (round_number - 1) % 3
	match cycle_pos:
		0:
			blind_type = BlindType.SMALL
			blind_name = "Small Blind"
		1:
			blind_type = BlindType.BIG
			blind_name = "Big Blind"
		2:
			blind_type = BlindType.BOSS
			blind_name = "Boss Blind"

	# Scaling: target score & move limit increase with round number
	var base_target = 150
	var scale_factor = 1.0 + (round_number - 1) * 0.5
	match blind_type:
		BlindType.SMALL:
			target_score = int(base_target * scale_factor)
			max_moves = 25
		BlindType.BIG:
			target_score = int(base_target * 1.8 * scale_factor)
			max_moves = 22
		BlindType.BOSS:
			target_score = int(base_target * 3.0 * scale_factor)
			max_moves = 20
