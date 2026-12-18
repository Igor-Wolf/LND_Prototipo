class_name OpponentDeck extends Node2D

@onready var _cardManager : CardManager = %cardManager
@onready var _player_hand : Opponent_hand = %EnemyHand
@onready var _deck : OpponentDeck  = %Deck2


var opponent_deck : Array[String] = ["Knight", "Archer", "Knight", "Demon", "Soldier", "Soldier", "Soldier"]
var card_database_reference : Script

const CARD_SCENE_PATH : String = "res://Duel/Scenes/enemyCard.tscn"
const CARD_DRAW_SPEED : float = 0.2
const STARTING_HAND_SIZE : int = 5



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	opponent_deck.shuffle()
	_deck.get_node("RichTextLabel").set_deferred("text", str(opponent_deck.size()))
	
	card_database_reference = preload("res://card_database.gd")
	
	for i: int in range(STARTING_HAND_SIZE):
		draw_card()
		



func draw_card() -> void:	
	var card_drawn_name : String = opponent_deck[0]
	opponent_deck.erase(card_drawn_name)
	_deck.get_node("RichTextLabel").set_deferred("text", str(opponent_deck.size()))
	
	if opponent_deck.size() == 0:
		_deck.get_node("Sprite2D").set_deferred("visible", false)
		_deck.get_node("RichTextLabel").set_deferred("visible", false)

	
	
	var card_scene : PackedScene = preload(CARD_SCENE_PATH)
	var new_card : EnemyCard = card_scene.instantiate()
	var card_image_path : String = "res://Assets/CardImages/" +card_drawn_name+ ".jpeg"
	
	new_card.get_node("Control/TextureRect").texture = load(card_image_path) as Texture2D
	new_card.health   = card_database_reference.CARDS[card_drawn_name][1] 
	new_card.attack  = card_database_reference.CARDS[card_drawn_name][0] 
	new_card.get_node("Attack").text = str(new_card.attack)  
	new_card.get_node("Health").text = str(new_card.health) 
	new_card.card_type = card_database_reference.CARDS[card_drawn_name][2]
	_cardManager.add_child(new_card)
	new_card.name = "Card"
	_player_hand.add_card_to_hand(new_card, CARD_DRAW_SPEED)
		
