extends Node

const ABILITY_TRIGGER_EVENT = "after_attack"

var already_activated = false

func trigger_ability(card_with_ability, trigger_event) -> void:
	if ABILITY_TRIGGER_EVENT != trigger_event:
		return
	if already_activated:
		return
	# Pede ao BattleManager para remover a marca de "já atacou" desta carta
	EventBus.emit_signal("remove_attacked_mark", card_with_ability)
	already_activated = true

func end_turn_reset():
	already_activated = false
