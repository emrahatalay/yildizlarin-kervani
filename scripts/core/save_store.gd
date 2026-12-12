@tool
class_name SaveStore
extends RefCounted
## Basit yerel kayıt: bölüm başına en yüksek yıldız ve ayarlar. ConfigFile (INI benzeri) kullanır.
## Dosya eksik ya da bozuksa boş kayıtla devam eder.

var _path: String
var _cfg := ConfigFile.new()


func _init(path: String = "user://save.cfg") -> void:
	_path = path
	if FileAccess.file_exists(_path) and _cfg.load(_path) != OK:
		push_warning("Kayıt dosyası okunamadı, sıfırdan başlanıyor: %s" % _path)
		_cfg = ConfigFile.new()


func best_stars(level: int) -> int:
	return int(_cfg.get_value("levels", "level_%d" % level, 0))


## Yeni rekorsa kaydeder ve true döner.
func record(level: int, stars: int) -> bool:
	if stars <= best_stars(level):
		return false
	_cfg.set_value("levels", "level_%d" % level, stars)
	_save()
	return true


func get_setting(key: String, default_value: Variant) -> Variant:
	return _cfg.get_value("settings", key, default_value)


func set_setting(key: String, value: Variant) -> void:
	_cfg.set_value("settings", key, value)
	_save()


func _save() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_path.get_base_dir()))
	var err := _cfg.save(_path)
	if err != OK:
		push_error("Kayıt yazılamadı (%s): %s" % [_path, error_string(err)])
