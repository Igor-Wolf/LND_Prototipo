class_name Card extends CardBase

signal hovered
signal hovered_off


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Não assume mais que o pai é CardManager.
	# Quem instancia a carta deve conectar os sinais, ex:
	#   card.connect("hovered", manager.on_hovered_over_card)
	pass


func _on_area_2d_mouse_entered() -> void:
	emit_signal("hovered", self)


func _on_area_2d_mouse_exited() -> void:
	emit_signal("hovered_off", self)


# Método opcional para conectar a um gerenciador que tenha connect_card_signals
func connect_to_manager(manager: Object) -> void:
	if manager.has_method("connect_card_signals"):
		manager.connect_card_signals(self)
