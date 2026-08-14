# stage_resource.gd
class_name StageResource
extends Resource

@export var stage_name: String
@export var act_number: int
@export var stage_number: int
@export var target_chips: int
@export var max_moves: int
@export var boss_effect_id: String
@export var enemy_pieces_setup: Array[Dictionary] = [] # Array of Dictionary with keys: {"row": int, "col": int, "piece": int}
