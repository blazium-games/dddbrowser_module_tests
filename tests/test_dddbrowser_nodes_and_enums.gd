extends AutoworkTest


func test_all_12_classes_registered_in_classdb() -> void:
	var expected_classes: Array[String] = [
		"DDDBrowserLevel",
		"DDDBrowserSpawn",
		"DDDBrowserPortal",
		"DDDBrowserVolume",
		"DDDBrowserModel",
		"DDDBrowserTextbox",
		"DDDBrowserPicturebox",
		"DDDBrowserAudio",
		"DDDBrowserFont",
		"DDDBrowserScript",
		"DDDBrowserExporter",
		"DDDBrowserPreviewServer",
	]
	for cls in expected_classes:
		assert_true(ClassDB.class_exists(cls), "%s should be registered in ClassDB" % cls)
		assert_true(ClassDB.can_instantiate(cls), "%s should be instantiable" % cls)


func test_level_properties_enums_and_bounds() -> void:
	assert_eq(DDDBrowserLevel.RATING_GENERAL, 0, "RATING_GENERAL == 0")
	assert_eq(DDDBrowserLevel.RATING_MODERATE, 1, "RATING_MODERATE == 1")
	assert_eq(DDDBrowserLevel.RATING_ADULT, 2, "RATING_ADULT == 2")
	assert_eq(DDDBrowserLevel.GAME_TYPE_NONE, 0, "GAME_TYPE_NONE == 0")
	assert_eq(DDDBrowserLevel.GAME_TYPE_FPS, 1, "GAME_TYPE_FPS == 1")

	var level := DDDBrowserLevel.new()
	add_child_autofree(level)

	assert_eq(level.scene_name, "Exported Scene", "default scene_name")
	assert_eq(level.version, "1.0", "default version")
	assert_eq(level.schema_version, "1.0", "default schema_version")
	assert_eq(level.rating, DDDBrowserLevel.RATING_GENERAL, "default rating")
	assert_eq(level.game_type, DDDBrowserLevel.GAME_TYPE_NONE, "default game_type")
	assert_false(level.export_movement_bounds, "default export_movement_bounds")
	assert_eq(level.bounds_min, Vector3(-100, -100, -100), "default bounds_min")
	assert_eq(level.bounds_max, Vector3(100, 100, 100), "default bounds_max")
	assert_eq(level.autosave_text, "Game Saved", "default autosave_text")

	level.scene_name = "Test Arena"
	level.scene_id = "test_arena"
	level.author = "Blazium QA"
	level.description = "Integration level"
	level.rating = DDDBrowserLevel.RATING_MODERATE
	level.game_type = DDDBrowserLevel.GAME_TYPE_FPS
	level.export_movement_bounds = true
	level.bounds_min = Vector3(-50, -10, -50)
	level.bounds_max = Vector3(50, 40, 50)
	level.world_id = "world_01"
	level.world_position = Vector3(1, 2, 3)
	level.skybox_uri = "https://example.test/sky.hdr"
	level.skybox_rotation = Vector3(0, 90, 0)
	level.use_autosave_notification = true
	level.autosave_text = "Saved!"
	level.autosave_x = 12.5
	level.autosave_y = 24.0
	level.autosave_color = Color(0.2, 0.8, 0.4, 1.0)
	level.gamemode_file = "res://tests/fixtures/gamemode.luau"

	assert_eq(level.scene_name, "Test Arena", "scene_name round-trip")
	assert_eq(level.scene_id, "test_arena", "scene_id round-trip")
	assert_eq(level.author, "Blazium QA", "author round-trip")
	assert_eq(level.rating, DDDBrowserLevel.RATING_MODERATE, "rating round-trip")
	assert_eq(level.game_type, DDDBrowserLevel.GAME_TYPE_FPS, "game_type round-trip")
	assert_true(level.export_movement_bounds, "export_movement_bounds round-trip")
	assert_eq(level.bounds_min, Vector3(-50, -10, -50), "bounds_min round-trip")
	assert_eq(level.bounds_max, Vector3(50, 40, 50), "bounds_max round-trip")
	assert_eq(level.world_id, "world_01", "world_id round-trip")
	assert_eq(level.world_position, Vector3(1, 2, 3), "world_position round-trip")
	assert_eq(level.skybox_uri, "https://example.test/sky.hdr", "skybox_uri round-trip")
	assert_eq(level.gamemode_file, "res://tests/fixtures/gamemode.luau", "gamemode_file round-trip")


