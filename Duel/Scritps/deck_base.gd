class_name DeckBase extends Node2D

@onready var card_manager: CardManager = %cardManager

var side: CardBase.Side = CardBase.Side.PLAYER

# Referências que cada filha deve preencher (ou definir via @export no inspetor)
var hand: HandBase = null
var deck_visual: Node2D = null

# Configuráveis por filha
var card_names: Array[String] = []
var card_scene_path: String = "res://Duel/Scenes/card.tscn"
var starting_hand_size: int = 5
var card_draw_speed: float = 0.2

var limit_one_draw_per_turn: bool = true
var disable_when_empty: bool = true
var play_flip_animation: bool = true

var card_database_reference: Script
var drawn_card_this_turn: bool = false
var internal_deck: Array[String] = []


func _ready() -> void:
	internal_deck = card_names.duplicate()
	internal_deck.shuffle()
	_refresh_deck_label()

	card_database_reference = preload("res://card_database.gd")

	# Compra inicial: ignora temporariamente o limite de 1 carta por turno
	var original_limit = limit_one_draw_per_turn
	limit_one_draw_per_turn = false
	for i in range(starting_hand_size):
		draw_card()
	limit_one_draw_per_turn = original_limit

	if limit_one_draw_per_turn:
		drawn_card_this_turn = true


func draw_card() -> void:
	if limit_one_draw_per_turn and drawn_card_this_turn:
		return

	if internal_deck.size() == 0:
		return

	drawn_card_this_turn = true

	var card_drawn_name : String = internal_deck[0]
	internal_deck.erase(card_drawn_name)
	_refresh_deck_label()

	if internal_deck.size() == 0 and disable_when_empty:
		_disable_deck_visual()


	var card_scene : PackedScene = load(card_scene_path)
	var new_card : CardBase = card_scene.instantiate()
	
	new_card.side = side

	# --- Textura ---
	var texture_rect = new_card.get_node_or_null("Control/TextureRect")
	if texture_rect:
		texture_rect.texture = load("res://Assets/CardImages/" + card_drawn_name + ".jpeg")

	# --- Dados da carta ---
	new_card.card_type = card_database_reference.CARDS[card_drawn_name][2]
	new_card.mana_cost = card_database_reference.CARDS[card_drawn_name][5]
	new_card.card_name = card_drawn_name
	print("Carta: ", card_drawn_name, " | Mana Cost: ", new_card.mana_cost)
	
	var mana_cost_node = new_card.get_node_or_null("Mana")
	mana_cost_node.text = str(new_card.mana_cost)

	if new_card.card_type == "Monster":
		new_card.health = card_database_reference.CARDS[card_drawn_name][1]
		new_card.attack = card_database_reference.CARDS[card_drawn_name][0]

		var attack_node = new_card.get_node_or_null("Attack")
		var health_node = new_card.get_node_or_null("Health")
		if attack_node:
			attack_node.text = str(new_card.attack)
		if health_node:
			health_node.text = str(new_card.health)
	else:
		var attack_node = new_card.get_node_or_null("Attack")
		var health_node = new_card.get_node_or_null("Health")
		var attack_node_indicator = new_card.get_node_or_null("CardImage/CardIndicator/AttackIndicator")
		var health_node_indicator = new_card.get_node_or_null("CardImage/CardIndicator/HealthIndicator")
		if attack_node:
			attack_node.visible = false
			attack_node_indicator.visible = false
		if health_node:
			health_node.visible = false
			health_node_indicator.visible = false

	# --- Habilidade ---
	var new_card_ability_script_path : Variant = card_database_reference.CARDS[card_drawn_name][3]
	if new_card_ability_script_path:
		new_card.ability_script = load(new_card_ability_script_path).new()
		var ability_node = new_card.get_node_or_null("Ability")
		if ability_node:
			ability_node.text = card_database_reference.CARDS[card_drawn_name][4]
	else:
		var ability_node = new_card.get_node_or_null("Ability")
		if ability_node:
			ability_node.visible = false

	card_manager.add_child(new_card)
	new_card.name = "Card"
	hand.add_card_to_hand(new_card, card_draw_speed)

	if play_flip_animation:
		var anim_player = new_card.get_node_or_null("AnimationPlayer")
		if anim_player:
			anim_player.play("card_flip")


func reset_drawn() -> void:
	drawn_card_this_turn = false


# ---------- helpers internos ----------

func _refresh_deck_label() -> void:
	if deck_visual:
		var label = deck_visual.get_node_or_null("RichTextLabel")
		if label:
			label.set_deferred("text", str(internal_deck.size()))


func _disable_deck_visual() -> void:
	if deck_visual:
		var collision = deck_visual.get_node_or_null("Area2D/CollisionShape2D")
		if collision:
			collision.set_deferred("disabled", true)
		
		var sprite = deck_visual.get_node_or_null("Sprite2D")
		if sprite:
			sprite.set_deferred("visible", false)
		
		var label = deck_visual.get_node_or_null("RichTextLabel")
		if label:
			label.set_deferred("visible", false)
