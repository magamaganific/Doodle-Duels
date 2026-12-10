extends Control

var color_dict = {
	"black" : Color(0.0, 0.0, 0.0, 1.0),
	"white" : Color(1.0, 1.0, 1.0, 1.0),
	"red" : Color(1.0, 0.0, 0.0, 1.0),
	"orange" : Color(1.0, 0.478, 0.0, 1.0),
	"yellow" : Color(1.0, 1.0, 0.0, 1.0),
	"green" : Color(0.0, 1.0, 0.0, 1.0),
	"blue" : Color(0.0, 0.533, 1.0, 1.0),
	"purple" : Color(0.478, 0.0, 1.0, 1.0)
}

var key_dict = {
	"1":"black",
	"2":"white",
	"3":"red",
	"4":"orange",
	"5":"yellow",
	"6":"green",
	"7":"blue",
	"8":"purple"
}

func _ready():
	$black.grab_focus()

func key_press_color(button):
	#print("button: ", button)
	get_node(button).grab_focus()
	Globals.color = color_dict[button]
	pass
	
func _unhandled_input(event: InputEvent) -> void:
	#print("event: ", event.as_text())
	if event.as_text() in key_dict:
		print(key_dict[event.as_text()])
		key_press_color(key_dict[event.as_text()])

func _on_black_pressed():
	Globals.color = color_dict["black"]

func _on_white_pressed():
	Globals.color = color_dict["white"]

func _on_red_pressed():
	Globals.color = color_dict["red"]

func _on_orange_pressed():
	Globals.color = color_dict["orange"]

func _on_yellow_pressed():
	Globals.color = color_dict["yellow"]

func _on_green_pressed():
	Globals.color = color_dict["green"]

func _on_blue_pressed():
	Globals.color = color_dict["blue"]

func _on_purple_pressed():
	Globals.color = color_dict["purple"]
