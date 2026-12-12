@tool
class_name SpawnTable
extends RefCounted
## Yukarıdan ne düşeceğine karar verir.

const COLLECTIBLES: Array[StringName] = [&"water", &"date", &"star"]
const COLLECTIBLE_WEIGHTS := [0.45, 0.40, 0.15]
const OBSTACLES: Array[StringName] = [&"sandstorm", &"snake", &"bandit"]


static func pick(rng: RandomNumberGenerator, obstacle_ratio: float) -> StringName:
	if rng.randf() < obstacle_ratio:
		return OBSTACLES[rng.randi_range(0, OBSTACLES.size() - 1)]
	return COLLECTIBLES[rng.rand_weighted(PackedFloat32Array(COLLECTIBLE_WEIGHTS))]


static func is_obstacle(kind: StringName) -> bool:
	return kind in OBSTACLES
