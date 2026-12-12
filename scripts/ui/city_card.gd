class_name CityCard
extends JuicyButton
## Bölüm seçimindeki şehir kartı. Görseli (art) Inspector'dan atanır;
## isim, yıldız ve kilit durumu ana menü tarafından setup() ile doldurulur.

signal chosen(level: int)

const DIM := Color(0.32, 0.32, 0.42)
const STAR_OFF := Color(0.2, 0.2, 0.3, 0.7)

@export var level_index := 0
@export var art: Texture2D:
	set(value):
		art = value
		if is_node_ready():
			%Art.texture = value

var unlocked := true


func _ready() -> void:
	super()
	%Art.texture = art
	%Number.text = str(level_index + 1)
	pressed.connect(_on_pressed)


func setup(city: String, stars: int, is_unlocked: bool, is_next: bool) -> void:
	unlocked = is_unlocked
	%CityName.text = city
	%Art.modulate = Color.WHITE if unlocked else DIM
	%Lock.visible = not unlocked
	%Stars.visible = unlocked
	for i in %Stars.get_child_count():
		(%Stars.get_child(i) as CanvasItem).modulate = Color.WHITE if i < stars else STAR_OFF
	if is_next:
		$Beckon.play(&"beckon")
	else:
		$Beckon.play(&"RESET")


func _on_pressed() -> void:
	if unlocked:
		chosen.emit(level_index)
		return
	# Kilitli: "hayır" der gibi sallan.
	var t := create_tween()
	for angle in [0.06, -0.06, 0.04, -0.03, 0.0]:
		t.tween_property(self, "rotation", angle, 0.06)
