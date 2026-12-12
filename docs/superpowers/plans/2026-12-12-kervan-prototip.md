# Yıldızların Kervanı: Prototip ve Bölüm Akışı Uygulama Planı

> **Durum (2026-12-12):** Bu plan uygulandı. Sahneler editörde görünen `.tscn` dosyaları olarak kuruldu, sprite'lar Nano Banana 3 ile üretildi (`tools/generate_sprites.py`). Kullanıcı tercihi: istenmedikçe yeni test yazılmaz.

**Goal:** Tasarımın 1–3. adımları: dikey ekran kurulumu, gri kutularla oynanabilir sonsuz akış prototipi (hareket, spawn, çarpışma, skor, can) ve Ana Menü → Oyun → Bölüm Sonu → Ayarlar akışı, yerel yıldız kaydıyla.

**Architecture:** Oyun kuralları (bölüm verisi, puan/yıldız, yönlendirme, spawn tablosu, can, kayıt) node olmayan, `@tool` işaretli `RefCounted` sınıflarda durur; böylece editör içinde çalışan godot-ai test koşucusu bunları test edebilir. Node script'leri (kervan, eşya, spawner, oyun, HUD, menüler) bu sınıfları çağıran ince katmandır ve oyunu çalıştırıp gözle doğrulanır. Dünya kaymaz: kervan altta sabit y'de durur, eşyalar yukarıdan aşağı `scroll_speed` ile iner.

