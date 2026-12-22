extends CharacterBody2D

static var currently_grabbed = null


var min_time = 2
var max_time = 10
var lightswitch = false
var is_grabbed =  false
var mouse_offset = Vector2.ZERO
var delay = 10
var gravity = 50
var can_fall = true
@onready var timer = $Timer
var time = randf_range(min_time , max_time)
var tree = false
var panel = false
@onready var tree_timer = $"../Timer"
@onready var timer_label = $"../RichTextLabel"
var tree_time = 60.0


func _ready() -> void:
	$Sprite2D.show()
	$Sprite2D2.hide()
	$"../RichTextLabel2".show()	

func _physics_process(delta: float) -> void:
	if is_grabbed:
		velocity = Vector2.ZERO
		var target = get_global_mouse_position() - mouse_offset
		global_position = global_position.lerp(target, delay * delta)
	elif can_fall:
		velocity.y += gravity * delta
		move_and_slide()

func _process(delta: float) -> void:
	var time_left = timer.time_left
	var progress = 1 - (time_left / time)
	
	var tree_time_left = tree_timer.time_left
	var tree_progress = 0.1 - (tree_time_left / tree_time)
	timer_label.text = str(int(ceil(tree_timer.time_left)))

func _input(event: InputEvent) -> void:
	if not lightswitch:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if currently_grabbed == null and $Sprite2D.get_rect().has_point($Sprite2D.to_local(get_global_mouse_position())):
				is_grabbed = true
				currently_grabbed = self
				mouse_offset = get_global_mouse_position() - global_position
				timer.stop()
				can_fall = false
				
		else:
			if currently_grabbed != self:
				return
			is_grabbed = false
			currently_grabbed = null
			if tree:
				can_fall = false
				start_timer()
			elif panel:
				can_fall = false
				timer.stop()
			else:
				timer.stop()
				can_fall = true

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == self:
		tree = true
		if not is_grabbed:
			can_fall = false
			start_timer()

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == self:
		tree = false
		if not is_grabbed:
			timer.stop()
			if not panel:
				can_fall = true
		


func _on_button_pressed() -> void:
	lightswitch = true
	$"../RichTextLabel2".hide()
	start_tree_timer()

func _on_timer_timeout() -> void:
	if not is_grabbed and tree:
		can_fall = true
		

func _on_area_2d_2_body_entered(body: Node2D) -> void:
	if body == self:
		panel = true
		if not is_grabbed and not tree:
			timer.stop()
			can_fall = false

func _on_area_2d_2_body_exited(body: Node2D) -> void:
	if body == self:
		panel = false
		if not is_grabbed and not tree:
			timer.stop()
			can_fall = true

func start_timer():
	time = randf_range(min_time , max_time)
	timer.start(time)

func _on_area_2d_3_body_entered(body: Node2D) -> void:
	if body == self and lightswitch:
		lightswitch = false
		add_to_group("broken")
		$Sprite2D.hide()
		$Sprite2D2.show()
		Global.lives -= 1
		Global.broken_ornaments += 1
		if Global.lives <= 0:
			get_tree().change_scene_to_file("res://loser_lives.tscn")
		else:
			var tree_area = get_tree().get_first_node_in_group("tree_area")
			if tree_area:
				tree_area.check_win()


func start_tree_timer():
	tree_time = 60
	tree_timer.start(tree_time)

func _on_tree_timer_timeout() -> void:
	get_tree().change_scene_to_file("res://loser_time.tscn")
