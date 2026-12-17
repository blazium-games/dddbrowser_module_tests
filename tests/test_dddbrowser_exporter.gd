extends AutoworkTest

var _exporter: DDDBrowserExporter = null
var _temp_dirs: Array[String] = []


func _before_each() -> void:
	_exporter = DDDBrowserExporter.new()


func _after_each() -> void:
	for dir_path in _temp_dirs:
		_remove_dir_recursive(dir_path)
	_temp_dirs.clear()
	_exporter = null


func _make_temp_dir(tag: String) -> String:
	var dir_path := OS.get_cache_dir().path_join("dddbrowser_aw_%s_%d" % [tag, Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(dir_path)
	_temp_dirs.append(dir_path)
	return dir_path


func _remove_dir_recursive(dir_path: String) -> void:
	if not DirAccess.dir_exists_absolute(dir_path):
		return
	var d := DirAccess.open(dir_path)
	if d == null:
		return
	d.list_dir_begin()
	var entry := d.get_next()
	while entry != "":
		if entry != "." and entry != "..":
			var full := dir_path.path_join(entry)
			if d.current_is_dir():
				_remove_dir_recursive(full)
			else:
				DirAccess.remove_absolute(full)
		entry = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(dir_path)


func _build_full_level() -> DDDBrowserLevel:
	var level := DDDBrowserLevel.new()
	level.name = "LevelRoot"
	level.scene_name = "Autowork Level"
	level.scene_id = "autowork_level"
	level.author = "Blazium"
	level.description = "Export test scene"
	level.rating = DDDBrowserLevel.RATING_MODERATE
	level.game_type = DDDBrowserLevel.GAME_TYPE_FPS
	level.export_movement_bounds = true
	level.bounds_min = Vector3(-25, -5, -25)
	level.bounds_max = Vector3(25, 30, 25)
	level.world_id = "world_main"
	level.world_position = Vector3(4, 0, -2)
	level.skybox_uri = "https://example.test/sky.png"
	level.use_autosave_notification = true
	level.autosave_text = "Progress Saved"
	level.gamemode_file = "res://tests/fixtures/gamemode.luau"
	add_child_autofree(level)

	var spawn := DDDBrowserSpawn.new()
	spawn.name = "PlayerSpawn"
	spawn.position = Vector3(1, 2, 3)
	level.add_child(spawn)

	var portal := DDDBrowserPortal.new()
	portal.name = "ExitPortal"
	portal.destination_url = "https://example.test/hub"
	portal.radius = 2.0
	portal.trigger_mode = DDDBrowserPortal.TRIGGER_AUTO
	level.add_child(portal)

	var trigger_vol := DDDBrowserVolume.new()
	trigger_vol.name = "DoorTrigger"
	trigger_vol.volume_type = DDDBrowserVolume.VOLUME_SINGLE_TRIGGER
	trigger_vol.event_name = "open_door"
	level.add_child(trigger_vol)

	var tp_vol := DDDBrowserVolume.new()
	tp_vol.name = "JumpPad"
	tp_vol.volume_type = DDDBrowserVolume.VOLUME_TELEPORT
	tp_vol.target_position = Vector3(0, 10, 0)
	level.add_child(tp_vol)

	var model := DDDBrowserModel.new()
	model.name = "CrateModel"
	model.mesh = BoxMesh.new()
	model.collider_type = DDDBrowserModel.COLLIDER_BOX
	model.collider_box_size = Vector3(2, 2, 2)
	model.script_path = "res://tests/fixtures/entity.luau"
	model.script_data = {"boundingRadius": 2.5}
	model.pin_script_sha256 = true
	level.add_child(model)

	var tb := DDDBrowserTextbox.new()
	tb.name = "SignBoard"
	tb.title = "Notice"
	tb.text = "Hello DDDBrowser"
	var font := DDDBrowserFont.new()
	font.name = "SignFont"
	font.asset_id = "sign_font"
	font.source_path = "https://example.test/font.ttf"
	tb.add_child(font)
	level.add_child(tb)

	var pb := DDDBrowserPicturebox.new()
	pb.name = "Poster"
	pb.texture_path = "https://example.test/poster.png"
	pb.width = 3.0
	pb.height = 1.5
	level.add_child(pb)

	var audio := DDDBrowserAudio.new()
	audio.name = "AmbientTrack"
	audio.source_path = "https://example.test/ambient.ogg"
	audio.format = DDDBrowserAudio.FORMAT_OGG
	audio.loop = true
	audio.auto_play = true
	audio.ambient = true
	level.add_child(audio)

	return level


func test_build_scene_dictionary_and_validate() -> void:
	var out_dir := _make_temp_dir("build_dict")
	var level := _build_full_level()

	var scene: Dictionary = _exporter.build_scene_dictionary(level, out_dir)
	var errs: PackedStringArray = _exporter.get_validation_errors(scene)
	assert_eq(errs.size(), 0, "exported scene dictionary should have 0 validation errors: " + ", ".join(errs))
	assert_true(_exporter.validate_scene_dictionary(scene), "validate_scene_dictionary should return true")

	assert_eq(scene.get("name", ""), "Autowork Level")
	assert_eq(scene.get("id", ""), "autowork_level")
	assert_eq(scene.get("author", ""), "Blazium")
	assert_eq(scene.get("rating", ""), "MODERATE")
	assert_eq(scene.get("gameType", ""), "FPS")
	assert_has(scene, "movementBounds", "export_movement_bounds should emit movementBounds")
	assert_almost_eq(float(scene["movementBounds"]["min"]["x"]), -25.0, 0.001)
	assert_almost_eq(float(scene["movementBounds"]["max"]["y"]), 30.0, 0.001)
	assert_has(scene, "world", "world_id should emit world block")
	assert_has(scene, "skybox", "skybox_uri should emit skybox block")
	assert_has(scene, "autosaveNotification", "use_autosave_notification should emit autosaveNotification")
	assert_has(scene, "spawn", "DDDBrowserSpawn should emit spawn vector")
	assert_almost_eq(float(scene["spawn"]["x"]), 1.0, 0.001)
	assert_has(scene, "gamemode", "gamemode_file should emit gamemode block")
	assert_eq(scene["gamemode"]["file"], "gamemode.luau", "gamemode.file should be filename")

	var instances: Array = scene.get("instances", [])
	var seen_types: Dictionary = {}
	for inst in instances:
		seen_types[inst.get("type", "")] = true
	assert_has(seen_types, "model", "instances should contain model")
	assert_has(seen_types, "portal", "instances should contain portal")
	assert_has(seen_types, "singleTriggerVolume", "instances should contain singleTriggerVolume")
	assert_has(seen_types, "teleportVolume", "instances should contain teleportVolume")
	assert_has(seen_types, "textbox", "instances should contain textbox")
	assert_has(seen_types, "picturebox", "instances should contain picturebox")
	assert_has(seen_types, "audio", "instances should contain audio")


func test_export_scene_with_and_without_html() -> void:
	var level := _build_full_level()

	var with_html_dir := _make_temp_dir("export_html")
	assert_eq(_exporter.export_scene(level, with_html_dir, true), OK, "export_scene(generate_html=true) should succeed")
	assert_eq(_exporter.get_last_error(), "", "get_last_error should be empty on success")
	assert_file_exists(with_html_dir.path_join("scene.json"), "scene.json should be written")
	assert_file_exists(with_html_dir.path_join("index.html"), "index.html should be written when generate_html=true")
	assert_file_exists(with_html_dir.path_join("meshes/CrateModel.obj"), "OBJ mesh should be exported")
	assert_file_exists(with_html_dir.path_join("scripts/gamemode.luau"), "gamemode script should be copied")
	assert_file_exists(with_html_dir.path_join("scripts/entity.luau"), "entity script should be copied")

	var html_text := FileAccess.get_file_as_string(with_html_dir.path_join("index.html"))
	assert_string_contains(html_text, "blazium-scene", "index.html should embed blazium-scene JSON script")
	assert_string_contains(html_text, "Autowork Level", "index.html should include scene name")

	var json_text := FileAccess.get_file_as_string(with_html_dir.path_join("scene.json"))
	var parsed = JSON.parse_string(json_text)
	assert_typeof(parsed, TYPE_DICTIONARY, "scene.json should parse as a Dictionary")
	assert_eq(parsed.get("name", ""), "Autowork Level")

	var no_html_dir := _make_temp_dir("export_no_html")
	assert_eq(_exporter.export_scene(level, no_html_dir, false), OK, "export_scene(generate_html=false) should succeed")
	assert_file_exists(no_html_dir.path_join("scene.json"), "scene.json should be written")
	assert_file_does_not_exist(no_html_dir.path_join("index.html"), "index.html should not be written when generate_html=false")


func test_validation_errors_catch_malformed_scenes() -> void:
	var empty_errs: PackedStringArray = _exporter.get_validation_errors({})
	assert_false(_exporter.validate_scene_dictionary({}), "empty dict must fail validation")
	assert_true(empty_errs.has("missing name"), "empty dict should report missing name")
	assert_true(empty_errs.has("missing version"), "empty dict should report missing version")
	assert_true(empty_errs.has("missing schemaVersion"), "empty dict should report missing schemaVersion")
	assert_true(empty_errs.has("missing assets array"), "empty dict should report missing assets array")

	var bad_scene := {
		"name": "Broken",
		"version": "1.0",
		"schemaVersion": "1.0",
		"assets": [
			{"id": "bad_script", "type": "script", "uri": "scripts/x.luau", "mediaType": "text/plain"},
		],
		"instances": [
			{"id": "m1", "type": "model", "position": {}, "rotation": {}, "scale": {}, "script": {"file": "missing_script_id"}},
			{"id": "p1", "type": "portal", "position": {}, "rotation": {}, "scale": {}},
			{"id": "v1", "type": "teleportVolume", "position": {}, "rotation": {}, "scale": {}, "teleportVolume": {}},
			{"id": "v2", "type": "singleTriggerVolume", "position": {}, "rotation": {}, "scale": {}, "singleTriggerVolume": {}},
		],
		"gamemode": {"file": "not_a_luau.txt"},
	}
	var errs: PackedStringArray = _exporter.get_validation_errors(bad_scene)
	var joined := "\n".join(errs)
	assert_false(_exporter.validate_scene_dictionary(bad_scene), "malformed scene must fail validation")
	assert_string_contains(joined, "model missing asset")
	assert_string_contains(joined, "portal missing portal props")
	assert_string_contains(joined, "teleportVolume missing target_position")
	assert_string_contains(joined, "singleTriggerVolume missing eventName")
	assert_string_contains(joined, "script mediaType must be application/x-luau")
	assert_string_contains(joined, "script.file must reference a script asset id")
	assert_string_contains(joined, "gamemode.file must be a .luau filename")
