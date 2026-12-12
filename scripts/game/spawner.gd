class_name Spawner
extends Node2D
## Belirli aralıklarla, ekranın sağ kenarının hemen dışında, yolun rastgele bir yüksekliğine eşya koyar.
## Hangi türün hangi sahneyi kullanacağı Inspector'daki item_scenes sözlüğünde ayarlıdır.
## y_sort_enabled açık: yukarıdaki (uzaktaki) eşyalar aşağıdakilerin arkasında çizilir.

@export var item_scenes: Dictionary[StringName, PackedScene] = {}
## Yolun üst/alt sınırı; Caravan'daki değerlerle aynı olmalı.
@export var lane_top := 680.0
@export var lane_bottom := 980.0
## Eşyaların ekranın sağ kenarından ne kadar ötede belireceği.
@export var spawn_ahead := 220.0
## Uzaktaki (üstteki) eşyaların ölçeği.
@export var far_scale := 0.8
## Toplanabilirin tek değil, dizi halinde (çizgi ya da dalga) gelme olasılığı.
@export_range(0.0, 1.0) var trail_chance := 0.35
## Dizideki eşyalar arası yatay mesafe.
@export var trail_spacing := 130.0

var interval := 0.9
var obstacle_ratio := 0.25
var rng := RandomNumberGenerator.new()
var _elapsed := 0.0
var _running := false


func configure(level: Dictionary, rng_seed: int = -1) -> void:
	interval = level.spawn_interval
	obstacle_ratio = level.obstacle_ratio
	if rng_seed >= 0:
		rng.seed = rng_seed
	else:
		rng.randomize()
	_elapsed = 0.0
	_running = true


func stop() -> void:
	_running = false


func _process(delta: float) -> void:
	if not _running:
		return
	_elapsed += delta
	while _elapsed >= interval:
		_elapsed -= interval
		spawn_one()


func spawn_one() -> Item:
	var kind := SpawnTable.pick(rng, obstacle_ratio)
	var y := rng.randf_range(lane_top, lane_bottom)
	if SpawnTable.is_obstacle(kind) or kind == &"star" or rng.randf() > trail_chance:
		return _place(kind, 0.0, y)
	# Dizi: 4-6 aynı eşya, düz ya da dalgalı bir çizgide.
	var count := rng.randi_range(4, 6)
	var wave := rng.randf() < 0.5
	var slope := rng.randf_range(-40.0, 40.0)
	var first: Item = null
	for i in count:
		var dy := sin(i * 0.9) * 90.0 if wave else slope * i
		var item := _place(kind, i * trail_spacing, clampf(y + dy, lane_top, lane_bottom))
		if first == null:
			first = item
	# Dizi uzun sürdüğü için bir sonraki doğuşu biraz geciktir.
	_elapsed -= interval * count * 0.45
	return first


func _place(kind: StringName, extra_x: float, y: float) -> Item:
	var scene: PackedScene = item_scenes.get(kind)
	if scene == null:
		push_error("Spawner: '%s' için sahne atanmamış" % kind)
		return null
	var item := scene.instantiate() as Item
	var camera := get_viewport().get_camera_2d()
	var right_edge := get_viewport_rect().size.x
	if camera:
		right_edge = camera.get_screen_center_position().x + get_viewport_rect().size.x / 2.0
	item.position = Vector2(right_edge + spawn_ahead + extra_x, y)
	item.scale = Vector2.ONE * lerpf(far_scale, 1.0, inverse_lerp(lane_top, lane_bottom, y))
	add_child(item)
	return item
