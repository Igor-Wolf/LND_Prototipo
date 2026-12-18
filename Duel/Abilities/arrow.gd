extends Node

const ABILITY_TRIGGER_EVENT = "card_placed"
const ARROW_DAMAGE = 1

func trigger_ability(card_with_ability, trigger_event) -> void:
	if ABILITY_TRIGGER_EVENT != trigger_event:
		return
	EventBus.emit_signal("inputs_changed", true)
	EventBus.emit_signal("end_turn_button_changed", false)
	
	await EventBus.wait(1)
	
	EventBus.emit_signal("direct_damage_to_hero", ARROW_DAMAGE, CardBase.Side.OPPONENT)
	
	await EventBus.wait(1)
	
	EventBus.emit_signal("end_turn_button_changed", true)
	EventBus.emit_signal("inputs_changed", false)

func end_turn_reset():
	pass