func test_spawn_and_portal_properties_and_enums() -> void:
	var spawn := DDDBrowserSpawn.new()
	add_child_autofree(spawn)
	assert_is(spawn, "Node3D", "DDDBrowserSpawn inherits Node3D")

	assert_eq(DDDBrowserPortal.TRIGGER_AUTO, 0, "TRIGGER_AUTO == 0")
	assert_eq(DDDBrowserPortal.TRIGGER_MANUAL, 1, "TRIGGER_MANUAL == 1")
	assert_eq(DDDBrowserPortal.TRIGGER_SCRIPT, 2, "TRIGGER_SCRIPT == 2")

	var portal := DDDBrowserPortal.new()
	add_child_autofree(portal)
	assert_eq(portal.trigger_mode, DDDBrowserPortal.TRIGGER_MANUAL, "default trigger_mode")
	assert_almost_eq(portal.radius, 1.0, 0.001, "default portal radius")

	portal.destination_url = "https://example.test/next"
	portal.radius = 2.5
	portal.trigger_mode = DDDBrowserPortal.TRIGGER_AUTO
	assert_eq(portal.destination_url, "https://example.test/next", "destination_url round-trip")
	assert_almost_eq(portal.radius, 2.5, 0.001, "portal radius round-trip")
	assert_eq(portal.trigger_mode, DDDBrowserPortal.TRIGGER_AUTO, "trigger_mode round-trip")


func test_volume_enums_and_properties() -> void:
	assert_eq(DDDBrowserVolume.VOLUME_AUTOSAVE, 0)
	assert_eq(DDDBrowserVolume.VOLUME_LOOK_AT, 1)
	assert_eq(DDDBrowserVolume.VOLUME_LOOKED_AT, 2)
	assert_eq(DDDBrowserVolume.VOLUME_SINGLE_TRIGGER, 3)
	assert_eq(DDDBrowserVolume.VOLUME_MULTI_TRIGGER, 4)
	assert_eq(DDDBrowserVolume.VOLUME_COOLDOWN_TRIGGER, 5)
	assert_eq(DDDBrowserVolume.VOLUME_EXIT_TRIGGER, 6)
	assert_eq(DDDBrowserVolume.VOLUME_STAY_TRIGGER, 7)
	assert_eq(DDDBrowserVolume.VOLUME_TIMED_ENTRY_TRIGGER, 8)
	assert_eq(DDDBrowserVolume.VOLUME_COUNTER_TRIGGER, 9)
	assert_eq(DDDBrowserVolume.VOLUME_SEQUENCE_TRIGGER, 10)
	assert_eq(DDDBrowserVolume.VOLUME_TOGGLE_TRIGGER, 11)
	assert_eq(DDDBrowserVolume.VOLUME_TELEPORT, 12)
	assert_eq(DDDBrowserVolume.VOLUME_INTERACTION, 13)

	var vol := DDDBrowserVolume.new()
	add_child_autofree(vol)
	assert_eq(vol.volume_type, DDDBrowserVolume.VOLUME_SINGLE_TRIGGER, "default volume_type")
	assert_eq(vol.event_name, "on_trigger", "default event_name")

	vol.volume_type = DDDBrowserVolume.VOLUME_TELEPORT
	vol.target_position = Vector3(10, 5, -3)
	vol.keep_velocity = true
	vol.radius = 3.0
	vol.extra_props = {"custom": "flag"}
	assert_eq(vol.volume_type, DDDBrowserVolume.VOLUME_TELEPORT)
	assert_eq(vol.target_position, Vector3(10, 5, -3))
	assert_true(vol.keep_velocity)
	assert_almost_eq(vol.radius, 3.0, 0.001)
	assert_eq(vol.extra_props.get("custom", ""), "flag")


