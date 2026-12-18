class_name OpponentDeck extends DeckBase

func _ready() -> void:
	hand = %EnemyHand
	deck_visual = self
	card_names = ["Knight", "Archer", "Knight", "Demon", "Soldier", "Soldier", "Soldier", "Tornado"]
	card_scene_path = "res://Duel/Scenes/enemyCard.tscn"
	starting_hand_size = 5
	card_draw_speed = 0.2
	limit_one_draw_per_turn = false   # oponente não tem esse limite no protótipo
	disable_when_empty = true
	play_flip_animation = false
	side = CardBase.Side.OPPONENT        # sem animação de flip no oponente (conforme original)
	super._ready()
