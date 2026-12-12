class_name Game
extends Node2D
## Bir bölümün oynanışı: süre, puan, can, gündüz/gece ve bitiş.
## Kervan ve HUD sinyalleri sahnede (Node > Signals) bu script'teki _on_... fonksiyonlarına bağlı.

signal finished(score: int, survived: bool)

## Sahneyi tek başına (F6) çalıştırırken hangi bölümün yükleneceği. -1: GameState'teki bölüm.
@export var level_override := -1
## Puan yazısı sahnesi (+10 gibi).
@export var popup_scene: PackedScene
## Bölüm boyunca hız, başlangıç hızının bu katlarından bu katlarına çıkar.
@export var speed_ramp := Vector2(0.9, 1.15)

const POPUP_COLORS := {
	&"water": Color(0.65, 0.88, 1.0),
	&"date": Color(1.0, 0.8, 0.55),
	&"star": Color(1.0, 0.9, 0.4),
}

var score := 0
var time_left := 0.0
var level: Dictionary
var _ended := false

@onready var background: DesertBackground = $Background
@onready var actors: Node2D = $Actors
@onready var spawner: Spawner = $Actors/Spawner
@onready var caravan: Caravan = $Actors/Caravan
@onready var foreground: CanvasItem = $Foreground
@onready var effects: Node2D = $Effects
@onready var camera: GameCamera = $Camera
@onready var hud: Hud = $HUD


func _ready() -> void:
	level = Levels.get_level(level_override if level_override >= 0 else GameState.current_level)
	background.night = level.get("time", "night") == "night"
	actors.modulate = background.actor_tint()
	caravan.set_lantern(background.night)
	foreground.modulate = background.actor_tint() * Color(0.55, 0.5, 0.6)
	caravan.forward_speed = level.scroll_speed * speed_ramp.x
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
	var progress: float = 1.0 - time_left / level.duration
	caravan.forward_speed = level.scroll_speed * lerpf(speed_ramp.x, speed_ramp.y, progress)
	background.set_progress(progress)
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
	if survived:
		hud.show_arrival(level.arrival)
		await get_tree().create_timer(2.2).timeout
	else:
		caravan.stop()
		await get_tree().create_timer(1.0).timeout
	finished.emit(score, survived)


func _on_caravan_collected(kind: StringName, at: Vector2) -> void:
	var points := ScoreRules.points_for(kind)
	score += points
	hud.show_score(score)
	if popup_scene:
		var popup := popup_scene.instantiate() as ScorePopup
		popup.position = at + Vector2(0, -150)
		popup.setup("+%d" % points, POPUP_COLORS.get(kind, Color.WHITE))
		effects.add_child(popup)


func _on_caravan_hit(hearts_left: int) -> void:
	hud.show_hearts(hearts_left)
	hud.flash_hurt()
	camera.shake(26.0, 0.45)


func _on_caravan_destroyed() -> void:
	_end(false)


func _on_hud_pause_pressed() -> void:
	pause()


func _on_hud_resume_pressed() -> void:
	resume()


func _on_hud_menu_pressed() -> void:
	GameState.go_to(GameState.SCENE_MENU)
