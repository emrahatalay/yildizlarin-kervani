class_name ScrollingBackground
extends Node2D
## Çöl zeminini aşağı kaydırır; kervan ilerliyormuş gibi görünür.
## Tiles altında üç kopya var: normal, dikeyde aynalanmış (flip_v), normal. Aynalama sayesinde
## birleşim yerleri dikişsiz olur ve desen her 2 kopya boyunda bir tekrar eder.

@export var speed := 500.0

@onready var tiles: Node2D = $Tiles
@onready var _tile_height: float = ($Tiles/A as Sprite2D).get_rect().size.y * ($Tiles/A as Sprite2D).scale.y

var _offset := 0.0


func _process(delta: float) -> void:
	_offset = fmod(_offset + speed * delta, _tile_height * 2.0)
	tiles.position.y = _offset
