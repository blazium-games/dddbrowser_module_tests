# dddbrowser_module_tests

Autowork test suite for the Blazium `dddbrowser` module.

## Supported Engine Branches

- `blazium-dev` (Blazium 4.3)
- `blazium_4.8` (Blazium 4.8)

## Coverage

| Test Suite | Coverage |
|---|---|
| `tests/test_dddbrowser_nodes_and_enums.gd` | ClassDB registration for all 12 classes (`DDDBrowserLevel`, `DDDBrowserSpawn`, `DDDBrowserPortal`, `DDDBrowserVolume`, `DDDBrowserModel`, `DDDBrowserTextbox`, `DDDBrowserPicturebox`, `DDDBrowserAudio`, `DDDBrowserFont`, `DDDBrowserScript`, `DDDBrowserExporter`, `DDDBrowserPreviewServer`), all enum constants, movement bounds, and property getter/setter round-trips |
| `tests/test_dddbrowser_exporter.gd` | `DDDBrowserExporter` `build_scene_dictionary`, `validate_scene_dictionary`, `get_validation_errors`, `export_scene` (with and without `index.html`), OBJ mesh + asset export, and negative schema validation checks |
| `tests/test_dddbrowser_preview_server.gd` | `DDDBrowserPreviewServer` local loopback start/stop lifecycle on an ephemeral free port, `is_running`/`get_port`/`get_root_dir`/`get_index_url`, and live HTTP GET serving of `/index.html`, `/scene.json`, and 404 handling |
| `tests/test_dddbrowser_luau_scripts.gd` | `DDDBrowserScript` SHA-256 pinning, `DDDBrowserModel` script asset deduplication & `script.data` export, `DDDBrowserLevel.gamemode_file` wiring, and `LuaState` compile checks against valid/invalid `.luau` fixtures |

## Running Locally

```bash
blazium --headless --path . -s run_tests.gd
```

With JUnit output:

```bash
blazium --headless --path . -s run_tests.gd --aw-junit=results/junit.xml
```
