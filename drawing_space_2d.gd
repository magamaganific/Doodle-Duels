extends Control

signal drawing_is_done

func _process(_delta):
	if Input.is_action_just_pressed("Enter"):
		#print("Enter")
		drawing_is_done.emit()
