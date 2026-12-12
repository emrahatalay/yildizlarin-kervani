extends CanvasLayer
## Autoload "Transition": sahne değişirken ekranı karartır, ortada bir yıldız döner, sonra açar.
## GameState.go_to() bunu kullanır; doğrudan Transition.change_scene("res://...") de çağrılabilir.

var _busy := false

@onready var player: AnimationPlayer = $AnimationPlayer


func change_scene(path: String) -> void:
	if _busy:
		return
	_busy = true
	player.play(&"cover")
	await player.animation_finished
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	player.play_backwards(&"cover")
	await player.animation_finished
	_busy = false
