class_name Input_Manager extends Node2D

signal left_mouse_button_clicked
signal left_mouse_button_released


const COLLISION_MASK_CARD : int = 1
const COLLISION_MASK_DECK : int = 4
const COLLISION_MASK_OPPONENT_CARD : int = 8

@onready var _card_manager_reference : CardManager= %cardManager
@onready var deck_reference : PlayerDeck = %Deck
@onready var _battle_manager : BattleManager = %Battlemanager

var inputs_disabled : bool = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _input(event : Variant) -> void:
	if event is InputEventMouseButton:
		if event.is_action_pressed("leftClick"):
			emit_signal("left_mouse_button_clicked")
			raycast_at_cursor()
		elif event.is_action_released("leftClick"):
			emit_signal("left_mouse_button_released")
			pass


func raycast_at_cursor() -> Variant:
	if inputs_disabled:
		return
	var space_state : PhysicsDirectSpaceState2D  = get_world_2d().direct_space_state

	var parameters : PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD | COLLISION_MASK_DECK | COLLISION_MASK_OPPONENT_CARD

	var result : Array[Dictionary] = space_state.intersect_point(parameters)

	if result.size() > 0:
		var collider = result[0].collider
		var result_collision_mask : int = collider.collision_layer

		if result_collision_mask & COLLISION_MASK_CARD:
			
			var card_found = collider.get_parent()
			if card_found:
				_card_manager_reference.card_clicked(card_found)

		elif result_collision_mask & COLLISION_MASK_DECK:
			deck_reference.draw_card()
		elif result_collision_mask == COLLISION_MASK_OPPONENT_CARD:
			_battle_manager.enemy_card_selected(collider.get_parent())

	return null
