class_name Hud
extends CanvasLayer
## Oyun sırasında üstte görünen bilgi çubuğu ve duraklatma ekranı.
## Düğmelerin "pressed" sinyalleri sahnede (Node > Signals) bu script'teki fonksiyonlara bağlı.

signal pause_pressed
signal resume_pressed
signal menu_pressed


func show_city(city: String) -> void:
	%CityLabel.text = city


func show_score(score: int) -> void:
	%ScoreLabel.text = "Puan: %d" % score


func show_hearts(hearts: int) -> void:
	%HeartsLabel.text = "Can: %d" % hearts


func show_time(left: float, total: float) -> void:
	%TimeBar.max_value = total
	%TimeBar.value = left


func set_paused(paused: bool) -> void:
	%PauseOverlay.visible = paused


func _on_pause_button_pressed() -> void:
	pause_pressed.emit()


func _on_resume_button_pressed() -> void:
	resume_pressed.emit()


func _on_menu_button_pressed() -> void:
	menu_pressed.emit()
