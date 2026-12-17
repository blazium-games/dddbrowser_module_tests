extends AutoworkTest

var _server: DDDBrowserPreviewServer = null
var _temp_dirs: Array[String] = []


func _before_each() -> void:
	_server = DDDBrowserPreviewServer.new()


func _after_each() -> void:
	if _server != null:
		_server.stop()
		_server = null
	for dir_path in _temp_dirs:
		_remove_dir_recursive(dir_path)
	_temp_dirs.clear()


func _pick_free_port() -> int:
	var tcp := TCPServer.new()
	var err := tcp.listen(0, "127.0.0.1")
	assert_eq(err, OK, "ephemeral TCPServer should bind to pick a free port")
	var port := tcp.get_local_port()
	tcp.stop()
	return port


func _make_temp_dir(tag: String) -> String:
	var dir_path := OS.get_cache_dir().path_join("dddbrowser_srv_%s_%d" % [tag, Time.get_ticks_usec()])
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


func _http_get(port: int, path: String) -> Dictionary:
	var client := HTTPClient.new()
	var err := client.connect_to_host("127.0.0.1", port)
	if err != OK:
		return {"status": -1, "body": ""}

	var deadline := Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < deadline:
		client.poll()
		var st := client.get_status()
		if st == HTTPClient.STATUS_CONNECTED:
			break
		if st == HTTPClient.STATUS_CANT_CONNECT or st == HTTPClient.STATUS_CANT_RESOLVE or st == HTTPClient.STATUS_CONNECTION_ERROR:
			client.close()
			return {"status": -2, "body": ""}
		OS.delay_msec(10)

	if client.get_status() != HTTPClient.STATUS_CONNECTED:
		client.close()
		return {"status": -3, "body": ""}

	err = client.request(HTTPClient.METHOD_GET, path, ["Connection: close"])
	if err != OK:
		client.close()
		return {"status": -4, "body": ""}

	while Time.get_ticks_msec() < deadline:
		client.poll()
		var st := client.get_status()
		if st == HTTPClient.STATUS_BODY or st == HTTPClient.STATUS_CONNECTED:
			if client.has_response():
				break
		if st == HTTPClient.STATUS_DISCONNECTED or st == HTTPClient.STATUS_CONNECTION_ERROR:
			break
		OS.delay_msec(10)

	var code := client.get_response_code()
	var raw := PackedByteArray()
	while client.get_status() == HTTPClient.STATUS_BODY and Time.get_ticks_msec() < deadline:
		client.poll()
		var chunk := client.read_response_body_chunk()
		if chunk.size() > 0:
			raw.append_array(chunk)
		else:
			OS.delay_msec(5)

	client.close()
	return {"status": code, "body": raw.get_string_from_utf8()}


func test_preview_server_start_serve_and_stop() -> void:
	assert_false(_server.is_running(), "server should not be running before start")

	var export_dir := _make_temp_dir("serve")
	var level := DDDBrowserLevel.new()
	level.scene_name = "Preview Loopback Scene"
	add_child_autofree(level)

	var exporter := DDDBrowserExporter.new()
	assert_eq(exporter.export_scene(level, export_dir, true), OK, "export_scene should prepare preview directory")

	var port := _pick_free_port()
	assert_gt(port, 0, "ephemeral port should be positive")

	var start_err := _server.start(export_dir, port)
	assert_eq(start_err, OK, "DDDBrowserPreviewServer.start should succeed on free loopback port")
	assert_true(_server.is_running(), "is_running should be true after start")
	assert_eq(_server.get_port(), port, "get_port should match started port")
	assert_eq(_server.get_root_dir(), export_dir.replace("\\", "/"), "get_root_dir should match normalized export_dir")
	assert_eq(_server.get_index_url(), "http://127.0.0.1:%d/index.html" % port, "get_index_url should format loopback URL")

	var index_resp := _http_get(port, "/index.html")
	assert_eq(int(index_resp["status"]), 200, "GET /index.html should return 200")
	assert_string_contains(str(index_resp["body"]), "Preview Loopback Scene", "index.html should serve scene title")

	var json_resp := _http_get(port, "/scene.json")
	assert_eq(int(json_resp["status"]), 200, "GET /scene.json should return 200")
	var parsed = JSON.parse_string(str(json_resp["body"]))
	assert_typeof(parsed, TYPE_DICTIONARY, "served scene.json should be valid JSON object")
	assert_eq(parsed.get("name", ""), "Preview Loopback Scene", "served scene.json name should match")

	var missing_resp := _http_get(port, "/nonexistent_file_98765.txt")
	assert_eq(int(missing_resp["status"]), 404, "missing file should return 404")

	_server.stop()
	assert_false(_server.is_running(), "is_running should be false after stop")
	# Double stop must remain safe and idempotent.
	_server.stop()
	assert_false(_server.is_running(), "second stop should keep is_running false")
