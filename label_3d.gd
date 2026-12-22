extends Label3D

var hp : int = 0
var atk : int = 0
var speed : int = 0

func set_hp(new_hp):
	hp = new_hp
	text = "ATK: " + str(atk) + "\nHP: " + str(hp) + "\nSPEED: " + str(speed)
