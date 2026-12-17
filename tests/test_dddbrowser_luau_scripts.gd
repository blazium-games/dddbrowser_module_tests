extends AutoworkTest

var _temp_dirs: Array[String] = []


func _after_each() -> void:
	for dir_path in _temp_dirs:
		_remove_dir_recursive(dir_path)
	_temp_dirs.clear()


func _make_temp_dir(tag: String) -> String:
	var dir_path := OS.get_cache_dir().path_join("dddbrowser_luau_%s_%d" % [tag, Time.get_ticks_usec()])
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


func test_script_node_sha256_pinning_and_model_script_wiring() -> void:
	var level := DDDBrowserLevel.new()
	level.scene_name = "Luau Wiring Level"
	level.gamemode_file = "res://tests/fixtures/gamemode.luau"
	add_child_autofree(level)

	var pinned := DDDBrowserScript.new()
	pinned.name = "PinnedScript"
	pinned.asset_id = "entity_pinned"
	pinned.source_path = "res://tests/fixtures/entity.luau"
	pinned.pin_sha256 = true
	level.add_child(pinned)

	var model := DDDBrowserModel.new()
	model.name = "ScriptedBox"
	model.mesh = BoxMesh.new()
	model.script_path = "res://tests/fixtures/entity.luau"
	model.script_data = {"boundingRadius": 3.5, "tag": "interactive"}
	model.pin_script_sha256 = true
	level.add_child(model)

	var out_dir := _make_temp_dir("wiring")
	var exporter := DDDBrowserExporter.new()
	var scene: Dictionary = exporter.build_scene_dictionary(level, out_dir)
	assert_true(exporter.validate_scene_dictionary(scene), "Luau scripted scene should validate cleanly")

	var script_assets: Array = []
	for asset in scene.get("assets", []):
		if asset.get("type", "") == "script":
			script_assets.append(asset)
	assert_ge(script_assets.size(), 2, "should export both entity and gamemode script assets")

	var saw_pinned_sha := false
	for asset in script_assets:
		assert_eq(asset.get("mediaType", ""), "application/x-luau", "script asset mediaType should be application/x-luau")
		if asset.get("id", "") == "entity_pinned":
			var sha := str(asset.get("sha256", ""))
			assert_eq(sha.length(), 64, "pinned script asset should include 64-char sha256 digest")
			saw_pinned_sha = true
	assert_true(saw_pinned_sha, "expected entity_pinned script asset with sha256")

	var found_model_script := false
	for inst in scene.get("instances", []):
		if inst.get("id", "") == "ScriptedBox":
			assert_has(inst, "script", "model instance should include script block")
			assert_eq(inst["script"]["file"], "entity_pinned", "model script.file should reuse deduped script asset id")
			assert_almost_eq(float(inst["script"]["data"]["boundingRadius"]), 3.5, 0.001, "script.data should be preserved")
			assert_eq(inst["script"]["data"]["tag"], "interactive", "custom script.data fields should be preserved")
			found_model_script = true
	assert_true(found_model_script, "ScriptedBox instance should be exported")


func test_luau_fixture_compile_check_via_lua_state() -> void:
	if not ClassDB.class_exists("LuaState"):
		pass_test("LuaState not registered in this build; skipping direct Luau compile check")
		return

	var state = ClassDB.instantiate("LuaState")
	assert_not_null(state, "LuaState should instantiate")
	state.open_libs()

	var entity_src := FileAccess.get_file_as_string("res://tests/fixtures/entity.luau")
	var gamemode_src := FileAccess.get_file_as_string("res://tests/fixtures/gamemode.luau")
	var bad_src := FileAccess.get_file_as_string("res://tests/fixtures/bad_syntax.luau")

	assert_eq(int(state.do_string(entity_src, "entity.luau")), 0, "valid entity.luau should compile & run cleanly")
	assert_eq(int(state.do_string(gamemode_src, "gamemode.luau")), 0, "valid gamemode.luau should compile & run cleanly")
	assert_ne(int(state.do_string(bad_src, "bad_syntax.luau")), 0, "invalid bad_syntax.luau should fail Luau compile check")
