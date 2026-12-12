@tool
class_name ScoreRules
extends RefCounted
## Puan ve yıldız kuralları.

const POINTS := {&"water": 10, &"date": 10, &"star": 25}


static func points_for(kind: StringName) -> int:
	return POINTS.get(kind, 0)


## Kervan yolda kaldıysa (survived = false) yıldız yok; değilse geçilen eşik sayısı.
static func stars_for(score: int, thresholds: Array, survived: bool) -> int:
	if not survived:
		return 0
	var stars := 0
	for t in thresholds:
		if score >= t:
			stars += 1
	return stars
