class_name BattleManager extends Node

@onready var opponent_behavior: OpponentBehavior = %OpponentBehavior

const SMALL_CARD_SCALE : float = 0.6
const CARD_MOVE_SPEED : float = 0.2
const STARTING_HEALTH : int = 10
const BATTLE_POS_OFFSET : int = 25

@onready var end_turn_button : Button = %EndTurnButton
@onready var opponent_deck : OpponentDeck = %Deck2
@onready var battle_timer : Timer = %BattleTimer
@onready var opp_hand: Opponent_hand = %EnemyHand
@onready var player_deck: PlayerDeck = %Deck
@onready var card_manager : CardManager = %cardManager
@onready var input_manager : Input_Manager = %InputManager

@onready var player_health_text : RichTextLabel = %PlayerHealth
@onready var opponent_health_text : RichTextLabel = %OpponentHealth

@onready var player_discard : Node2D = %PlayerDiscard
@onready var opponent_discard : Node2D = %OpponentDiscard

var empty_monster_cards_slots = []
var opponent_cards_on_battlefield: Array[CardBase] = []
var player_cards_on_battlefield: Array[CardBase] = []
var player_cards_that_attacked_this_turn: Array[CardBase] = []
var player_health : int = STARTING_HEALTH
var opponent_health : int = STARTING_HEALTH
var is_opponents_turn: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	battle_timer.one_shot = true
	battle_timer.wait_time = 1.0
	
	empty_monster_cards_slots.append(%EnemyCardSlot1)
	empty_monster_cards_slots.append(%EnemyCardSlot2)
	empty_monster_cards_slots.append(%EnemyCardSlot3)
	empty_monster_cards_slots.append(%EnemyCardSlot4)
	empty_monster_cards_slots.append(%EnemyCardSlot5)
	
	player_health_text.text = str(player_health)
	opponent_health_text.text = str(opponent_health)
	
	EventBus.inputs_changed.connect(_on_inputs_changed)
	EventBus.end_turn_button_changed.connect(_on_end_turn_button_changed)
	EventBus.direct_damage_to_hero.connect(_on_direct_damage_to_hero)
	EventBus.field_damage_requested.connect(_on_field_damage_requested)
	EventBus.destroy_card_requested.connect(_on_destroy_card_requested)
	EventBus.remove_attacked_mark.connect(_on_remove_attacked_mark)
func _on_inputs_changed(disabled: bool) -> void:
	input_manager.inputs_disabled = disabled

func _on_end_turn_button_changed(enabled: bool) -> void:
	enable_end_turn_button(enabled)

func _on_direct_damage_to_hero(amount: int, target_side) -> void:
	if target_side == CardBase.Side.PLAYER:
		player_health = max(0, player_health - amount)
		player_health_text.text = str(player_health)
	else:
		opponent_health = max(0, opponent_health - amount)
		opponent_health_text.text = str(opponent_health)

func _on_field_damage_requested(amount: int, target_side, source_card, destroy_source: bool) -> void:
	var cards_on_field = _get_cards_on_battlefield(target_side)
	var cards_to_destroy = []
	for card in cards_on_field:
		card.health = max(0, card.health - amount)
		var health_node = card.get_node_or_null("Health")
		if health_node:
			health_node.text = str(card.health)
		if card.health == 0:
			cards_to_destroy.append(card)
	
	for card in cards_to_destroy:
		destroy_card(card, target_side)
	
	if destroy_source and source_card:
		destroy_card(source_card, source_card.side)

func _on_destroy_card_requested(card, side) -> void:
	destroy_card(card, side)

func _on_remove_attacked_mark(card) -> void:
	if card in player_cards_that_attacked_this_turn:
		player_cards_that_attacked_this_turn.erase(card)
func direct_damage(damage: int) -> void:
	opponent_health = max(0, opponent_health - damage)
	opponent_health_text.text = str(opponent_health)

