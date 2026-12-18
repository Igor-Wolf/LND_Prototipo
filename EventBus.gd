extends Node

signal inputs_changed(disabled: bool)
signal end_turn_button_changed(enabled: bool)
signal direct_damage_to_hero(amount: int, target_side)
signal field_damage_requested(amount: int, target_side, source_card, destroy_source: bool)
signal destroy_card_requested(card, side)
signal remove_attacked_mark(card)

# Pausa sem depender do BattleManager
func wait(seconds: float):
	var t = get_tree().create_timer(seconds)
	await t.timeout
