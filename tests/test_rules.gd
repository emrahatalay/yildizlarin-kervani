@tool
extends McpTestSuite


func suite_name() -> String:
	return "rules"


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
	assert_eq(Steering.step(500.0, 550.0, 1000.0, 0.1, 0.0, 2000.0), 550.0)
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
	h.tick(1.1)
	assert_true(h.take_hit())
	h.tick(1.1)
	assert_true(h.take_hit())
	assert_true(h.is_dead())


func test_second_hit_during_invuln_ignored() -> void:
	var h := Health.new()
	h.take_hit()
	assert_false(h.take_hit())
	h.tick(0.5)
	assert_false(h.take_hit())
	assert_eq(h.hearts, 2)
