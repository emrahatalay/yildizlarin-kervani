@tool
class_name Health
extends RefCounted
## Kervanın canı. Darbeden sonra kısa bir süre dokunulmazdır, böylece üst üste iki engel tek can götürür.

const MAX_HEARTS := 3
const INVULN_TIME := 1.0

var hearts := MAX_HEARTS
var _invuln_left := 0.0


## Can düştüyse true döner.
func take_hit() -> bool:
	if is_dead() or is_invulnerable():
		return false
	hearts -= 1
	_invuln_left = INVULN_TIME
	return true


func tick(delta: float) -> void:
	_invuln_left = maxf(0.0, _invuln_left - delta)


func is_dead() -> bool:
	return hearts <= 0


func is_invulnerable() -> bool:
	return _invuln_left > 0.0
