extends Node2D

@onready var POINT = preload("res://point.tscn")
@onready var CORE = preload("res://core.tscn")

# Add points and stuff

func addPoint(position):
	var point = POINT.instantiate()
	point.global_position = position
	$POINTS.add_child(point)
	
func addCore(position):
	var core = CORE.instantiate()
	core.global_position = position
	$CORES.add_child(core)
	
# Computation

func getCoreIndex(point):
	return point.get_meta("core_index")

func getClosestCore(point):
	var p = point.position
	var mindist = INF
	var solution = -1
	var cores = $CORES.get_children()
	for i in range(len(cores)):
		var core = cores[i]
		var dist = (core.global_position - p).length_squared()
		if dist < mindist:
			mindist = dist
			solution = i
		
	return solution

func compute_sse():
	var SSE = 0
	for point in $POINTS.get_children():
		var index = getCoreIndex(point)
		if index >= 0 and index < len($CORES.get_children()): 
			var closest_core = $CORES.get_children()[index]
			# print(closest_core)
			if closest_core != null:
				SSE += (closest_core.global_position - point.global_position).length_squared()
	return SSE

func iterate():
	reassign()
	move()
	
func reassign():
	for point in $POINTS.get_children():
		var index = getClosestCore(point)
		point.set_meta("core_index", index)
	
func move():
	var cores = $CORES.get_children()
	var points = $POINTS.get_children()
	var sums = []
	var counts = []
	for i in range(len(cores)):
		sums.append(Vector2(0, 0))
		counts.append(0)
		
	for point in points:
		var index = point.get_meta("core_index")
		if index < 0 or index >= len(cores):
			continue
			
		counts[index] += 1
		sums[index] += point.global_position
	
	for i in range(len(cores)):
		if counts[i] > 0:
			var mean = sums[i] / counts[i]
			cores[i].global_position = mean

# Onready

func _ready():
	pass
	
# User input and processing
	
func _process(delta):
	if Input.is_action_just_pressed("HUD"):
		print("HUD")
		if !$HUD.visible:
			$HUD.show()
		else:
			$HUD.hide()
	elif Input.is_action_just_pressed("LMB") and !$HUD.visible:
		addPoint(get_global_mouse_position())
	elif Input.is_action_just_pressed("RMB") and !$HUD.visible:
		addCore(get_global_mouse_position())
	elif Input.is_action_just_pressed("removepoints"):
		_on_clearpts_button_down()
	elif Input.is_action_just_pressed("removecores"):
		_on_clearcores_button_down()
	elif Input.is_action_just_pressed("reassign"):
		reassign()
	elif Input.is_action_just_pressed("iterate"):
		iterate()
	elif Input.is_action_just_pressed("move"):
		move()
		
	Globals.SSE = compute_sse()
	$HUD/LABEL.text = str(Globals.SSE)
	
	# Set colors
	var cores = $CORES.get_children()
	for i in range(len(cores)):
		var hue = float(i) / float(len(cores))
		# print(i, Globals.fullHue(hue), cores[i])
		cores[i].texture.gradient.colors = [Globals.fullHue(hue)]
		
	var points = $POINTS.get_children()
	for i in range(len(points)):
		var point = points[i]
		var index = point.get_meta("core_index")
		if index < 0 or index >= len(cores):
			continue
		var hue = float(index) / float(len(cores))
		var color = 0.5 * Globals.fullHue(hue) + 0.5 * Color(1, 1, 1, 1)
		point.texture.gradient.colors = [color]

# Normalize to center of screen
func getpos():
	var x = int($HUD/X.text)
	var y = int($HUD/Y.text)
	print(x, ", ", y)
	return Vector2(x, y) + get_window().size * 0.5

func _on_point_button_down() -> void:
	var position = getpos()
	addPoint(position)
	

func _on_core_button_down() -> void:
	var position = getpos()
	addCore(position)


func _on_clearpts_button_down() -> void:
	for child in $POINTS.get_children():
		child.queue_free()

func _on_clearcores_button_down() -> void:
	for child in $CORES.get_children():
		child.queue_free()


func _on_iterate_button_down() -> void:
	iterate()


func _on_reassign_button_down() -> void:
	reassign()


func _on_move_button_down() -> void:
	move()
