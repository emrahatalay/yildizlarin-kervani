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
	var stars := %Stars.get_children()
	for i in stars.size():
		(stars[i] as TextureRect).modulate = Color.WHITE if i < result.stars else DIM
	%NextButton.visible = result.stars >= 1 and result.level < Levels.COUNT - 1


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		GameState.go_to(GameState.SCENE_MENU)


func _on_retry_pressed() -> void:
	GameState.start_level(GameState.current_level)


func _on_next_pressed() -> void:
	GameState.start_level(GameState.current_level + 1)


func _on_menu_pressed() -> void:
	GameState.go_to(GameState.SCENE_MENU)
