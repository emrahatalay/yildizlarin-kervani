extends Node
## Autoload sahnesi (scenes/audio/audio.tscn), her yerden "Audio" adıyla erişilir.
## Müziği çalar (parçalar arasında yumuşak geçişle) ve oyundaki her düğmeye tıklama sesi ekler.

@export var menu_music: AudioStream
@export var game_music: AudioStream
## Parça değişirken sesin kısılıp açılma süresi (sn).
@export var fade_time := 0.6

@onready var music: AudioStreamPlayer = $Music
@onready var click: AudioStreamPlayer = $Click

var _tween: Tween


func _ready() -> void:
	# Sahneye eklenen her Button'a tıklama sesini otomatik bağla; böylece her menü script'inde tekrar yazmak gerekmez.
	get_tree().node_added.connect(_on_node_added)
	# Açılışta zaten ağaçta olan düğmeler (ilk sahne) için de bağla.
	for button in get_tree().root.find_children("*", "BaseButton", true, false):
		_on_node_added(button)


func play_menu_music() -> void:
	_play(menu_music)


func play_game_music() -> void:
	_play(game_music)


func _play(stream: AudioStream) -> void:
	if stream == null or (music.stream == stream and music.playing):
		return
	if _tween:
		_tween.kill()
	_tween = create_tween()
	if music.playing:
		_tween.tween_property(music, "volume_db", -40.0, fade_time)
	_tween.tween_callback(func() -> void:
		music.stream = stream
		music.play())
	_tween.tween_property(music, "volume_db", 0.0, fade_time)


func _on_node_added(node: Node) -> void:
	if node is BaseButton and not node.pressed.is_connected(click.play):
		node.pressed.connect(click.play)
