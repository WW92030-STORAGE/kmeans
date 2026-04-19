extends Node

var SSE = 0

func fullHue(colorIndex: float):
	var index = int(colorIndex * 6.0)
	var val = (colorIndex * 6.0) - index
	var red = 0
	var green = 0
	var blue = 0
	if (index == 0):
		red = 1
		blue = 0
		green = val
	elif (index == 1):
		red = 1 - val
		green = 1
		blue = 0
	elif (index == 2):
		red = 0
		green = 1
		blue = val
	elif (index == 3):
		red = 0
		green = 1 - val
		blue = 1
	elif (index == 4):
		red = val
		green = 0
		blue = 1
	elif (index == 5):
		red = 1
		green = 0
		blue = 1 - val
	else:
		red = 1
		green = 1
		blue = 1
		
	return Color(red, green, blue, 1)
