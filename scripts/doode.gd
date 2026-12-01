extends CharacterBody3D

func initialize(drawing : ImageTexture, given_position):
	$Sprite3D.texture = drawing
	position = given_position + Vector3(0,0, 10)
