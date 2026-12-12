@tool
class_name Levels
extends RefCounted
## 5 bölümün (şehrin) ayarları. Zorluk bölümden bölüme hız ve engel oranıyla artar.
## Denge değerlerini değiştirmek için yalnızca bu tabloyu düzenlemen yeterli.

const COUNT := 5

const _DATA: Array[Dictionary] = [
	{"city": "Şam", "arrival": "Şam'a ulaştın!", "duration": 90.0, "scroll_speed": 500.0,
		"spawn_interval": 0.90, "obstacle_ratio": 0.25, "thresholds": [250, 450, 650]},
	{"city": "Bağdat", "arrival": "Bağdat'a ulaştın!", "duration": 90.0, "scroll_speed": 580.0,
		"spawn_interval": 0.80, "obstacle_ratio": 0.30, "thresholds": [300, 520, 740]},
	{"city": "Buhara", "arrival": "Buhara'ya ulaştın!", "duration": 90.0, "scroll_speed": 660.0,
		"spawn_interval": 0.70, "obstacle_ratio": 0.35, "thresholds": [350, 600, 850]},
	{"city": "Semerkant", "arrival": "Semerkant'a ulaştın!", "duration": 90.0, "scroll_speed": 740.0,
		"spawn_interval": 0.62, "obstacle_ratio": 0.40, "thresholds": [400, 680, 950]},
	{"city": "Mekke yolu", "arrival": "Mekke yolunu tamamladın!", "duration": 90.0, "scroll_speed": 820.0,
		"spawn_interval": 0.55, "obstacle_ratio": 0.45, "thresholds": [450, 760, 1050]},
]


static func get_level(index: int) -> Dictionary:
	if index < 0 or index >= COUNT:
		push_warning("Levels.get_level: geçersiz bölüm %d, sınıra çekildi" % index)
		index = clampi(index, 0, COUNT - 1)
	return _DATA[index]
