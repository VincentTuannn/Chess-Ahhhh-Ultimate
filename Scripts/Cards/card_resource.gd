# card_resource.gd
# Base class for all cards. Each card has a type, cost, and an effect method.

class_name CardResource
extends RefCounted

enum CardType { SPELL, TRAP, BUFF, JOKER }
enum TargetMode { NONE, ANY_TILE, EMPTY_TILE, ENEMY_PIECE, FRIENDLY_PIECE }

var card_name: String
var description: String
var mana_cost: int
var card_type: CardType
var target_mode: TargetMode
var color: Color  # Card tint for UI
var artwork: Texture2D

func _init(p_name: String = "", p_desc: String = "", p_cost: int = 0,
		   p_type: CardType = CardType.SPELL,
		   p_target: TargetMode = TargetMode.NONE,
		   p_color: Color = Color(0.3, 0.5, 0.8)):
	card_name = p_name
	description = p_desc
	mana_cost = p_cost
	card_type = p_type
	target_mode = p_target
	color = p_color

# Override in subclasses. Returns true if effect was applied successfully.
func apply_effect(_board_data: BoardData, _target_row: int, _target_col: int) -> bool:
	return false

# For Joker/Buff cards — passive effect applied when held.
func apply_passive(_scoring: ScoringSystem) -> void:
	pass

# Whether the card needs a board target or activates immediately.
func needs_target() -> bool:
	return target_mode != TargetMode.NONE

# Validate if a target position is valid for this card.
func is_valid_target(board_data: BoardData, row: int, col: int) -> bool:
	if not BoardData.is_valid_pos(row, col):
		return false
	var piece = board_data.get_piece(row, col)
	var player_is_white = GameManager.player_is_white
	match target_mode:
		TargetMode.ANY_TILE:
			return true
		TargetMode.EMPTY_TILE:
			return piece == 0 and not board_data.has_tile_effect(row, col)
		TargetMode.ENEMY_PIECE:
			if piece == 0: return false
			var is_white = BoardData.is_piece_white(piece)
			return is_white != player_is_white
		TargetMode.FRIENDLY_PIECE:
			if piece == 0: return false
			var is_white = BoardData.is_piece_white(piece)
			return is_white == player_is_white
	return false
