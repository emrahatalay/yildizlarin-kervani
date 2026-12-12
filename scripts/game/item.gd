class_name Item
extends Area2D
## Yukarıdan inen her şeyin ortak davranışı (su, hurma, yıldız, kum fırtınası, yılan, haydut kampı).
## Her eşya türü, item.tscn'den türetilmiş (inherited) ayrı bir sahnedir: görseli ve çarpışma şekli orada ayarlanır.

## Bu eşyanın türü. SpawnTable ve ScoreRules bu adı kullanır.
@export var kind: StringName = &"water"
## Görselin saniyedeki dönüşü (radyan). Kum fırtınası döner, diğerleri 0.
@export var spin_speed := 0.0

var speed := 500.0

@onready var sprite: Sprite2D = $Sprite2D


func _physics_process(delta: float) -> void:
	position.y += speed * delta
	sprite.rotation += spin_speed * delta
	if position.y > get_viewport_rect().size.y + 250.0:
		queue_free()


## Kervana değince çağrılır: bir daha çarpışmaz, sesini çalar, küçük bir "pop" efektiyle kaybolur.
## Ses bitene kadar node silinmez (silinseydi ses yarıda kesilirdi).
func collect() -> void:
	set_deferred("monitorable", false)
	speed = 0.0
	var sound: AudioStreamPlayer = $Sound
	if sound.stream:
		sound.play()
	var tween := create_tween().set_parallel()
	tween.tween_property(sprite, "scale", sprite.scale * 1.4, 0.15)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.15)
	await tween.finished
	if sound.playing:
		await sound.finished
	queue_free()
