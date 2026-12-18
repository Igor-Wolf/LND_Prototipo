extends Node

const TORNADO_DAMAGE = 1
const ABILITY_TRIGGER_EVENT = "card_placed"

func trigger_ability(card_with_ability, trigger_event) -> void:
	if ABILITY_TRIGGER_EVENT != trigger_event:
		return
	EventBus.emit_signal("inputs_changed", true)
	EventBus.emit_signal("end_turn_button_changed", false)
	
	await EventBus.wait(1)
	
	# Pede ao BattleManager para aplicar dano em campo e destruir o próprio tornado
	var target_side = CardBase.Side.PLAYER if card_with_ability.side == CardBase.Side.OPPONENT else CardBase.Side.OPPONENT
	EventBus.emit_signal("field_damage_requested", TORNADO_DAMAGE, target_side, card_with_ability, true)
	await EventBus.wait(1)
	
	EventBus.emit_signal("end_turn_button_changed", true)
	EventBus.emit_signal("inputs_changed", false)
