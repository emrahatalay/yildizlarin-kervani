extends Control
## Ayarlar: müzik ve efekt ses düzeyi. Değerler kayıt dosyasına yazılır, "Music" ve "SFX" ses bus'larına uygulanır
## (bus'lar: Ses paneli / default_bus_layout.tres).


func _ready() -> void:
	Audio.play_menu_music()
	var store: SaveStore = GameState.progress.store
	%MusicSlider.value = store.get_setting("music_volume", 0.8)
	%SfxSlider.value = store.get_setting("sfx_volume", 0.8)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		GameState.go_to(GameState.SCENE_MENU)


func _on_music_slider_value_changed(value: float) -> void:
	GameState.apply_volume("Music", value)
	GameState.progress.store.set_setting("music_volume", value)


func _on_sfx_slider_value_changed(value: float) -> void:
	GameState.apply_volume("SFX", value)
	GameState.progress.store.set_setting("sfx_volume", value)


func _on_back_pressed() -> void:
	GameState.go_to(GameState.SCENE_MENU)
