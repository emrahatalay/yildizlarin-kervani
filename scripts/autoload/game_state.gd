extends Node
## Autoload (Proje Ayarları > Globals > Autoload): her sahneden "GameState" adıyla erişilir.
## Hangi bölümün oynandığını, son sonucu ve sahne geçişlerini tutar.

const SCENE_MENU := "res://scenes/ui/main_menu.tscn"
const SCENE_GAME := "res://scenes/game/game.tscn"
const SCENE_LEVEL_END := "res://scenes/ui/level_end.tscn"
const SCENE_SETTINGS := "res://scenes/ui/settings.tscn"

var progress := Progress.new(SaveStore.new())
var current_level := 0
var last_result: Dictionary = {}
## true ise ana menü doğrudan bölüm seçimiyle (Yolculuk Haritası) açılır.
var open_level_select := false


func _ready() -> void:
	apply_volume("Music", progress.store.get_setting("music_volume", 0.8))
	apply_volume("SFX", progress.store.get_setting("sfx_volume", 0.8))


func start_level(level: int) -> void:
	current_level = clampi(level, 0, Levels.COUNT - 1)
	go_to(SCENE_GAME)


func finish_level(score: int, survived: bool) -> void:
	last_result = progress.make_result(current_level, score, survived)
	go_to(SCENE_LEVEL_END)


func go_to(scene_path: String) -> void:
	get_tree().paused = false
	Transition.change_scene(scene_path)


## Oyundan ya da sonuç ekranından menüye dönerken şehir seçimini açık getirir.
func go_to_map() -> void:
	open_level_select = true
	go_to(SCENE_MENU)


func apply_volume(bus_name: String, linear: float) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus == -1:
		return
	AudioServer.set_bus_volume_db(bus, linear_to_db(linear))
	AudioServer.set_bus_mute(bus, linear <= 0.001)
