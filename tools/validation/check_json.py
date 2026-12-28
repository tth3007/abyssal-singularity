"""Validate the JSON envelope before feature schema validation is introduced."""

import argparse
import json
import math
from pathlib import Path


def unique_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"duplicate key {key!r}")
        result[key] = value
    return result


def finite_number(text):
    value = float(text)
    if not math.isfinite(value):
        raise ValueError(f"non-finite number {text}")
    return value


def read_config(file):
    data = json.loads(
        file.read_text(encoding="utf-8"),
        object_pairs_hook=unique_keys,
        parse_constant=finite_number,
        parse_float=finite_number,
    )
    if not isinstance(data, dict):
        raise ValueError("expected a JSON object")
    version = data.get("schema_version")
    if type(version) is not int or version != 1:
        raise ValueError("expected integer schema_version 1")
    if len(data) == 1:
        raise ValueError("expected a payload")
    return data


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[2])
    args = parser.parse_args()
    if not (args.root / "project.godot").is_file():
        parser.error("--root must contain project.godot")
    configs = sorted((args.root / "data").rglob("*.json"))
    failures = 0
    for file in configs:
        try:
            read_config(file)
        except (OSError, ValueError) as error:
            failures += 1
            print(f"{file.relative_to(args.root)}: error [json-envelope] {error}")
    print(f"Data validation: {len(configs)} JSON config file(s), {failures} error(s).")
    return int(failures > 0)


if __name__ == "__main__":
    raise SystemExit(main())