**Tech Stack:** Godot 4.8 (Godot_mono.app, GDScript; C# kullanılmıyor), godot-ai eklentisinin test koşucusu (`McpTestSuite`, `res://tests/`), git.

**Spec:** `docs/superpowers/specs/2026-12-12-yildizlarin-kervani-design.md`

## Global Constraints

- Godot 4.8, yalnızca GDScript.
- Referans çözünürlük 1080x1920, dikey (portrait).
- Tek dokunuş/kaydırma kontrolü (masaüstü testi için klavye `move_left`/`move_right` ve fareyle dokunma emülasyonu da çalışır).
- 5 bölüm, her biri 90 saniye; zorluk bölüm başına hız ve engel sıklığıyla artar.
- Toplanabilirler: su, hurma, yıldız. Engeller: kum fırtınası, yılan, haydut kampı.
- Bölüm sonunda 0–3 yıldız; kayıt bölüm başına en yüksek yıldız, yerel dosya (`user://save.cfg`).
- Sahneler: Ana Menü, Oyun, Bölüm Sonu, Ayarlar.
- Bu planda sprite, ses dosyası, partikül, Android export yok (sonraki planlar). Görseller düz renkli `ColorRect`.
- Kullanıcıya görünen metinler Türkçe; kod adları İngilizce.
- Anti-hedef: kutsal figür çizimi yok, içerik İslami hassasiyetle çelişmez.

## Review Focus

1. **HUD düğmesine dokunmak kervanı oynatmamalı:** Duraklat düğmesine basınca kervan o x'e kaymaz. Dokunma girişi `_unhandled_input` ile alınır; HUD'daki düğme olmayan Control'lerin `mouse_filter` değeri `IGNORE` olur (Task 5 elle kontrol adımı).
2. **Uygulama arka plana gidince (telefon çağrısı, ana ekran) oyun durur:** süre akmaz, geri gelince duraklatma ekranı görünür. `NOTIFICATION_APPLICATION_FOCUS_OUT` ve Android geri tuşu (`NOTIFICATION_WM_GO_BACK_REQUEST`) duraklatır (Task 5).
3. **Bozuk ya da eksik kayıt dosyası:** çökmeden tüm bölümler 0 yıldız, yalnız 1. bölüm açık (Task 3 testi `test_corrupt_file_gives_defaults`).
4. **Farklı en-boy oranları (20:9 telefon, tablet):** `aspect="expand"` ile görünür genişlik 1080'den büyük olabilir; kervan sınırı ve spawn x aralığı sabit 1080'i değil `get_viewport_rect().size.x`'i kullanır (Task 2 testi `test_step_clamps_to_bounds`, Task 4 `Spawner.spawn_one` x aralığı).
5. **Aynı anda iki engele çarpma / düşük skorla tekrar oynama:** 1 saniyelik dokunulmazlık süresinde ikinci darbe can düşürmez; daha düşük yıldızla bitirmek rekoru silmez (Task 2 `test_second_hit_during_invuln_ignored`, Task 3 `test_lower_result_keeps_best`).

## Testlerin çalıştırılması

godot-ai test koşucusu editör içinde çalışır: Godot editörü bu projeyle açık ve godot-ai eklentisi bağlı olmalı. Test dosyaları `res://tests/` altında, `@tool` ve `extends McpTestSuite`, `suite_name()` döndürür, metotları `test_` ile başlar; `assert_eq`, `assert_true`, `assert_false`, `assert_gt` kullanılır. Çalıştırma: `mcp__godot-ai__test_run` aracı, suite filtresi olarak `suite_name()` değeri. Editörde non-tool script'ler örneklenemediği için test edilen her sınıf `@tool` olmalı.

Oyun doğrulaması: `mcp__godot-ai__project_run` ile sahneyi çalıştır, `mcp__godot-ai__logs_read` ile hata/uyarı olmadığını gör, `mcp__godot-ai__editor_screenshot` veya `game_manage` ile ekran görüntüsü al.

---

### Task 1: Proje kurulumu ve git

**Files:**
- Modify: `project.godot`
- Modify: `.gitignore`
- Create: `tests/test_project_settings.gd`

**Interfaces:**
- Produces: dikey 1080x1920 proje ayarları; `res://tests/` klasörü; git deposu.

- [ ] **Step 1: git deposunu başlat**

```bash
cd "/Users/emrah/Godot Projects/kervan" && git init && printf '.idea/\n.DS_Store\n' >> .gitignore && git add -A && git commit -m "Mevcut proje: ilk kayıt"
```

- [ ] **Step 2: Başarısız testi yaz** `tests/test_project_settings.gd`, `suite_name()` = `"project_settings"`:

```gdscript
func test_portrait_reference_resolution() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_width"), 1080)
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_height"), 1920)
	assert_eq(ProjectSettings.get_setting("display/window/handheld/orientation"), 1)  # portrait

func test_touch_and_back_button() -> void:
	assert_true(ProjectSettings.get_setting("input_devices/pointing/emulate_touch_from_mouse"))
	assert_false(ProjectSettings.get_setting("application/config/quit_on_go_back"))

func test_mobile_renderer() -> void:
	assert_eq(ProjectSettings.get_setting("rendering/renderer/rendering_method"), "mobile")
```

- [ ] **Step 3: Çalıştır, başarısız olduğunu gör.** `test_run` filtre `project_settings` → 3 FAIL.

- [ ] **Step 4: `project.godot` ayarları** (editörün Proje Ayarları'ndan ya da `mcp__godot-ai__project_manage` ile; dosyayı elle düzenlerken editör kapalı olmalı):
  - `application/config/name` = `"Yıldızların Kervanı"`, `application/config/quit_on_go_back` = `false`, `config/features` içinde `"Forward Plus"` → `"Mobile"`
  - `display/window/size/viewport_width` = 1080, `viewport_height` = 1920, `window_width_override` = 540, `window_height_override` = 960 (masaüstü pencere yarım boy), `display/window/handheld/orientation` = 1
  - `stretch/mode="canvas_items"`, `stretch/aspect="expand"` aynen kalır
  - `input_devices/pointing/emulate_touch_from_mouse` = true
  - `rendering/renderer/rendering_method` = `"mobile"`
  - `scenes/day1.tscn` ve `scripts/day1.gd`, `fps-label.gd` dokunulmadan kalır (öğrenme alıştırması).

- [ ] **Step 5: Testi çalıştır** → 3 PASS. Editörü yeniden başlatmak gerekebilir (renderer değişimi).

- [ ] **Step 6: Commit**

```bash
git add project.godot .gitignore tests/ && git commit -m "Dikey 1080x1920 mobil proje ayarları"
```

---

### Task 2: Oyun kuralları (bölüm verisi, puan, yönlendirme, spawn, can)

**Files:**
- Create: `scripts/core/levels.gd`, `scripts/core/score_rules.gd`, `scripts/core/steering.gd`, `scripts/core/spawn_table.gd`, `scripts/core/health.gd`
- Test: `tests/test_rules.gd` (`suite_name()` = `"rules"`)

Hepsi `@tool`, `extends RefCounted`, `class_name` ile.

**Interfaces:**
- Produces:
  - `Levels.COUNT: int = 5`; `static func get_level(index: int) -> Dictionary` anahtarlar: `city: String`, `duration: float`, `scroll_speed: float`, `spawn_interval: float`, `obstacle_ratio: float`, `thresholds: Array` (3 artan int). Aralık dışı indeks `clampi` ile sıkıştırılır ve `push_warning` verir.
  - `ScoreRules.points_for(kind: StringName) -> int`; `ScoreRules.stars_for(score: int, thresholds: Array, survived: bool) -> int`
  - `Steering.step(current_x: float, target_x: float, max_speed: float, delta: float, min_x: float, max_x: float) -> float`
  - `SpawnTable.COLLECTIBLES: Array[StringName] = [&"water", &"date", &"star"]`, `SpawnTable.OBSTACLES: Array[StringName] = [&"sandstorm", &"snake", &"bandit"]`; `static func pick(rng: RandomNumberGenerator, obstacle_ratio: float) -> StringName`; `static func is_obstacle(kind: StringName) -> bool`
  - `Health`: `const MAX_HEARTS := 3`, `const INVULN_TIME := 1.0`, `var hearts: int`, `func take_hit() -> bool` (can düştüyse true), `func tick(delta: float) -> void`, `func is_dead() -> bool`, `func is_invulnerable() -> bool`

Bölüm değerleri (denge başlangıcı; sonra ayarlanabilir):

| index | city | duration | scroll_speed | spawn_interval | obstacle_ratio | thresholds |
|---|---|---|---|---|---|---|
| 0 | Şam | 90 | 500 | 0.90 | 0.25 | [250, 450, 650] |
| 1 | Bağdat | 90 | 580 | 0.80 | 0.30 | [300, 520, 740] |
| 2 | Buhara | 90 | 660 | 0.70 | 0.35 | [350, 600, 850] |
| 3 | Semerkant | 90 | 740 | 0.62 | 0.40 | [400, 680, 950] |
| 4 | Mekke yolu | 90 | 820 | 0.55 | 0.45 | [450, 760, 1050] |

Puanlar: water 10, date 10, star 25, engeller 0. Toplanabilir ağırlıkları: water 0.45, date 0.40, star 0.15; engeller eşit.

- [ ] **Step 1: Başarısız testleri yaz** `tests/test_rules.gd`:

```gdscript
func test_five_levels_get_harder() -> void:
	assert_eq(Levels.COUNT, 5)
	assert_eq(Levels.get_level(0).city, "Şam")
	assert_eq(Levels.get_level(4).city, "Mekke yolu")
	for i in range(1, Levels.COUNT):
		assert_gt(Levels.get_level(i).scroll_speed, Levels.get_level(i - 1).scroll_speed)
		assert_gt(Levels.get_level(i).obstacle_ratio, Levels.get_level(i - 1).obstacle_ratio)
		assert_eq(Levels.get_level(i).duration, 90.0)

func test_level_index_out_of_range_clamps() -> void:
	assert_eq(Levels.get_level(99).city, "Mekke yolu")
	assert_eq(Levels.get_level(-1).city, "Şam")

func test_points() -> void:
	assert_eq(ScoreRules.points_for(&"water"), 10)
	assert_eq(ScoreRules.points_for(&"star"), 25)
	assert_eq(ScoreRules.points_for(&"snake"), 0)

func test_stars_for() -> void:
	var t := [250, 450, 650]
	assert_eq(ScoreRules.stars_for(0, t, true), 0)
	assert_eq(ScoreRules.stars_for(250, t, true), 1)
	assert_eq(ScoreRules.stars_for(649, t, true), 2)
	assert_eq(ScoreRules.stars_for(9999, t, true), 3)
	assert_eq(ScoreRules.stars_for(9999, t, false), 0)

func test_step_moves_toward_target_limited_by_speed() -> void:
	assert_eq(Steering.step(500.0, 900.0, 1000.0, 0.1, 0.0, 2000.0), 600.0)
	assert_eq(Steering.step(500.0, 550.0, 1000.0, 0.1, 0.0, 2000.0), 550.0)  # aşmaz
	assert_eq(Steering.step(500.0, 100.0, 1000.0, 0.1, 0.0, 2000.0), 400.0)

func test_step_clamps_to_bounds() -> void:
	assert_eq(Steering.step(150.0, -500.0, 10000.0, 1.0, 80.0, 1000.0), 80.0)
	assert_eq(Steering.step(900.0, 5000.0, 10000.0, 1.0, 80.0, 1000.0), 1000.0)

func test_pick_respects_obstacle_ratio() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var obstacles := 0
	for i in 2000:
		if SpawnTable.is_obstacle(SpawnTable.pick(rng, 0.3)):
			obstacles += 1
	assert_true(obstacles > 520 and obstacles < 680, "~%%30 bekleniyor, gelen %d" % obstacles)
	assert_false(SpawnTable.is_obstacle(SpawnTable.pick(rng, 0.0)))
	assert_true(SpawnTable.is_obstacle(SpawnTable.pick(rng, 1.0)))

func test_health_hit_and_death() -> void:
	var h := Health.new()
	assert_eq(h.hearts, 3)
	assert_true(h.take_hit())
	assert_eq(h.hearts, 2)
	h.tick(1.1); assert_true(h.take_hit())
	h.tick(1.1); assert_true(h.take_hit())
	assert_true(h.is_dead())

func test_second_hit_during_invuln_ignored() -> void:
	var h := Health.new()
	h.take_hit()
	assert_false(h.take_hit())
	h.tick(0.5)
	assert_false(h.take_hit())
	assert_eq(h.hearts, 2)
```

- [ ] **Step 2: Çalıştır** `test_run` filtre `rules` → FAIL (sınıflar yok / parse hatası).

- [ ] **Step 3: Beş sınıfı yaz.** `Steering.step`: `clampf(move_toward(current_x, target_x, max_speed * delta), min_x, max_x)`. `SpawnTable.pick`: önce `rng.randf() < obstacle_ratio` ile engel mi karar ver, sonra ağırlıklı seçim (`rng.rand_weighted(PackedFloat32Array)`). `Health.take_hit`: dokunulmazsa ya da ölüyse false; değilse can −1, `_invuln_left = INVULN_TIME`.

- [ ] **Step 4: Çalıştır** → hepsi PASS.

- [ ] **Step 5: Commit** `git add scripts/core tests/test_rules.gd && git commit -m "Oyun kuralları: bölümler, puan, yönlendirme, spawn, can"`

---

### Task 3: Kayıt ve oyun durumu

**Files:**
- Create: `scripts/core/save_store.gd` (`@tool`, `class_name SaveStore extends RefCounted`)
- Create: `scripts/core/progress.gd` (`@tool`, `class_name Progress extends RefCounted`)
- Create: `scripts/autoload/game_state.gd` (`extends Node`, autoload adı `GameState`)
- Modify: `project.godot` (autoload kaydı)
- Test: `tests/test_save.gd` (`suite_name()` = `"save"`)

**Interfaces:**
- Consumes: `Levels`, `ScoreRules` (Task 2)
- Produces:
  - `SaveStore.new(path: String = "user://save.cfg")`; `func best_stars(level: int) -> int`; `func record(level: int, stars: int) -> bool` (yeni rekorsa true ve dosyaya yazar); `func get_setting(key: String, default_value: Variant) -> Variant`; `func set_setting(key: String, value: Variant) -> void` (dosyaya yazar). `ConfigFile`, bölümler `"levels"` (anahtar `"level_%d"`) ve `"settings"`. Yükleme hatası (eksik/bozuk) boş veriyle devam eder, çökmez.
  - `Progress.new(store: SaveStore)`; `var store: SaveStore`; `func is_unlocked(level: int) -> bool` (0 her zaman açık; diğerleri önceki bölümde ≥1 yıldız); `func make_result(level: int, score: int, survived: bool) -> Dictionary` anahtarlar `level, city, score, stars, survived, new_best` ve kaydı günceller.
  - `GameState` (autoload): sabitler `SCENE_MENU := "res://scenes/ui/main_menu.tscn"`, `SCENE_GAME := "res://scenes/game/game.tscn"`, `SCENE_LEVEL_END := "res://scenes/ui/level_end.tscn"`, `SCENE_SETTINGS := "res://scenes/ui/settings.tscn"`; `var progress: Progress`; `var current_level: int = 0`; `var last_result: Dictionary = {}`; `func start_level(level: int) -> void`; `func finish_level(score: int, survived: bool) -> void` (`progress.make_result` → `last_result`, sonra Bölüm Sonu'na geçer); `func go_to(scene_path: String) -> void`; `func apply_volume(bus_name: String, linear: float) -> void`. `_ready` kayıtlı `music_volume`/`sfx_volume` (varsayılan 0.8) değerlerini uygular; bus yoksa sessizce geçer.

- [ ] **Step 1: Başarısız testleri yaz** `tests/test_save.gd`. Her test `setup()`'ta `"user://test_save.cfg"` dosyasını siler ve `SaveStore.new("user://test_save.cfg")` kullanır:

```gdscript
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
	assert_eq(r.stars, 2); assert_eq(r.city, "Şam"); assert_true(r.new_best)
	var r2 := p.make_result(0, 100, false)
	assert_eq(r2.stars, 0); assert_false(r2.new_best)
	assert_eq(store.best_stars(0), 2)
```

- [ ] **Step 2: Çalıştır** `save` → FAIL.
- [ ] **Step 3: `SaveStore` ve `Progress`'i yaz.**
- [ ] **Step 4: Çalıştır** `save` → PASS.
- [ ] **Step 5: `GameState` script'ini yaz ve autoload olarak kaydet** (`mcp__godot-ai__autoload_manage` ya da Proje Ayarları > Autoload). `start_level`/`finish_level` sahne geçişini `get_tree().change_scene_to_file` ile yapar. Sahneler henüz yok; bu adımın doğrulaması: projeyi çalıştırınca `logs_read`'de parse hatası yok.
- [ ] **Step 6: Commit** `git add scripts tests project.godot && git commit -m "Yerel kayıt, bölüm kilidi ve GameState"`

---

### Task 4: Oyun varlıkları: eşya, kervan, spawner

**Files:**
- Create: `scenes/game/item.tscn` + `scripts/game/item.gd`
- Create: `scenes/game/caravan.tscn` + `scripts/game/caravan.gd`
- Create: `scripts/game/spawner.gd`

**Interfaces:**
- Consumes: `SpawnTable`, `Steering`, `Health` (Task 2)
- Produces:
  - `class_name Item extends Area2D`: `var kind: StringName`; `var speed: float`; `func setup(p_kind: StringName, p_speed: float) -> void`; `func collect() -> void` (şimdilik `queue_free`, partikül sonraki planda). Sahne: kök Area2D, çocuk `Body` (ColorRect 120x120, merkezde), `CollisionShape2D` (RectangleShape2D 100x100). `collision_layer = 2`, `collision_mask = 0`. Renk `kind`'a göre: water `#4A90D9`, date `#8B5A2B`, star `#F2C94C`, sandstorm `#C2A878`, snake `#3E7D3E`, bandit `#7A1F1F`. `_physics_process`: `position.y += speed * delta`; `position.y > get_viewport_rect().size.y + 100` ise `queue_free`.
  - `class_name Caravan extends Area2D`: `signal collected(kind: StringName)`; `signal hit(hearts_left: int)`; `signal destroyed`; `@export var max_speed := 2400.0`; `var health := Health.new()`; `var target_x: float`. Sahne: ColorRect 160x200 `#888888` merkezde, CollisionShape2D 140x180. `collision_layer = 1`, `collision_mask = 2`. Girdi `_unhandled_input`: `InputEventScreenTouch` (pressed) ve `InputEventScreenDrag` → `target_x = event.position.x`. Klavye: `Input.get_axis("move_left", "move_right")` sıfır değilse `target_x = position.x + axis * max_speed * delta`. `_physics_process`: `health.tick(delta)`, `position.x = Steering.step(position.x, target_x, max_speed, delta, 80.0, get_viewport_rect().size.x - 80.0)`; dokunulmazken `modulate.a` 0.5. `area_entered(area)`: `area is Item` ise engelse `health.take_hit()` true döndüğünde `hit.emit(health.hearts)` ve ölüyse `destroyed.emit()`; toplanabilirse `collected.emit(area.kind)`; her durumda `area.collect()`.
  - `class_name Spawner extends Node2D`: `@export var item_scene: PackedScene`; `func configure(level: Dictionary, rng_seed: int = -1) -> void`; `func spawn_one() -> Item` (x `rng.randf_range(80, viewport_width - 80)`, y = -100, kendi çocuğu olarak ekler); `func stop() -> void`. `_process` biriktiriciyle her `spawn_interval` saniyede `spawn_one()`.

- [ ] **Step 1: `Item` sahnesi ve script'i.**
- [ ] **Step 2: `Caravan` sahnesi ve script'i.**
- [ ] **Step 3: `Spawner` script'i.**
- [ ] **Step 4: Geçici doğrulama sahnesi** `scenes/game/_sandbox.tscn` (commit edilmez): Node2D kök, Caravan (x=540, y=1600), Spawner (`item_scene` = item.tscn, `_ready`'de `configure(Levels.get_level(0))`). `project_run` ile çalıştır. Beklenen: renkli kutular yukarıdan iner, fareyle sürükleyince ya da ok tuşlarıyla kervan kayar, kenarlardan taşmaz, engele çarpınca yarı saydam olur; `logs_read` hatasız. Sonra sandbox'ı sil.
- [ ] **Step 5: Commit** `git add scenes/game scripts/game && git commit -m "Kervan, eşya ve spawner (gri kutular)"`

---

### Task 5: Oyun sahnesi ve HUD

**Files:**
- Create: `scenes/game/game.tscn` + `scripts/game/game.gd`
- Create: `scenes/game/hud.tscn` + `scripts/game/hud.gd`

**Interfaces:**
- Consumes: `Caravan`, `Spawner`, `Item` (Task 4); `Levels`, `ScoreRules` (Task 2); `GameState.current_level`, `GameState.finish_level`, `GameState.go_to`, `GameState.SCENE_MENU` (Task 3)
- Produces:
  - `class_name Hud extends CanvasLayer` (`process_mode = PROCESS_MODE_ALWAYS`): `signal pause_pressed`; `signal resume_pressed`; `signal menu_pressed`; `func show_score(score: int) -> void` ("Puan: %d"); `func show_hearts(hearts: int) -> void` ("Can: %d"); `func show_time(left: float, total: float) -> void` (üstte ProgressBar); `func show_city(city: String) -> void`; `func set_paused(paused: bool) -> void` (yarı saydam katman + "Devam" ve "Menü" düğmeleri). Sağ üstte "II" duraklat düğmesi (en az 120x120 dokunma alanı). Düğme olmayan tüm Control'ler `mouse_filter = MOUSE_FILTER_IGNORE`.
  - `class_name Game extends Node2D`: `signal finished(score: int, survived: bool)`; `var score := 0`; `var time_left: float`; `func pause() -> void`; `func resume() -> void`. Sahne: `Background` (ColorRect tam ekran, `#1B1F3B`, `mouse_filter` IGNORE), `Spawner`, `Caravan` (y = viewport yüksekliği − 320, x ortada), `Hud`.

- [ ] **Step 1: HUD sahnesi ve script'i.**
- [ ] **Step 2: Game sahnesi ve script'i.** `_ready`: `GameState.current_level` ile bölümü al, spawner'ı yapılandır, `time_left = level.duration`, sinyalleri bağla, `finished`'ı `GameState.finish_level`'a bağla. `_process`: süreyi azalt, HUD'u güncelle, 0'a inince `_end(true)`. `collected` → `score += ScoreRules.points_for(kind)`. `destroyed` → `_end(false)`. `_end` yalnızca bir kez çalışır (bayrak), spawner'ı durdurur, `finished` yayar. `_notification`: `NOTIFICATION_APPLICATION_FOCUS_OUT` ve `NOTIFICATION_WM_GO_BACK_REQUEST` → `pause()`. `pause()` `get_tree().paused = true` ve `hud.set_paused(true)`; `menu_pressed` → `get_tree().paused = false` sonra `GameState.go_to(GameState.SCENE_MENU)`.
- [ ] **Step 3: Oyunu çalıştır** (`project_run`, sahne `game.tscn`). Beklenen: puan toplanınca artar, engelde can düşer, süre çubuğu azalır, `logs_read` hatasız. Bölüm Sonu sahnesi henüz yok, bitişte sahne yükleme hatası beklenir; sonraki task'ta düzelir.
- [ ] **Step 4: Review Focus elle kontrolleri:** (a) "II"ye tıklamak kervanı sağ üste kaydırmaz; (b) duraklatınca süre çubuğu durur, "Devam" sürdürür; (c) pencere odağını kaybedince (başka uygulamaya geç) oyun duraklar; (d) pencereyi geniş yapınca (yatay sürükleyip genişlet) kervan ve eşyalar yeni genişliğin içinde kalır.
- [ ] **Step 5: Commit** `git add scenes/game scripts/game && git commit -m "Oyun sahnesi, HUD, süre, skor ve duraklatma"`

---

### Task 6: Menüler, Bölüm Sonu, Ayarlar ve ses bus'ları

**Files:**
- Create: `scenes/ui/main_menu.tscn` + `scripts/ui/main_menu.gd`
- Create: `scenes/ui/level_end.tscn` + `scripts/ui/level_end.gd`
- Create: `scenes/ui/settings.tscn` + `scripts/ui/settings.gd`
- Create: `scripts/core/menu_text.gd` (`@tool`, `class_name MenuText extends RefCounted`)
- Create: `default_bus_layout.tres` (bus'lar: Master, `Music`, `SFX`; ikisi de Master'a gider)
- Modify: `project.godot` (`run/main_scene` = main_menu.tscn)
- Test: `tests/test_menu_text.gd` (`suite_name()` = `"menu_text"`)

**Interfaces:**
- Consumes: `GameState` tümü (Task 3), `Levels` (Task 2)
- Produces:
  - `MenuText.level_button(index: int, city: String, best: int, unlocked: bool) -> String`
  - `MenuText.result_lines(result: Dictionary) -> PackedStringArray`

Metinler (sabit kopya):
- Ana Menü başlığı: "Yıldızların Kervanı". Bölüm düğmesi: `"%d. %s  ·  %d/3 yıldız"` (açık), `"%d. %s  ·  kilitli"` (kapalı, düğme `disabled`). Alt düğme: "Ayarlar".
- Bölüm Sonu satırları: şehir adı; `"Puan: %d"`; `"Yıldız: %d/3"`; yeni rekorsa `"Yeni rekor!"`; `survived` false ise `"Kervan yolda kaldı. Tevekkül et, yeniden dene."`, true ise `"%s'a ulaştın!"` (Mekke yolu için `"Mekke yolunu tamamladın!"`). Düğmeler: "Tekrar", "Sonraki" (yalnız `stars >= 1` ve `level < Levels.COUNT - 1` ise görünür), "Menü".
- Ayarlar: "Müzik" ve "Efektler" HSlider (0–1, adım 0.05), "Geri" düğmesi.

- [ ] **Step 1: Başarısız testi yaz** `tests/test_menu_text.gd`:

```gdscript
func test_level_button() -> void:
	assert_eq(MenuText.level_button(0, "Şam", 2, true), "1. Şam  ·  2/3 yıldız")
	assert_eq(MenuText.level_button(3, "Semerkant", 0, false), "4. Semerkant  ·  kilitli")

func test_result_lines_success() -> void:
	var lines := MenuText.result_lines({"level": 0, "city": "Şam", "score": 460, "stars": 2, "survived": true, "new_best": true})
	assert_eq(lines, PackedStringArray(["Şam'a ulaştın!", "Puan: 460", "Yıldız: 2/3", "Yeni rekor!"]))

func test_result_lines_failure() -> void:
	var lines := MenuText.result_lines({"level": 4, "city": "Mekke yolu", "score": 120, "stars": 0, "survived": false, "new_best": false})
	assert_eq(lines, PackedStringArray(["Kervan yolda kaldı. Tevekkül et, yeniden dene.", "Puan: 120", "Yıldız: 0/3"]))

func test_result_lines_last_level() -> void:
	var lines := MenuText.result_lines({"level": 4, "city": "Mekke yolu", "score": 900, "stars": 2, "survived": true, "new_best": false})
	assert_eq(lines[0], "Mekke yolunu tamamladın!")
```

- [ ] **Step 2: Çalıştır** `menu_text` → FAIL.
- [ ] **Step 3: `MenuText`'i yaz.** Not: Türkçe ek uyumu ("Şam'a", "Bağdat'a", "Buhara'ya", "Semerkant'a") için `Levels.get_level` sözlüğüne `arrival: String` anahtarı ekle (`"Şam'a ulaştın!"`, `"Bağdat'a ulaştın!"`, `"Buhara'ya ulaştın!"`, `"Semerkant'a ulaştın!"`, `"Mekke yolunu tamamladın!"`) ve `result_lines` bunu `result.level` üzerinden okusun; Task 2 testlerinin hâlâ geçtiğini kontrol et.
- [ ] **Step 4: Çalıştır** `menu_text` ve `rules` → PASS.
- [ ] **Step 5: Bus düzeni ve üç sahne.** Tüm sahneler dikey `VBoxContainer` ile ortalanır, düğmeler en az 600x140, yazı boyutu en az 48. Ana Menü düğmeleri `GameState.start_level(i)`; Ayarlar `GameState.go_to(SCENE_SETTINGS)`. Ayarlar slider'ları `GameState.apply_volume("Music"/"SFX", v)` ve `progress.store.set_setting("music_volume"/"sfx_volume", v)`. Bölüm Sonu `GameState.last_result`'ı okur; boşsa (doğrudan açıldıysa) Ana Menü'ye döner. Ana Menü'de Android geri tuşu `get_tree().quit()`, diğer menülerde Ana Menü'ye döner.
- [ ] **Step 6: Uçtan uca elle test** (`project_run`, ana sahne): Menü → Şam'ı oyna → bitir (ya da ölüp kaybet) → Bölüm Sonu doğru satırları gösteriyor → "Sonraki" yalnız ≥1 yıldızda görünüyor → menüde Bağdat kilidi açılmış → oyunu kapatıp aç, yıldızlar duruyor → Ayarlar'da slider'lar kayıtlı değeri gösteriyor. `logs_read` hatasız.
- [ ] **Step 7: Commit** `git add -A && git commit -m "Ana menü, bölüm sonu, ayarlar ve bölüm akışı"`

---

## Sonraki planlar (bu planın kapsamı dışında)

Tasarım sıralamasının 4–7. adımları, her biri ayrı plan: Nano Banana sprite listesi ve entegrasyonu (`ColorRect`'lerin `Sprite2D` ile değişmesi), ses ve müzik (`Music`/`SFX` bus'ları hazır), partikül ve cila (`Item.collect()` kıvılcım için bağlantı noktası), Android export ve cihazda test.
