class_name OpponentStandardBehavior extends OpponentBehavior

func play_turn(battle_manager) -> void:
	# Regenera mana do oponente no início do turno
	battle_manager.regenerate_mana(CardBase.Side.OPPONENT)
	
	battle_manager.end_turn_button.disabled = true
	battle_manager.end_turn_button.visible = false

	battle_manager.battle_timer.start()
	await battle_manager.battle_timer.timeout

	if battle_manager.opponent_deck.internal_deck.size() != 0:
		battle_manager.opponent_deck.draw_card()

		battle_manager.battle_timer.start()
		await battle_manager.battle_timer.timeout

	# Tenta jogar cartas enquanto houver slots e cartas pagáveis
	while battle_manager.empty_monster_cards_slots.size() > 0 or battle_manager.empty_magic_cards_slots.size() > 0:
		var hand_size_before = battle_manager.opp_hand.hand.size()
		await _try_play_card(battle_manager)
		if battle_manager.opp_hand.hand.size() == hand_size_before:
			break  # Não conseguiu jogar nada, evita loop infinito

	# Fase de ataque
	if battle_manager.opponent_cards_on_battlefield.size() != 0:
		var cards_to_attack = battle_manager.opponent_cards_on_battlefield.duplicate()
		var i = 0
		while i < cards_to_attack.size():
			var card = cards_to_attack[i]

			# Se já atacou duas vezes este turno, pule definitivamente
			if card in battle_manager.opponent_cards_that_attacked_this_turn:
				i += 1
				continue

			# Verifica se a carta ainda está viva e no campo
			if card.defeated:
				i += 1
				continue

			if card not in battle_manager.opponent_cards_on_battlefield:
				i += 1
				continue

			# Verifica se já atacou neste turno (a não ser que tenha attack_twice)
			if card in battle_manager.opponent_cards_that_attacked_this_turn:
				i += 1
				continue

			# PRIMEIRO ATAQUE
			await _perform_opponent_attack(card, battle_manager)

			# Verifica se a carta morreu ou saiu do campo após o ataque
			if card.defeated:
				i += 1
				continue

			if card not in battle_manager.opponent_cards_on_battlefield:
				i += 1
				continue

			# Verifica se a habilidade attack_twice liberou outro ataque
			if card not in battle_manager.opponent_cards_that_attacked_this_turn:
				# SEGUNDO ATAQUE
				await _perform_opponent_attack(card, battle_manager)
				# Marca como atacada duas vezes para impedir terceiro ataque
				battle_manager.opponent_cards_that_attacked_this_turn.append(card)
				i += 1
				continue

			i += 1
	battle_manager.end_opponent_turn()

# Executa um ataque do oponente
func _perform_opponent_attack(card: CardBase, battle_manager) -> void:

	if card.defeated:
		return

	if card not in battle_manager.opponent_cards_on_battlefield:
		return

	var target = choose_attack_target(
		card,
		battle_manager.player_cards_on_battlefield
	)

	if target:
		await battle_manager.attack(
			card,
			target,
			CardBase.Side.OPPONENT
		)
	else:
		await battle_manager.direct_attack(
			card,
			CardBase.Side.OPPONENT
		)

# Joga uma carta da mão do oponente
func _try_play_card(battle_manager) -> void:
	var hand = battle_manager.opp_hand.hand
	if hand.size() == 0:
		return
	
	# Filtra apenas cartas que o oponente pode pagar
	var affordable_cards: Array[CardBase] = []
	print("Mão do oponente: ", hand.size(), " cartas | Mana: ", battle_manager.opponent_mana)
	for c in hand:
		print("  - ", c.card_type, " custo: ", c.mana_cost)
		for card in hand:
			if battle_manager.can_afford(card.mana_cost, CardBase.Side.OPPONENT):
				affordable_cards.append(card)
	
	if affordable_cards.size() == 0:
		return  # Não tem mana para jogar nada
	
	# Escolhe dentre as cartas que pode pagar
	var card = choose_card_to_play(
		affordable_cards,
		battle_manager.empty_monster_cards_slots,
		battle_manager.empty_magic_cards_slots
	)
	if not card:
		return
	
	# Escolhe o slot baseado no tipo da carta
	var slot: Node2D = null
	if card.card_type == "Magic":
		slot = choose_slot_for_card(card, battle_manager.empty_magic_cards_slots)
		if slot:
			battle_manager.empty_magic_cards_slots.erase(slot)
	else:
		slot = choose_slot_for_card(card, battle_manager.empty_monster_cards_slots)
		if slot:
			battle_manager.empty_monster_cards_slots.erase(slot)
	
	if not slot:
		return
	
	await battle_manager.opponent_play_card(card, slot)
	
	# Gasta mana após jogar com sucesso
	battle_manager.spend_mana(card.mana_cost, CardBase.Side.OPPONENT)

# Escolhe um slot aleatório
func choose_slot_for_card(card: CardBase, available_slots: Array) -> Node2D:

	if available_slots.size() == 0:
		return null

	return available_slots.pick_random()

# Escolhe qual carta jogar
func choose_card_to_play(
	hand: Array[CardBase],
	empty_monster_slots: Array,
	empty_magic_slots: Array
) -> CardBase:

	if hand.size() == 0:
		return null

	# 1. Prioriza cartas mágicas
	if empty_magic_slots.size() > 0:

		for card in hand:

			if card.card_type == "Magic":
				return card

	# 2. Prioriza monstros com habilidade
	if empty_monster_slots.size() > 0:

		for card in hand:

			if card.card_type == "Monster" and card.ability_script:
				return card

	# 3. Fallback: monstro com maior ataque
	if empty_monster_slots.size() > 0:

		var best: CardBase = null

		for c in hand:

			if c.card_type == "Monster":

				if not best or c.attack > best.attack:
					best = c

		if best:
			return best

	return null


# Escolhe o alvo do ataque
func choose_attack_target(
	attacker: CardBase,
	enemy_cards_on_field: Array[CardBase]
) -> CardBase:

	if enemy_cards_on_field.size() > 0:
		return enemy_cards_on_field.pick_random()

	return null  # ataque direto ao herói
