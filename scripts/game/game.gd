class_name Game
extends Node2D
## Bir bölümün oynanışı: süre, puan, can ve bitiş.
## Kervan ve HUD sinyalleri sahnede (Node > Signals) bu script'teki _on_... fonksiyonlarına bağlı.

signal finished(score: int, survived: bool)

## Sahneyi tek başına (F6) çalıştırırken hangi bölümün yükleneceği. -1: GameState'teki bölüm.
@export var level_override := -1

var score := 0
var time_left := 0.0
var level: Dictionary
var _ended := false

@onready var spawner: Spawner = $Spawner
@onready var caravan: Caravan = $Caravan
@onready var hud: Hud = $HUD
@onready var background: ScrollingBackground = $Background


func _ready() -> void:
	level = Levels.get_level(level_override if level_override >= 0 else GameState.current_level)
	var view := get_viewport_rect().size
	caravan.position = Vector2(view.x / 2.0, view.y - 360.0)
	caravan.target_x = caravan.position.x
	background.speed = level.scroll_speed
	spawner.configure(level)
	time_left = level.duration
	hud.show_city(level.city)
	hud.show_score(score)
	hud.show_hearts(caravan.health.hearts)
	hud.show_time(time_left, level.duration)
	finished.connect(GameState.finish_level)
	Audio.play_game_music()


func _process(delta: float) -> void:
	if _ended:
		return
	time_left = maxf(0.0, time_left - delta)
	hud.show_time(time_left, level.duration)
	if time_left <= 0.0:
		_end(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_GO_BACK_REQUEST:
		pause()


func pause() -> void:
	if _ended or not is_inside_tree():
		return
	get_tree().paused = true
	hud.set_paused(true)


func resume() -> void:
	get_tree().paused = false
	hud.set_paused(false)


func _end(survived: bool) -> void:
	if _ended:
		return
	_ended = true
	spawner.stop()
	caravan.set_physics_process(false)
	caravan.set_process_unhandled_input(false)
	await get_tree().create_timer(0.8).timeout
	finished.emit(score, survived)


func _on_caravan_collected(kind: StringName) -> void:
	score += ScoreRules.points_for(kind)
	hud.show_score(score)


func _on_caravan_hit(hearts_left: int) -> void:
	hud.show_hearts(hearts_left)


func _on_caravan_destroyed() -> void:
	_end(false)


func _on_hud_pause_pressed() -> void:
	pause()


func _on_hud_resume_pressed() -> void:
	resume()


func _on_hud_menu_pressed() -> void:
	GameState.go_to(GameState.SCENE_MENU)
