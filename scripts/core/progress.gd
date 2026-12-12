@tool
class_name Progress
extends RefCounted
## Bölüm kilitleri ve bölüm sonucu hesabı.

var store: SaveStore


func _init(p_store: SaveStore) -> void:
	store = p_store


## İlk bölüm hep açık; diğerleri bir önceki bölümden en az 1 yıldız alınca açılır.
func is_unlocked(level: int) -> bool:
	return level == 0 or store.best_stars(level - 1) >= 1


func make_result(level: int, score: int, survived: bool) -> Dictionary:
	var data := Levels.get_level(level)
	var stars := ScoreRules.stars_for(score, data.thresholds, survived)
	var new_best := store.record(level, stars)
	return {
		"level": level, "city": data.city, "score": score,
		"stars": stars, "survived": survived, "new_best": new_best,
	}
