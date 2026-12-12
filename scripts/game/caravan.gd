class_name Caravan
extends Area2D
## Oyuncunun kervanı: baş deve (bu node) sağa doğru ilerler, oyuncu onu yolun içinde yukarı-aşağı yönlendirir.
## Arkadaki yük develeri (followers) baş devenin izini biraz gecikmeyle takip eder.
## Eşyalara değince sinyal yayar; puanı ve oyun akışını Game sahnesi yönetir.

signal collected(kind: StringName, at: Vector2)
signal hit(hearts_left: int)
signal destroyed

## Sağa ilerleme hızı (piksel/sn). Game bölüme göre ayarlar.
@export var forward_speed := 450.0
## Yukarı-aşağı en yüksek hız (piksel/sn).
@export var steer_speed := 1400.0
## Yürünebilir yolun üst ve alt sınırı (ayakların y'si).
@export var lane_top := 660.0
@export var lane_bottom := 990.0
## Sürükleme hassasiyeti: parmak 1 piksel giderse kervan kaç piksel gider.
@export var drag_sensitivity := 1.4
## Yolun üstünde (uzakta) ne kadar küçük görüneceği.
@export var far_scale := 0.8
## Peşinden gelen yük develeri (sahnede Inspector'dan atanır).
@export var followers: Array[Node2D] = []
## Develer arası mesafe (piksel) ve takip gecikmesi (sn).
@export var follower_spacing := 230.0
@export var follower_delay := 0.22

var health := Health.new()
var target_y := 820.0
var _history: Array[float] = []

@onready var body: AnimatedSprite2D = $Body


func _ready() -> void:
	target_y = position.y


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		target_y = clampf(target_y + event.relative.y * drag_sensitivity, lane_top, lane_bottom)


func _physics_process(delta: float) -> void:
	var axis := Input.get_axis("move_up", "move_down")
	if axis != 0.0:
		target_y = clampf(position.y + axis * steer_speed * delta, lane_top, lane_bottom)
	health.tick(delta)
	position.x += forward_speed * delta
	position.y = Steering.step(position.y, target_y, steer_speed, delta, lane_top, lane_bottom)
	scale = Vector2.ONE * depth_scale(position.y)
	body.speed_scale = forward_speed / 450.0
	# Darbeden sonra dokunulmazken yanıp söner.
	body.modulate.a = 0.4 if health.is_invulnerable() and Time.get_ticks_msec() % 200 < 100 else 1.0
	_update_followers(delta)


## Fener ışığı yalnızca gece yanar.
func set_lantern(on: bool) -> void:
	$LanternGlow.visible = on


## Yolun üst kısmındakiler uzakta: küçük görünür.
func depth_scale(y: float) -> float:
	return lerpf(far_scale, 1.0, inverse_lerp(lane_top, lane_bottom, y))


func stop() -> void:
	set_physics_process(false)
	set_process_unhandled_input(false)
	body.pause()
	for f in followers:
		var anim := f.get_node_or_null("Body") as AnimatedSprite2D
		if anim:
			anim.pause()


func _update_followers(delta: float) -> void:
	_history.push_front(position.y)
	var frames_per_follower := maxi(1, int(follower_delay / maxf(delta, 0.001)))
	_history.resize(mini(_history.size(), frames_per_follower * (followers.size() + 1) + 1))
	for i in followers.size():
		var f := followers[i]
		var idx := mini((i + 1) * frames_per_follower, _history.size() - 1)
		f.position = Vector2(position.x - follower_spacing * (i + 1), _history[idx])
		f.scale = Vector2.ONE * depth_scale(f.position.y)
		var anim := f.get_node_or_null("Body") as AnimatedSprite2D
		if anim:
			anim.speed_scale = body.speed_scale


func _on_area_entered(area: Area2D) -> void:
	if not area is Item:
		return
	var item := area as Item
	if SpawnTable.is_obstacle(item.kind):
		if health.take_hit():
			%HitBurst.restart()
			hit.emit(health.hearts)
			if health.is_dead():
				destroyed.emit()
		item.collect()
	else:
		collected.emit(item.kind, item.position)
		item.collect()
