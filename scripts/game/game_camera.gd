class_name GameCamera
extends Camera2D
## Kervanı yatayda takip eden kamera. Kervan ekranın solunda kalır ki ileriyi görebilesin.
## shake() ile sarsılır: ofset rastgele titrer ve zamanla söner.

## Takip edilecek node (sahnede Inspector'dan atanır).
@export var target: Node2D
## Kervanın ekran merkezinin ne kadar solunda duracağı (piksel).
@export var lead := 470.0

var _shake_strength := 0.0
var _shake_time := 0.0
var _shake_left := 0.0


func _process(delta: float) -> void:
	if target:
		position = Vector2(target.position.x + lead, get_viewport_rect().size.y / 2.0)
	if _shake_left > 0.0:
		_shake_left = maxf(0.0, _shake_left - delta)
		var k := _shake_left / _shake_time
		offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake_strength * k * k
	else:
		offset = Vector2.ZERO


func shake(strength: float = 20.0, duration: float = 0.35) -> void:
	_shake_strength = maxf(strength, _shake_strength if _shake_left > 0.0 else 0.0)
	_shake_time = duration
	_shake_left = duration
