@tool
class_name MenuText
extends RefCounted
## Menülerde görünen metinler tek yerde.


static func level_button(index: int, city: String, best: int, unlocked: bool) -> String:
	if not unlocked:
		return "%d. %s  ·  kilitli" % [index + 1, city]
	return "%d. %s  ·  %d/3 yıldız" % [index + 1, city, best]


## Bölüm Sonu satırları: başlık, puan, yıldız ve varsa "Yeni rekor!".
static func result_lines(result: Dictionary) -> PackedStringArray:
	var lines := PackedStringArray()
	if result.survived:
		lines.append(Levels.get_level(result.level).arrival)
	else:
		lines.append("Kervan yolda kaldı. Tevekkül et, yeniden dene.")
	lines.append("Puan: %d" % result.score)
	lines.append("Yıldız: %d/3" % result.stars)
	if result.new_best:
		lines.append("Yeni rekor!")
	return lines
