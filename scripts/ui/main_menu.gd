extends Control
## Ana Menü: bölüm seçimi ve Ayarlar.
## Bölüm düğmelerinin "pressed" sinyali sahnede bağlı; her düğme kendi bölüm numarasını (bind) gönderir.

@onready var level_buttons: Array[Node] = %Levels.get_children()


func _ready() -> void:
	Audio.play_menu_music()
	var progress: Progress = GameState.progress
	for i in level_buttons.size():
		var button := level_buttons[i] as Button
		var unlocked := progress.is_unlocked(i)
		button.text = MenuText.level_button(i, Levels.get_level(i).city, progress.store.best_stars(i), unlocked)
		button.disabled = not unlocked


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().quit()


func _on_level_pressed(level: int) -> void:
	GameState.start_level(level)


func _on_settings_pressed() -> void:
	GameState.go_to(GameState.SCENE_SETTINGS)