func _on_end_turn_button_pressed() -> void:
	is_opponents_turn = true
	card_manager.unselect_selected_monster()
	for card in player_cards_that_attacked_this_turn:
		if card.ability_script:
			card.ability_script.end_turn_reset()
	player_cards_that_attacked_this_turn.clear()
	opponent_turn()

func opponent_turn() -> void:
	await opponent_behavior.play_turn(self)
	
func attack(attacking_card: CardBase, defending_card: CardBase, attacker_side: CardBase.Side) -> void:
	if attacker_side == CardBase.Side.PLAYER:
		input_manager.inputs_disabled = true
		enable_end_turn_button(false)
		
		card_manager.selected_monster = null
		player_cards_that_attacked_this_turn.append(attacking_card)
	
	attacking_card.z_index = 5
	var new_pos : Vector2 = Vector2(defending_card.position.x, defending_card.position.y + BATTLE_POS_OFFSET )
	var tween : Tween = get_tree().create_tween()
	tween.tween_property(attacking_card, "position", new_pos, CARD_MOVE_SPEED)
	await wait(0.15)
	var tween2 : Tween = get_tree().create_tween()
	tween2.tween_property(attacking_card, "position", attacking_card.card_slot_card_is_in.position, CARD_MOVE_SPEED)
	
	# Card damage - atualiza o texto de vida nas próprias cartas, não nos HUDs
	defending_card.health = max(0, defending_card.health - attacking_card.attack)
	var def_health_node = defending_card.get_node_or_null("Health")
	if def_health_node:
		def_health_node.text = str(defending_card.health)
	
	attacking_card.health = max(0, attacking_card.health - defending_card.attack)
	var atk_health_node = attacking_card.get_node_or_null("Health")
	if atk_health_node:
		atk_health_node.text = str(attacking_card.health)
	
	await wait(1.0)
	attacking_card.z_index = 0
	
	var card_was_destroyed : bool = false
	
	if attacking_card.health == 0:
		destroy_card(attacking_card, attacker_side)
		card_was_destroyed = true
	if defending_card.health == 0:
		destroy_card(defending_card, defending_card.side)
		card_was_destroyed = true
	
	if card_was_destroyed:
		await wait(1.0)
	if attacker_side == CardBase.Side.PLAYER:
		if attacking_card.ability_script:
			await attacking_card.ability_script.trigger_ability(attacking_card, "after_attack")
		input_manager.inputs_disabled = false
		enable_end_turn_button(true)

func destroy_card(card: CardBase, owner_side: CardBase.Side) -> void:
	card.defeated = true
	var coll = card.get_node_or_null("Area2D/CollisionShape2D")
	if coll:
		coll.disabled = true
	
	var new_pos = _get_discard(owner_side).position
	
	var cards_on_field = _get_cards_on_battlefield(owner_side)
	if card in cards_on_field:
		cards_on_field.erase(card)
		if card.card_slot_card_is_in:
			var slot_coll = card.card_slot_card_is_in.get_node_or_null("Area2D/CollisionShape2D")
			if slot_coll:
				slot_coll.disabled = false
	
	# CORREÇÃO: verifica se card_slot_card_is_in existe antes de acessar .card_in_slot
	if card.card_slot_card_is_in:
		card.card_slot_card_is_in.card_in_slot = false
	card.card_slot_card_is_in = null
	
	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", new_pos, CARD_MOVE_SPEED)
	
