class_name OpponentStandardBehavior extends OpponentBehavior

func play_turn(battle_manager) -> void:
	battle_manager.end_turn_button.disabled = true
	battle_manager.end_turn_button.visible = false
	
	battle_manager.battle_timer.start()
	await battle_manager.battle_timer.timeout
	
	if battle_manager.opponent_deck.internal_deck.size() != 0:
		battle_manager.opponent_deck.draw_card()
		battle_manager.battle_timer.start()
		await battle_manager.battle_timer.timeout
	
	if battle_manager.empty_monster_cards_slots.size() != 0:
		await _try_play_card(battle_manager)
	
	if battle_manager.opponent_cards_on_battlefield.size() != 0:
		var cards_to_attack = battle_manager.opponent_cards_on_battlefield.duplicate()
		for card in cards_to_attack:
			var target = choose_attack_target(card, battle_manager.player_cards_on_battlefield)
			if target:
				await battle_manager.attack(card, target, CardBase.Side.OPPONENT)
			else:
				await battle_manager.direct_attack(card, CardBase.Side.OPPONENT)
	battle_manager.end_opponent_turn()

func _try_play_card(battle_manager) -> void:
	var hand = battle_manager.opp_hand.hand
	if hand.size() == 0:
		battle_manager.end_opponent_turn()
		return
	
	var slot = battle_manager.empty_monster_cards_slots.pick_random()
	battle_manager.empty_monster_cards_slots.erase(slot)
	
	var card = choose_card_to_play(hand, battle_manager.empty_monster_cards_slots)
	if not card:
		battle_manager.end_opponent_turn()
		return
	
	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", slot.position, battle_manager.CARD_MOVE_SPEED)
	var tween2 = get_tree().create_tween()
	tween2.tween_property(card, "scale", Vector2(battle_manager.SMALL_CARD_SCALE, battle_manager.SMALL_CARD_SCALE), battle_manager.CARD_MOVE_SPEED)
	card.get_node("AnimationPlayer").play("card_flip")
	
	battle_manager.opp_hand.remove_card_from_hand(card)
	card.card_slot_card_is_in = slot
	battle_manager.opponent_cards_on_battlefield.append(card)
	await battle_manager.wait(1)

func choose_card_to_play(hand: Array[CardBase], empty_slots: Array) -> CardBase:
	if hand.size() == 0:
		return null
	var best = hand[0]
	for c in hand:
		if c.attack > best.attack:
			best = c
	return best

func choose_attack_target(attacker: CardBase, enemy_cards_on_field: Array[CardBase]) -> CardBase:
	if enemy_cards_on_field.size() > 0:
		return enemy_cards_on_field.pick_random()
	return null  # ataque direto ao herói
