class_name Card extends Node2D

signal hovered
signal hovered_off


var starting_position : Vector2 = Vector2.ZERO
var card_slot_card_is_in
var card_type : String
var health : int
var attack : int
var defeated : bool = false
var ability_script : Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#All cards must be a child of CardManager or this will error
	get_parent().connect_card_signals(self)


func _on_area_2d_mouse_entered() ->void:
	emit_signal("hovered", self)


func _on_area_2d_mouse_exited() ->void:
		emit_signal("hovered_off", self)
