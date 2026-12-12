extends Sprite2D

@export var speed := 300

var half_size: Vector2

func _ready() -> void:
	half_size = get_rect().size * scale / 2

func _process(delta):
	var v:Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	position += v * speed * delta
	var screen: Vector2 = get_viewport_rect().size
	position = position.clamp(half_size, screen - half_size)