class_name DesertBackground
extends Node2D
## Katmanlı (parallax) çöl arka planı. Her katman bir Parallax2D node'u:
## scroll_scale ne kadar küçükse katman o kadar "uzakta" ve yavaş kayar.
## Kamera ilerledikçe Parallax2D'ler kendiliğinden kayar; bu script yalnızca
## gündüz/gece görünümünü ve ayın/güneşin gökyüzündeki yavaş yolculuğunu yönetir.

## Gece mi? Inspector'dan değiştirince sahnede hemen görürsün.
@export var night := true:
	set(value):
		night = value
		if is_node_ready():
			_apply_time()
## Ay/güneşin bölüm başındaki ve sonundaki ekran konumu: bölüm ilerledikçe aradaki yolu yavaşça kat eder.
@export var celestial_start := Vector2(1500, 250)
@export var celestial_end := Vector2(1180, 150)
## Uzaktaki katmanların gece/gündüz rengi.
@export var night_tint := Color(0.42, 0.47, 0.76)
@export var day_tint := Color(1.0, 0.97, 0.92)
## Oyuncu ve eşyaların gece/gündüz rengi (biraz daha aydınlık, okunur kalsın diye).
@export var night_actor_tint := Color(0.66, 0.7, 0.92)
@export var day_actor_tint := Color(1.0, 1.0, 1.0)

@onready var celestial: Node2D = %Celestial
@onready var lit_layers: Array[CanvasItem] = [%Far, %Mid, %BackPalms, %Ground]


func _ready() -> void:
	_apply_time()
	set_progress(0.0)
	_fit_sky()
	get_viewport().size_changed.connect(_fit_sky)


## Gökyüzü görseli 16:9. Telefonlar daha geniş (ör. 20:9) olabildiği için ekranı tamamen kaplayacak
## kadar büyütülür; fazlası aşağıda kalır ve zemin katmanlarının arkasında gizlenir.
func _fit_sky() -> void:
	var view := get_viewport_rect().size
	for sky: Sprite2D in [%SkyDay, %SkyNight]:
		var tex := sky.texture.get_size()
		sky.scale = Vector2.ONE * maxf(view.x / tex.x, view.y / tex.y)
	%Twinkles.position.x = view.x / 2.0
	%Twinkles.emission_rect_extents.x = view.x / 2.0


## 0 = bölüm başı, 1 = şehre varış.
func set_progress(p: float) -> void:
	celestial.position = celestial_start.lerp(celestial_end, clampf(p, 0.0, 1.0))


## Kervan ve eşyalar bu rengi kullanır (Game ayarlar).
func actor_tint() -> Color:
	return night_actor_tint if night else day_actor_tint


func _apply_time() -> void:
	%SkyNight.visible = night
	%SkyDay.visible = not night
	%Moon.visible = night
	%Sun.visible = not night
	%Twinkles.emitting = night
	%Twinkles.visible = night
	%CelestialGlow.modulate = Color(0.75, 0.82, 1.0, 0.55) if night else Color(1.0, 0.85, 0.45, 0.7)
	%Clouds.modulate = Color(0.55, 0.6, 0.85, 0.6) if night else Color(1, 1, 1, 0.9)
	for layer in lit_layers:
		layer.modulate = night_tint if night else day_tint