func test_model_textbox_picturebox_audio_font_script() -> void:
	assert_eq(DDDBrowserModel.COLLIDER_NONE, 0)
	assert_eq(DDDBrowserModel.COLLIDER_BOX, 1)
	assert_eq(DDDBrowserModel.COLLIDER_SPHERE, 2)
	assert_eq(DDDBrowserModel.COLLIDER_CAPSULE, 3)
	assert_eq(DDDBrowserModel.COLLIDER_CYLINDER, 4)

	var model := DDDBrowserModel.new()
	add_child_autofree(model)
	assert_is(model, "MeshInstance3D", "DDDBrowserModel inherits MeshInstance3D")
	model.collider_type = DDDBrowserModel.COLLIDER_CAPSULE
	model.collider_radius = 0.75
	model.collider_half_height = 1.5
	model.script_path = "res://tests/fixtures/entity.luau"
	model.script_data = {"boundingRadius": 2.0}
	model.pin_script_sha256 = false
	assert_eq(model.collider_type, DDDBrowserModel.COLLIDER_CAPSULE)
	assert_almost_eq(model.collider_radius, 0.75, 0.001)
	assert_almost_eq(model.collider_half_height, 1.5, 0.001)
	assert_eq(model.script_path, "res://tests/fixtures/entity.luau")
	assert_false(model.pin_script_sha256)

	var tb := DDDBrowserTextbox.new()
	add_child_autofree(tb)
	assert_eq(tb.text, "Hello")
	tb.title = "Welcome"
	tb.text = "Enter the portal"
	tb.font_size = 24.0
	tb.color = Color(1, 0.5, 0, 1)
	tb.font_asset_id = "main_font"
	assert_eq(tb.title, "Welcome")
	assert_eq(tb.text, "Enter the portal")
	assert_almost_eq(tb.font_size, 24.0, 0.001)
	assert_eq(tb.font_asset_id, "main_font")

	var pb := DDDBrowserPicturebox.new()
	add_child_autofree(pb)
	pb.texture_path = "https://example.test/banner.png"
	pb.width = 4.0
	pb.height = 2.0
	assert_eq(pb.texture_path, "https://example.test/banner.png")
	assert_almost_eq(pb.width, 4.0, 0.001)
	assert_almost_eq(pb.height, 2.0, 0.001)

	assert_eq(DDDBrowserAudio.FORMAT_WAV, 0)
	assert_eq(DDDBrowserAudio.FORMAT_OGG, 1)
	var audio := DDDBrowserAudio.new()
	add_child_autofree(audio)
	audio.source_path = "https://example.test/music.ogg"
	audio.format = DDDBrowserAudio.FORMAT_OGG
	audio.loop = true
	audio.auto_play = true
	audio.ambient = true
	audio.volume = 0.65
	assert_eq(audio.format, DDDBrowserAudio.FORMAT_OGG)
	assert_true(audio.loop)
	assert_true(audio.auto_play)
	assert_true(audio.ambient)
	assert_almost_eq(audio.volume, 0.65, 0.001)

	assert_eq(DDDBrowserFont.STYLE_NORMAL, 0)
	assert_eq(DDDBrowserFont.STYLE_BOLD, 1)
	assert_eq(DDDBrowserFont.STYLE_ITALIC, 2)
	var font := DDDBrowserFont.new()
	add_child_autofree(font)
	font.asset_id = "hud_font"
	font.source_path = "https://example.test/font.ttf"
	font.size = 20.0
	font.style = DDDBrowserFont.STYLE_BOLD
	assert_eq(font.asset_id, "hud_font")
	assert_eq(font.style, DDDBrowserFont.STYLE_BOLD)

	var script_node := DDDBrowserScript.new()
	add_child_autofree(script_node)
	assert_true(script_node.pin_sha256, "pin_sha256 defaults to true")
	script_node.asset_id = "custom_script"
	script_node.source_path = "res://tests/fixtures/entity.luau"
	script_node.pin_sha256 = false
	assert_eq(script_node.asset_id, "custom_script")
	assert_false(script_node.pin_sha256)
