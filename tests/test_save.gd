@tool
extends McpTestSuite

const PATH := "user://test_save.cfg"
var store: SaveStore


func suite_name() -> String:
	return "save"


func setup() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://"))
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	store = SaveStore.new(PATH)


func test_defaults_without_file() -> void:
	assert_eq(store.best_stars(0), 0)
	assert_eq(store.get_setting("music_volume", 0.8), 0.8)


func test_record_persists() -> void:
	assert_true(store.record(2, 2))
	assert_eq(SaveStore.new(PATH).best_stars(2), 2)


func test_lower_result_keeps_best() -> void:
	store.record(1, 3)
	assert_false(store.record(1, 1))
	assert_eq(SaveStore.new(PATH).best_stars(1), 3)


func test_corrupt_file_gives_defaults() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	f.store_string("[[[ bu bir kayıt değil")
	f.close()
	var s := SaveStore.new(PATH)
	assert_eq(s.best_stars(0), 0)
	assert_true(s.record(0, 1))


func test_unlocking() -> void:
	var p := Progress.new(store)
	assert_true(p.is_unlocked(0))
	assert_false(p.is_unlocked(1))
	store.record(0, 1)
	assert_true(p.is_unlocked(1))
	assert_false(p.is_unlocked(2))


func test_make_result() -> void:
	var p := Progress.new(store)
	var r := p.make_result(0, 460, true)
	assert_eq(r.stars, 2)
	assert_eq(r.city, "Şam")
	assert_true(r.new_best)
	var r2 := p.make_result(0, 100, false)
	assert_eq(r2.stars, 0)
	assert_false(r2.new_best)
	assert_eq(store.best_stars(0), 2)
