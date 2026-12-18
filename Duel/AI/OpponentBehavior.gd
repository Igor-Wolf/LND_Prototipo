class_name OpponentBehavior extends Node

# Interface que todo comportamento de oponente deve implementar
func play_turn(battle_manager) -> void:
	# Executa o turno completo do oponente
	pass

func choose_card_to_play(hand: Array[CardBase], empty_monster_slots: Array, empty_magic_slots: Array) -> CardBase:
	# Escolhe qual carta jogar na mesa. Retorna null se não jogar nenhuma.
	return null

func choose_attack_target(attacker: CardBase, enemy_cards_on_field: Array[CardBase]) -> CardBase:
	# Escolhe qual carta do jogador atacar. Retorna null para ataque direto ao herói.
	return null
