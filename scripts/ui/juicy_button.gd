class_name JuicyButton
extends Button
## Dokununca küçülüp yaylanarak geri gelen, üzerine gelince hafifçe büyüyen düğme.
## Herhangi bir Button node'una bu script'i eklemen yeterli (Inspector > Script).

## Basılıyken ölçek.
@export var press_scale := 0.92
## Üzerine gelince (masaüstünde) ölçek.
@export var hover_scale := 1.04

var _tween: Tween


func _ready() -> void:
	resized.connect(_center_pivot)
	_center_pivot()
	button_down.connect(_scale_to.bind(press_scale, 0.08, Tween.TRANS_QUAD))
	button_up.connect(_scale_to.bind(1.0, 0.35, Tween.TRANS_ELASTIC))
	mouse_entered.connect(func(): if not disabled: _scale_to(hover_scale, 0.15, Tween.TRANS_BACK))
	mouse_exited.connect(_scale_to.bind(1.0, 0.15, Tween.TRANS_BACK))


func _center_pivot() -> void:
	pivot_offset = size / 2.0


func _scale_to(target: float, time: float, trans: Tween.TransitionType) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_trans(trans).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "scale", Vector2.ONE * target, time)
