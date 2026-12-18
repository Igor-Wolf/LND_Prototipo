class_name CardDatabase

const CARDS ={# Attack, Health, Card Type, ability text, Ability script / Mana Cost
	
	"Knight" : [2, 3, "Monster", null, null, 2],
	"Archer" : [1,1, "Monster","res://Duel/Abilities/arrow.gd", "Deal 1 damage to opponent when played", 1],
	"Demon" : [4,3, "Monster",null, null, 4],
	"Soldier": [1,2, "Monster","res://Duel/Abilities/attack_twice.gd", "If this card attacks, it can attack once again",2],
	"Tornado": [null, null, "Magic","res://Duel/Abilities/tornado.gd" , "Deal 1 damage to all opponent cards", 1]
	
	
}
