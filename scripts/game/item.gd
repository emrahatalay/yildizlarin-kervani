class_name Item
extends Area2D
## Yolda karşılaşılan her şeyin ortak davranışı (su, hurma, yıldız, kum fırtınası, yılan, haydut kampı).
## Her tür, item.tscn'den türetilmiş (inherited) ayrı bir sahnedir: görseli (Visual), animasyonu,
## çarpışma şekli ve sesi orada ayarlanır. Eşyalar dünyada durur; kervan onlara doğru yürür.

## Bu eşyanın türü. SpawnTable ve ScoreRules bu adı kullanır.
@export var kind: StringName = &"water"
## Kendi kendine hareket (piksel/sn). Yılan ve kum fırtınası kervana doğru (sola) gelir.
@export var drift := Vector2.ZERO
## Yukarı-aşağı salınım genliği (piksel); kum fırtınası yolda zikzak çizer.
@export var wobble := 0.0

var _base_y := 0.0
var _time := 0.0

@onready var visual: Node2D = $Visual


func _ready() -> void:
	_base_y = position.y
	_time = randf() * TAU


func _physics_process(delta: float) -> void:
	_time += delta
	position.x += drift.x * delta
	_base_y += drift.y * delta
	position.y = _base_y + sin(_time * 1.6) * wobble
	var camera := get_viewport().get_camera_2d()
	if camera and position.x < camera.get_screen_center_position().x - get_viewport_rect().size.x:
		queue_free()


## Kervana değince çağrılır: bir daha çarpışmaz, sesini ve (varsa) patlama efektini oynatır,
## küçük bir "pop" ile kaybolur. Ses ve efekt bitene kadar node silinmez.
func collect() -> void:
	set_deferred("monitorable", false)
	drift = Vector2.ZERO
	wobble = 0.0
	var sound: AudioStreamPlayer = $Sound
	if sound.stream:
		sound.play()
	var burst := get_node_or_null("Burst") as CPUParticles2D
	if burst:
		burst.restart()
	var shadow := get_node_or_null("Shadow") as CanvasItem
	var tween := create_tween().set_parallel()
	tween.tween_property(visual, "scale", visual.scale * 1.35, 0.15)
	tween.tween_property(visual, "modulate:a", 0.0, 0.15)
	if shadow:
		tween.tween_property(shadow, "modulate:a", 0.0, 0.15)
	await tween.finished
	if burst:
		await get_tree().create_timer(burst.lifetime).timeout
	if sound.playing:
		await sound.finished
	queue_free()