func direct_attack(card: CardBase, attacker_side: CardBase.Side) -> void:
	var new_pos_y
	if attacker_side == CardBase.Side.OPPONENT:
		new_pos_y = 1080
	else:
		input_manager.inputs_disabled = true
		enable_end_turn_button(false)
		new_pos_y = 0
		player_cards_that_attacked_this_turn.append(card)
	
	var new_pos = Vector2(card.position.x, new_pos_y)
	
	card.z_index = 5
	
	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", new_pos, CARD_MOVE_SPEED)
	await wait(0.15)
	
	# Dano no alvo (o oponente do atacante)
	var target_side = _get_other_side(attacker_side)
	if attacker_side == CardBase.Side.OPPONENT:
		player_health = max(0, player_health - card.attack)
		var p_text = _get_health_text(CardBase.Side.PLAYER)
		if p_text: p_text.text = str(player_health)
	else:
		opponent_health = max(0, opponent_health - card.attack)
		var o_text = _get_health_text(CardBase.Side.OPPONENT)
		if o_text: o_text.text = str(opponent_health)
	
	var tween2 = get_tree().create_tween()
	tween2.tween_property(card, "position", card.card_slot_card_is_in.position, CARD_MOVE_SPEED)
	card.z_index = 0
	await wait(1)
	
	if attacker_side == CardBase.Side.PLAYER:
		if card.ability_script:
			await card.ability_script.trigger_ability(card, "after_attack")
		input_manager.inputs_disabled = false
		enable_end_turn_button(true)

func enemy_card_selected(defending_card: CardBase) -> void:
	var attacking_card = card_manager.selected_monster
	if attacking_card:
		if defending_card in opponent_cards_on_battlefield:
			if input_manager.inputs_disabled == false:
				card_manager.selected_monster = null
				attack(attacking_card, defending_card, CardBase.Side.PLAYER)

func try_play_card_highest_attack() -> void:
	var opponent_hand_array = opp_hand.hand
	if opponent_hand_array.size() == 0:
		end_opponent_turn()
	
	var random_empty_monster_card_slot = empty_monster_cards_slots.pick_random()
	empty_monster_cards_slots.erase(random_empty_monster_card_slot)
	
	var card_with_highest_atk = opponent_hand_array[0]
	for card in opponent_hand_array:
		if card.attack > card_with_highest_atk.attack:
			card_with_highest_atk = card
	
	var tween : Tween = get_tree().create_tween()
	tween.tween_property(card_with_highest_atk, "position", random_empty_monster_card_slot.position, CARD_MOVE_SPEED)
	var tween2 = get_tree().create_tween()
	tween2.tween_property(card_with_highest_atk, "scale", Vector2(SMALL_CARD_SCALE, SMALL_CARD_SCALE), CARD_MOVE_SPEED)
	card_with_highest_atk.get_node("AnimationPlayer").play("card_flip")
	
	opp_hand.remove_card_from_hand(card_with_highest_atk)
	card_with_highest_atk.card_slot_card_is_in = random_empty_monster_card_slot
	opponent_cards_on_battlefield.append(card_with_highest_atk)
	await wait(1)

func end_opponent_turn() -> void:
	player_deck.reset_drawn()
	card_manager.reset_played_monster()
	is_opponents_turn = false
	end_turn_button.disabled = false
	end_turn_button.visible = true

func wait(wait_time : float) -> void:
	battle_timer.wait_time = wait_time
	battle_timer.start()
	await battle_timer.timeout

func enable_end_turn_button(is_enabled: bool) -> void:
	if is_enabled:
		end_turn_button.disabled = false
		end_turn_button.visible = true
	else:
		end_turn_button.disabled = true
		end_turn_button.visible = false

# ---------- Helpers para eliminar strings ----------

func _get_health_text(side: CardBase.Side) -> RichTextLabel:
	return player_health_text if side == CardBase.Side.PLAYER else opponent_health_text

func _get_discard(side: CardBase.Side) -> Node2D:
	return player_discard if side == CardBase.Side.PLAYER else opponent_discard

func _get_cards_on_battlefield(side: CardBase.Side) -> Array[CardBase]:
	return player_cards_on_battlefield if side == CardBase.Side.PLAYER else opponent_cards_on_battlefield

func _get_other_side(side: CardBase.Side) -> CardBase.Side:
	return CardBase.Side.OPPONENT if side == CardBase.Side.PLAYER else CardBase.Side.PLAYER
