class_name CardBase extends Node2D

enum Side { PLAYER, OPPONENT }

var side: CardBase.Side = CardBase.Side.PLAYER

# Propriedades compartilhadas por jogador e oponente
var starting_position: Vector2 = Vector2.ZERO
var card_slot_card_is_in: Node2D = null
var card_type: String = ""
var health: int = 0
var attack: int = 0
var mana_cost: int =0
var defeated: bool = false
var ability_script: Node = null
var card_name : String = ""

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# A classe base não assume nada sobre quem é o pai.
	# Cada filha decide se conecta sinais ou não.
	pass
