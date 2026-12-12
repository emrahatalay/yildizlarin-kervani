extends Control
## Bölüm Sonu: sonucu, yıldızları ve düğmeleri gösterir. Veriyi GameState.last_result'tan okur.

const DIM := Color(0.25, 0.25, 0.35, 0.8)

## Kervan şehre ulaşınca çalan ses.
@export var success_sound: AudioStream
## Kervan yolda kalınca çalan ses.
@export var fail_sound: AudioStream


func _ready() -> void:
	var result := GameState.last_result
	if result.is_empty():
		# Sahne doğrudan açıldıysa (F6) gösterecek sonuç yok.
		GameState.go_to(GameState.SCENE_MENU)
		return
	Audio.play_menu_music()
	$ResultSound.stream = success_sound if result.survived else fail_sound
	$ResultSound.play()
	var lines := MenuText.result_lines(result)
	%TitleLabel.text = lines[0]
	%ScoreLabel.text = lines[1]
	%StarsLabel.text = lines[2]
	%RecordLabel.visible = lines.size() > 3
	%NextButton.visible = result.stars >= 1 and result.level < Levels.COUNT - 1
	_animate_in(result.stars)


## Panel yaylanarak açılır, kazanılan yıldızlar tek tek "çın" sesiyle patlar.
func _animate_in(earned: int) -> void:
	var panel: Control = %Panel
	panel.pivot_offset = panel.size / 2.0
	panel.scale = Vector2(0.85, 0.85)
	panel.modulate.a = 0.0
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(panel, "scale", Vector2.ONE, 0.45)
	t.tween_property(panel, "modulate:a", 1.0, 0.25)
	var stars := %Stars.get_children()
	for star: TextureRect in stars:
		star.modulate = DIM
		star.scale = Vector2.ONE
	%RecordLabel.scale = Vector2.ZERO
	await t.finished
	for i in earned:
		var star := stars[i] as TextureRect
		star.modulate = Color.WHITE
		star.scale = Vector2.ZERO
		var pop := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		pop.tween_property(star, "scale", Vector2(1.25, 1.25), 0.2)
		pop.tween_property(star, "scale", Vector2.ONE, 0.15)
		$StarSound.pitch_scale = 1.0 + 0.12 * i
		$StarSound.play()
		await get_tree().create_timer(0.3).timeout
	if %RecordLabel.visible:
		create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT) \
			.tween_property(%RecordLabel, "scale", Vector2.ONE, 0.6)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		GameState.go_to_map()


func _on_retry_pressed() -> void:
	GameState.start_level(GameState.current_level)


func _on_next_pressed() -> void:
	GameState.start_level(GameState.current_level + 1)


func _on_menu_pressed() -> void:
	GameState.go_to_map()
