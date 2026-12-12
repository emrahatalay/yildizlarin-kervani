extends Control
## Ana Menü: iki ekranı var. Başlık ekranı (logo + "Yola Çık") ve bölüm seçimi (Yolculuk Haritası).
## Ekranlar arası geçiş ScreenPlayer'daki "show_levels" animasyonuyla yapılır (geri dönüş: tersten oynatma).
## Düğme sinyalleri sahnede (Node > Signals) bağlı; şehir kartlarının "chosen" sinyali burada bağlanır.

@onready var cards: Array[Node] = %Cards.get_children()
@onready var screens: AnimationPlayer = %ScreenPlayer

## Android bazı cihazlarda tek geri basışını iki kez iletir; kısa aralıktaki ikinci olay yok sayılır.
const BACK_DEBOUNCE_MS := 300
var _last_back_ms := -BACK_DEBOUNCE_MS


func _ready() -> void:
	Audio.play_menu_music()
	# Tarayıcıda oyundan çıkmanın anlamı yok: sekme kapatılır. Çıkış butonu yalnız uygulamada görünür.
	if OS.has_feature("web"):
		$TitleScreen/QuitButton.hide()
	var progress: Progress = GameState.progress
	var total := 0
	var next_level := 0
	for i in cards.size():
		var card := cards[i] as CityCard
		var stars := progress.store.best_stars(i)
		var unlocked := progress.is_unlocked(i)
		total += stars
		if unlocked:
			next_level = i
		card.chosen.connect(_on_city_chosen)
	for i in cards.size():
		var unlocked := progress.is_unlocked(i)
		(cards[i] as CityCard).setup(Levels.get_level(i).city, progress.store.best_stars(i), unlocked, i == next_level)
	%StarTotal.text = "%d/%d" % [total, Levels.COUNT * 3]
	if GameState.open_level_select:
		GameState.open_level_select = false
		screens.play(&"show_levels")
		screens.seek(screens.current_animation_length, true)
		_reveal_cards(next_level)
	else:
		screens.play(&"intro")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		var now := Time.get_ticks_msec()
		if now - _last_back_ms < BACK_DEBOUNCE_MS:
			return
		_last_back_ms = now
		if %QuitConfirm.visible:
			_on_stay_pressed()
		elif %Scroll.is_visible_in_tree():
			_on_back_pressed()
		elif not OS.has_feature("web"):
			_on_quit_pressed()


## Kartlar sırayla, yaylanarak belirir; sıradaki şehir görünür alana kaydırılır.
func _reveal_cards(focus_level: int) -> void:
	for i in cards.size():
		var card := cards[i] as Control
		card.modulate.a = 0.0
		card.scale = Vector2(0.7, 0.7)
		var t := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(card, "modulate:a", 1.0, 0.25).set_delay(0.08 * i)
		t.tween_property(card, "scale", Vector2.ONE, 0.45).set_delay(0.08 * i)
	await get_tree().process_frame
	var target := cards[focus_level] as Control
	var scroll: ScrollContainer = %Scroll
	var goal := clampi(int(target.position.x + target.size.x / 2.0 - scroll.size.x / 2.0 + 140), 0, 100000)
	create_tween().tween_property(scroll, "scroll_horizontal", goal, 0.6).set_trans(Tween.TRANS_CUBIC)


func _on_play_pressed() -> void:
	screens.play(&"show_levels")
	var next_level := 0
	for i in cards.size():
		if (cards[i] as CityCard).unlocked:
			next_level = i
	_reveal_cards(next_level)


func _on_back_pressed() -> void:
	screens.play_backwards(&"show_levels")


func _on_city_chosen(level: int) -> void:
	GameState.start_level(level)


func _on_settings_pressed() -> void:
	GameState.go_to(GameState.SCENE_SETTINGS)



## Çıkış onayı: panel yaylanarak açılır; "Kal" ya da geri tuşu kapatır, "Çık" oyunu kapatır.
func _on_quit_pressed() -> void:
	var panel: Control = %Panel
	%QuitConfirm.visible = true
	%QuitConfirm.modulate.a = 0.0
	panel.pivot_offset = panel.size / 2.0
	panel.scale = Vector2(0.8, 0.8)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(%QuitConfirm, "modulate:a", 1.0, 0.2)
	t.tween_property(panel, "scale", Vector2.ONE, 0.35)


func _on_stay_pressed() -> void:
	var t := create_tween()
	t.tween_property(%QuitConfirm, "modulate:a", 0.0, 0.15)
	t.tween_callback(func() -> void: %QuitConfirm.visible = false)


func _on_confirm_quit_pressed() -> void:
	get_tree().quit()
