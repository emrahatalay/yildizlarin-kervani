class_name ScorePopup
extends Node2D
## "+10" gibi yükselip kaybolan puan yazısı. Hareketi AnimationPlayer'daki "pop" animasyonunda.


func setup(text: String, color: Color) -> void:
	$Label.text = text
	$Label.modulate = color


func _on_animation_player_animation_finished(_name: StringName) -> void:
	queue_free()
