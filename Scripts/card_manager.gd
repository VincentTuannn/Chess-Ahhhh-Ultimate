# card_manager.gd
# Manages deck, hand, discard pile, mana, and card playing logic.

class_name CardManager
extends RefCounted

var max_hand_size: int = 10
const STARTING_MANA = 1
const MANA_PER_TURN = 1
const STARTING_MAX_MANA = 3
const CARDS_PER_DRAW = 4

var deck: Array = []        # CardResource instances
var hand: Array = []        # Cards currently in hand
var discard: Array = []     # Used cards
var jokers: Array = []      # Active Joker cards (passive effects)

var mana: int = STARTING_MANA
var max_mana: int = STARTING_MAX_MANA

signal hand_changed
signal mana_changed
signal card_played(card: CardResource)

func _init():
	_build_starter_deck()
	shuffle_deck()
	draw_cards(CARDS_PER_DRAW)

func _build_starter_deck():
	# Starter deck: All 9 gameplay design cards + 6 mercenaries
	deck.append(CardEffects.create_ten_of_spades())
	deck.append(CardEffects.create_ace_of_hearts())
	deck.append(CardEffects.create_queen_of_clubs())
	deck.append(CardEffects.create_draw_two())
	deck.append(CardEffects.create_skip())
	deck.append(CardEffects.create_wild())
	deck.append(CardEffects.create_dark_hole())
	deck.append(CardEffects.create_monster_reborn())
	deck.append(CardEffects.create_trap_hole())
	deck.append(CardEffects.create_summon_cannon())
	deck.append(CardEffects.create_summon_advisor())
	deck.append(CardEffects.create_summon_xiangqi_knight())
	deck.append(CardEffects.create_summon_go_stone())
	deck.append(CardEffects.create_summon_shogi_silver())
	deck.append(CardEffects.create_summon_shogi_dragon())

func shuffle_deck():
	deck.shuffle()

func draw_cards(count: int):
	for i in range(count):
		if hand.size() >= max_hand_size:
			break
		if deck.is_empty():
			_reshuffle_discard()
		if deck.is_empty():
			break
		hand.append(deck.pop_back())
	hand_changed.emit()

func _reshuffle_discard():
	deck = discard.duplicate()
	discard.clear()
	shuffle_deck()

func can_play(card: CardResource) -> bool:
	return mana >= card.mana_cost and card in hand

func play_card(card: CardResource, board_data: BoardData, target_row: int, target_col: int) -> bool:
	if not can_play(card):
		return false

	# Jokers are activated permanently, not played to board
	if card.card_type == CardResource.CardType.JOKER:
		jokers.append(card)
		hand.erase(card)
		mana -= card.mana_cost
		mana_changed.emit()
		hand_changed.emit()
		card_played.emit(card)
		return true

	# Cards that don't need a target
	if not card.needs_target():
		if card.apply_effect(board_data, -1, -1):
			hand.erase(card)
			discard.append(card)
			mana -= card.mana_cost
			mana_changed.emit()
			hand_changed.emit()
			card_played.emit(card)
			return true
		return false

	# Targeted cards
	if card.is_valid_target(board_data, target_row, target_col):
		if card.apply_effect(board_data, target_row, target_col):
			hand.erase(card)
			discard.append(card)
			mana -= card.mana_cost
			mana_changed.emit()
			hand_changed.emit()
			card_played.emit(card)
			return true
	return false

func on_new_turn():
	mana = min(mana + MANA_PER_TURN, max_mana)
	draw_cards(1) # Draw 1 card at start of player's turn
	mana_changed.emit()

func on_round_start():
	mana = STARTING_MANA
	hand.clear()
	discard.clear()
	# Keep jokers active, rebuild deck
	_build_starter_deck()
	shuffle_deck()
	draw_cards(CARDS_PER_DRAW)
	# Apply joker passives
	_apply_joker_passives()
	mana_changed.emit()
	hand_changed.emit()

func _apply_joker_passives():
	# Called on round start to apply passive effects
	pass  # Joker passives are applied through scoring_system

func apply_joker_passives_to_scoring(scoring: ScoringSystem):
	for j in jokers:
		j.apply_passive(scoring)

func add_card_to_deck(card: CardResource):
	deck.append(card)
	shuffle_deck()

func reset():
	deck.clear()
	hand.clear()
	discard.clear()
	jokers.clear()
	mana = STARTING_MANA
	max_mana = STARTING_MAX_MANA
	_build_starter_deck()
	shuffle_deck()
	draw_cards(CARDS_PER_DRAW)
	hand_changed.emit()
	mana_changed.emit()
