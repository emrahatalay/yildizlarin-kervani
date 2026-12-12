class_name Caravan
extends Area2D
## Oyuncunun kervanı. Parmağı sağa-sola sürükleyerek (ya da ok tuşlarıyla) yönlendirilir.
## Eşyalara değince sinyal yayar; puanı ve oyun akışını Game sahnesi yönetir.

signal collected(kind: StringName)
signal hit(hearts_left: int)
signal destroyed

## Kervanın yatayda gidebileceği en yüksek hız (piksel/sn).
@export var max_speed := 2400.0
## Ekran kenarından bırakılacak boşluk.
@export var edge_margin := 70.0
## Sürükleme hassasiyeti: parmak 1 piksel giderse kervan kaç piksel gider.
@export var drag_sensitivity := 1.3

var health := Health.new()
var target_x := 540.0


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		target_x += event.relative.x * drag_sensitivity
		target_x = clampf(target_x, edge_margin, get_viewport_rect().size.x - edge_margin)


func _physics_process(delta: float) -> void:
	var axis := Input.get_axis("move_left", "move_right")
	if axis != 0.0:
		target_x = position.x + axis * max_speed * delta
	health.tick(delta)
	position.x = Steering.step(position.x, target_x, max_speed, delta,
		edge_margin, get_viewport_rect().size.x - edge_margin)
	# Darbeden sonra dokunulmazken yanıp söner.
	modulate.a = 0.4 if health.is_invulnerable() and int(Time.get_ticks_msec() / 100) % 2 == 0 else 1.0


func _on_area_entered(area: Area2D) -> void:
	if not area is Item:
		return
	var item := area as Item
	if SpawnTable.is_obstacle(item.kind):
		if health.take_hit():
			hit.emit(health.hearts)
			if health.is_dead():
				destroyed.emit()
		item.collect()
	else:
		collected.emit(item.kind)
		item.collect()
