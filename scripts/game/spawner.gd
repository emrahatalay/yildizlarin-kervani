class_name Spawner
extends Node2D
## Belirli aralıklarla ekranın üstünde rastgele bir eşya oluşturur.
## Hangi türün hangi sahneyi kullanacağı Inspector'daki item_scenes sözlüğünde ayarlıdır.

@export var item_scenes: Dictionary[StringName, PackedScene] = {}
## Eşyaların ekran kenarından uzaklığı.
@export var edge_margin := 90.0

var interval := 0.9
var scroll_speed := 500.0
var obstacle_ratio := 0.25
var rng := RandomNumberGenerator.new()
var _elapsed := 0.0
var _running := false


func configure(level: Dictionary, rng_seed: int = -1) -> void:
	interval = level.spawn_interval
	scroll_speed = level.scroll_speed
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
	var scene: PackedScene = item_scenes.get(kind)
	if scene == null:
		push_error("Spawner: '%s' için sahne atanmamış" % kind)
		return null
	var item := scene.instantiate() as Item
	item.speed = scroll_speed
	var width := get_viewport_rect().size.x
	item.position = Vector2(rng.randf_range(edge_margin, width - edge_margin), -150.0)
	add_child(item)
	return item
