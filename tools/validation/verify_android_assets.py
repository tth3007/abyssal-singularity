"""Validate an Android export and prepare its exact Godot assets for desktop smoke testing."""

import argparse
from pathlib import Path, PurePosixPath
from zipfile import ZIP_DEFLATED, ZipFile


def prepare_pack(apk_path: Path, pack_path: Path) -> None:
    root = Path(__file__).resolve().parents[2]
    with ZipFile(apk_path) as apk, ZipFile(pack_path, "w", ZIP_DEFLATED) as pack:
        names = apk.namelist()
        if len(names) != len(set(names)) or apk.testzip() is not None:
            raise ValueError("APK has duplicate entries or failed its ZIP integrity check")
        for path in sorted((root / "data").rglob("*.json")):
            entry = "assets/" + path.relative_to(root).as_posix()
            if apk.read(entry) != path.read_bytes():
                raise ValueError(f"APK data differs from source: {entry}")
            print(entry)

        name = "lib/arm64-v8a/libgodot_android.so"
        with apk.open(name) as library:
            header = library.read(20)
        if header[:6] != b"\x7fELF\x02\x01" or int.from_bytes(header[18:20], "little") != 183:
            raise ValueError(f"Expected an AArch64 ELF library: {name}")
        print(name)

        if any(name.startswith(("assets/tests/", "assets/tools/")) for name in names):
            raise ValueError("Development scripts or fixtures leaked into the APK")

        # Android exposes the contents of assets/ as res://. Re-root those exact
        # bytes into a disposable desktop pack, adding only this external QA probe.
        probe = "__android_pack_smoke.gd"
        if f"assets/{probe}" in names:
            raise ValueError("Test probe unexpectedly shipped in the APK")
        for name in names:
            if name.startswith("assets/") and not name.endswith("/"):
                relative = name.removeprefix("assets/")
                path = PurePosixPath(relative)
                if path.is_absolute() or ".." in path.parts:
                    raise ValueError(f"Invalid resource path: {name}")
                pack.writestr(relative, apk.read(name))
        pack.write(Path(__file__).with_name("smoke_android_pack.gd"), probe)


def verify_launcher_icon(apk_path: Path, prior_path: Path, output_dir: Path) -> None:
    # Preserve the AS-009 historical signing/migration reference, but the approved
    # 0.2.0 launcher replaces the old Void Rune. Extract every Android-density
    # resource for pixel comparison with the new packaged PNGs in Godot.
    densities = ("mipmap", "mipmap-mdpi-v4", "mipmap-hdpi-v4",
                 "mipmap-xhdpi-v4", "mipmap-xxhdpi-v4", "mipmap-xxxhdpi-v4")
    names = ("icon.webp", "icon_foreground.webp", "icon_background.webp")
    output_dir.mkdir(parents=True, exist_ok=True)
    with ZipFile(apk_path) as apk, ZipFile(prior_path) as prior:
        for density in densities:
            for name in names:
                entry = f"res/{density}/{name}"
                image = apk.read(entry)
                if len(image) < 12 or image[:4] != b"RIFF" or image[8:12] != b"WEBP":
                    raise ValueError(f"Expected a WebP launcher resource: {entry}")
                if entry in prior.namelist() and image == prior.read(entry):
                    raise ValueError(f"APK still contains the old launcher resource: {entry}")
                target = output_dir / density / name
                target.parent.mkdir(exist_ok=True)
                target.write_bytes(image)
        print(f"New launcher resource inventory: {len(densities) * len(names)} WebP images.")


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("apk", type=Path)
    cli.add_argument("pack", type=Path)
    cli.add_argument("--playtest-apk", type=Path, help="Historical AS-009 APK; detect stale launcher resources")
    cli.add_argument("--launcher-dir", type=Path, help="Extract launcher resources for Godot pixel validation")
    args = cli.parse_args()
    prepare_pack(args.apk, args.pack)
    if args.playtest_apk:
        if args.launcher_dir is None:
            cli.error("--launcher-dir is required when --playtest-apk is supplied")
        verify_launcher_icon(args.apk, args.playtest_apk, args.launcher_dir)
