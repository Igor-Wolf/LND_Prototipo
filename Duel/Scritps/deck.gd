class_name PlayerDeck extends DeckBase

func _ready() -> void:
	hand = %PlayerHand
	deck_visual = self
	card_names = ["Knight", "Archer", "Knight", "Demon", "Soldier", "Soldier", "Soldier", "Tornado"]
	card_scene_path = "res://Duel/Scenes/card.tscn"
	starting_hand_size = 5
	card_draw_speed = 0.2
	limit_one_draw_per_turn = true
	disable_when_empty = true
	play_flip_animation = true
	side = CardBase.Side.PLAYER
	super._ready()
