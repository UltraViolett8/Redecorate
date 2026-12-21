extends Sprite2D

static var currently_grabbed = null

var is_grabbed =  false
var mouse_offset
var delay = 10
var gravity = 100
var velocity = Vector2.ZERO
var can_fall = true

func _physics_process(delta: float) -> void:
	if is_grabbed == true:
		velocity = Vector2.ZERO
		var tween = get_tree().create_tween()
		tween.tween_property(self,"position", get_global_mouse_position()-mouse_offset, delay * delta)
	elif can_fall:
		velocity.y += gravity * delta
		position.y += velocity.y * delta

		
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if currently_grabbed == null and get_rect().has_point(to_local(event.position)):
				is_grabbed = true
				currently_grabbed = self
				mouse_offset = get_global_mouse_position() - global_position
		else:
			is_grabbed = false
			if currently_grabbed == self:
				currently_grabbed = null
