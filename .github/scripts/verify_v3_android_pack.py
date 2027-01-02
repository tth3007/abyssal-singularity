"""Check actual exported Android resources and prepare a desktop smoke pack."""
import sys
from pathlib import Path, PurePosixPath
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[2]
with ZipFile(sys.argv[1]) as apk, ZipFile(sys.argv[2], "w", ZIP_DEFLATED) as pack:
    names = apk.namelist()
    assert len(names) == len(set(names)) and apk.testzip() is None
    for source in sorted((root / "data").rglob("*.json")):
        entry = "assets/" + source.relative_to(root).as_posix()
        assert apk.read(entry) == source.read_bytes(), entry
        print(f"Exact config: {entry}")
    with apk.open("lib/arm64-v8a/libgodot_android.so") as library:
        header = library.read(20)
    assert header[:6] == b"\x7fELF\x02\x01" and int.from_bytes(header[18:20], "little") == 183
    assert not any(n.startswith(("assets/tests/", "assets/art/", "assets/docs/", "assets/dual/", "assets/.github/")) for n in names)
    for name in names:
        if name.startswith("assets/") and not name.endswith("/"):
            relative = name.removeprefix("assets/")
            path = PurePosixPath(relative)
            assert not path.is_absolute() and ".." not in path.parts
            pack.writestr(relative, apk.read(name))
    assert "assets/project.binary" in names
    assert "assets/__v3_android_smoke.gd" not in names
    pack.writestr("__v3_android_smoke.gd", '''extends SceneTree

func _initialize() -> void:
\tcall_deferred("_run")

func _run() -> void:
\tvar game: Node = load("res://scenes/main.tscn").instantiate()
\troot.add_child(game)
\tawait process_frame
\tawait process_frame
\tif not OS.has_feature("qa") or not game._gm_enabled or game.session == null or game.view == null or game.session.snapshot() == null:
\t\tprinterr("Android QA pack: GM feature or Main startup failed")
\t\tquit(1)
\t\treturn
\tprint("Android QA pack: config, Main, UI and GM feature passed")
\tquit(0)
''')
print("Android resources: config, AArch64, no development fixtures, ZIP integrity passed")
