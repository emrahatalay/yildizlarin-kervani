@tool
class_name Steering
extends RefCounted
## Kervanın parmağı takip etmesi: hedef x'e en fazla max_speed hızıyla yaklaşır, ekran sınırında durur.


static func step(current_x: float, target_x: float, max_speed: float, delta: float, min_x: float, max_x: float) -> float:
	return clampf(move_toward(current_x, target_x, max_speed * delta), min_x, max_x)
