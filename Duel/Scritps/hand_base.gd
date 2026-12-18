class_name HandBase extends Node2D

const CARD_WIDTH : int = 160
const DEFAULT_CARD_MOVE_SPEED : float = 0.1

@export var HAND_Y_POSITION : int = 0
@export var hand_direction : int = 1   # 1 = jogador (esq→dir), -1 = oponente (dir→esq)

var hand: Array[CardBase] = []
var center_screen_x: float = 0.0

func _ready() -> void:
	center_screen_x = get_viewport_rect().size.x / 2.0

func add_card_to_hand(card: CardBase, speed: float) -> void:
	var starting_position: Vector2 = card.starting_position
	if card not in hand:
		hand.insert(0, card)
		update_hand_positions(speed)
	else:
		animate_card_to_position(card, starting_position, DEFAULT_CARD_MOVE_SPEED)

func update_hand_positions(speed: float) -> void:
	center_screen_x = get_viewport_rect().size.x / 2.0

	for i: int in range(hand.size()):
		var new_position: Vector2 = Vector2(
			calculate_card_position(i),
			HAND_Y_POSITION
		)
		var card: CardBase = hand[i]
		card.starting_position = new_position
		animate_card_to_position(card, new_position, speed)

func animate_card_to_position(card: CardBase, new_position: Vector2, speed: float) -> void:
	var tween : Tween = get_tree().create_tween()
	tween.tween_property(card, "position", new_position, speed)

func calculate_card_position(index: int) -> float:
	var total_width : float = (hand.size() - 1) * CARD_WIDTH
	var x_offset : float = center_screen_x + hand_direction * (index * CARD_WIDTH - total_width / 2.0)
	return x_offset

func remove_card_from_hand(card: CardBase) -> void:
	if card in hand:
		hand.erase(card)
		update_hand_positions(DEFAULT_CARD_MOVE_SPEED)
