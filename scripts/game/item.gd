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


## Kervana değince çağrılır: bir daha çarpışmaz, küçük bir "pop" efektiyle kaybolur.
func collect() -> void:
	set_deferred("monitorable", false)
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "scale", Vector2(1.4, 1.4), 0.15)
	tween.tween_property(self, "modulate:a", 0.0, 0.15)
	tween.chain().tween_callback(queue_free)
