class_name Hud
extends CanvasLayer
## Oyun sırasında üstte görünen bilgi çubuğu, yol ilerlemesi ve duraklatma ekranı.
## Düğmelerin "pressed" sinyalleri sahnede (Node > Signals) bu script'teki fonksiyonlara bağlı.

signal pause_pressed
signal resume_pressed
signal menu_pressed

var _shown_score := 0


func show_city(city: String) -> void:
	%CityLabel.text = city


func show_score(score: int) -> void:
	%ScoreLabel.text = "Puan: %d" % score
	if score != _shown_score:
		_shown_score = score
		%AnimationPlayer.play(&"score_bump")


func show_hearts(hearts: int) -> void:
	for i in %Hearts.get_child_count():
		var lamp := %Hearts.get_child(i) as CanvasItem
		lamp.modulate = Color.WHITE if i < hearts else Color(0.25, 0.25, 0.35, 0.6)


## Yol çubuğu: kervan simgesi soldan sağa (şehre doğru) ilerler.
func show_time(left: float, total: float) -> void:
	var ratio := 1.0 - left / total
	%Journey.value = ratio * 100.0
	var bar: Control = %Journey
	%JourneyIcon.position.x = bar.position.x + ratio * bar.size.x - %JourneyIcon.size.x / 2.0


func flash_hurt() -> void:
	%AnimationPlayer.play(&"hurt")


func show_arrival(text: String) -> void:
	%ArrivalLabel.text = text
	%AnimationPlayer.play(&"arrival")


func set_paused(paused: bool) -> void:
	%PauseOverlay.visible = paused


func _on_pause_button_pressed() -> void:
	pause_pressed.emit()


func _on_resume_button_pressed() -> void:
	resume_pressed.emit()


func _on_menu_button_pressed() -> void:
	menu_pressed.emit()
