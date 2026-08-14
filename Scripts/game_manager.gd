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
	_initialize_adventure_stages()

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

enum GameMode { CASUAL, ADVENTURE }
var game_mode: GameMode = GameMode.CASUAL

# Adventure Mode progression
var current_act := 1
var current_stage := 1
var adventure_stages: Dictionary = {}

func get_current_adventure_stage():
	var key = "%d-%d" % [current_act, current_stage]
	if adventure_stages.has(key):
		return adventure_stages[key]
	return null

func _initialize_adventure_stages():
	var stages_data = [
		{"key": "1-1", "name": "Màn Thường", "act": 1, "stage": 1, "chips": 300, "moves": 6, "effect": ""},
		{"key": "1-2", "name": "Màn Nâng Cao", "act": 1, "stage": 2, "chips": 600, "moves": 6, "effect": "advisor_guard"},
		{"key": "1-3", "name": "Trùm Xe Bào", "act": 1, "stage": 3, "chips": 1200, "moves": 5, "effect": "xe_bao_boss"},
		{"key": "2-1", "name": "Mâu Thuẫn Đông-Tây", "act": 2, "stage": 1, "chips": 2500, "moves": 5, "effect": "cannon_ambush"},
		{"key": "2-2", "name": "Ô Đóng Băng", "act": 2, "stage": 2, "chips": 5000, "moves": 5, "effect": "freeze_zones"},
		{"key": "2-3", "name": "Đại Mã Mận Trung", "act": 2, "stage": 3, "chips": 9000, "moves": 4, "effect": "knightstorm_boss"},
		{"key": "3-1", "name": "UNO Sức Mạnh", "act": 3, "stage": 1, "chips": 15000, "moves": 4, "effect": "uno_draw_two"},
		{"key": "3-2", "name": "Cổng Không Gian", "act": 3, "stage": 2, "chips": 25000, "moves": 4, "effect": "magic_portals"},
		{"key": "3-3", "name": "Phù Thủy Thẻ Bài", "act": 3, "stage": 3, "chips": 40000, "moves": 4, "effect": "silence_boss"},
		{"key": "4-1", "name": "Xâm Chiếm Cờ Vây", "act": 4, "stage": 1, "chips": 65000, "moves": 4, "effect": "go_surround"},
		{"key": "4-2", "name": "Thả Quân Phản Kích", "act": 4, "stage": 2, "chips": 100000, "moves": 3, "effect": "drop_cards"},
		{"key": "4-3", "name": "Thái Cực Kỳ Thủ", "act": 4, "stage": 3, "chips": 150000, "moves": 3, "effect": "yin_yang_boss"},
		{"key": "5-1", "name": "Vua Cờ Hỗn Mang", "act": 5, "stage": 1, "chips": 500000, "moves": 5, "effect": "chessmaster_chaos"}
	]

	for data in stages_data:
		var StageRes = load("res://Scripts/stage_resource.gd")
		var stage = StageRes.new()
		stage.stage_name = data.name
		stage.act_number = data.act
		stage.stage_number = data.stage
		stage.target_chips = data.chips
		stage.max_moves = data.moves
		stage.boss_effect_id = data.effect
		adventure_stages[data.key] = stage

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
	current_act = 1
	current_stage = 1
	round_manager = RoundManager.new()

func update_best():
	if round_manager.current_round.round_number > best_round:
		best_round = round_manager.current_round.round_number
	if round_manager.current_score > high_score:
		high_score = round_manager.current_score
