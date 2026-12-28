"""Check naming, script size, and statically resolved Godot dependencies."""

import argparse
from graphlib import CycleError, TopologicalSorter
from os import walk
from pathlib import Path, PurePosixPath
import posixpath
import re


IGNORED = {".git", ".godot", ".venv", "build", "vendor", "third_party", "__pycache__"}
RESOURCE_SUFFIXES = {".gd", ".tscn", ".tres"}
SNAKE_CASE = re.compile(r"_*[a-z][a-z0-9]*(?:_[a-z0-9]+)*")
PASCAL_CASE = re.compile(r"[A-Z][A-Za-z0-9]*")
UPPER_SNAKE_CASE = re.compile(r"_*[A-Z][A-Z0-9]*(?:_[A-Z0-9]+)*")
DECLARATION = re.compile(r"\b(class_name|class|func|signal|const|var)\s+([a-zA-Z_]\w*)")
STRING_OR_COMMENT = re.compile(r'''"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|#[^\n]*''')
EXPLICIT_PATH = re.compile(r'''["'](?:\*?res://)([^"']+)["']''')


def sources(root):
    for directory, subdirectories, filenames in walk(root):
        subdirectories[:] = sorted(set(subdirectories) - IGNORED)
        for filename in sorted(filenames):
            file = Path(directory) / filename
            relative = file.relative_to(root).as_posix()
            if file.suffix in RESOURCE_SUFFIXES or relative == "project.godot":
                yield relative, file.read_text(encoding="utf-8-sig").splitlines()


def classify(path):
    parts = PurePosixPath(path).parts
    if parts[:2] == ("scripts", "features") and len(parts) >= 4:
        return "feature_ui" if "ui" in parts[3:-1] else "feature", parts[2]
    if parts[0] == "scenes":
        return "ui", ""
    if len(parts) >= 3 and parts[0] == "scripts":
        return parts[1], ""
    return "", ""


def forbidden_dependency(source, target):
    layer, feature = classify(source)
    target_layer, target_feature = classify(target)
    if layer == "shared":
        return target_layer in {"core", "infrastructure", "feature", "feature_ui", "ui"}
    if layer == "feature":
        return target_layer in {"core", "infrastructure", "ui", "feature_ui"} or (
            target_layer == "feature" and feature != target_feature
        )
    if layer == "core":
        return target_layer in {"ui", "feature_ui"}
    if layer in {"ui", "feature_ui"}:
        return target_layer in {"feature", "infrastructure"}
    return False


def script_target(path):
    stem = PurePosixPath(path).stem
    if path == "scenes/main/main.gd":
        return 50
    if stem.endswith(("_bootstrap", "_module")):
        return 100
    if "/models/" in path:
        return 150
    if classify(path)[0] in {"ui", "feature_ui"}:
        return 200
    return 400 if stem == "big_number" else 250


def check_naming_and_size(path, code):
    if not SNAKE_CASE.fullmatch(PurePosixPath(path).stem):
        yield path, 1, "error", "script-name", "expected a snake_case filename"
    target = script_target(path)
    if len(code) > target:
        yield path, target + 1, "warning", "script-size", f"{len(code)} LOC exceeds {target}"
    if target != 250 and len(code) > 250:
        yield path, 251, "warning", "script-size", f"{len(code)} LOC exceeds 250"
    if len(code) > 400:
        yield path, 401, "warning", "architecture-review", "owner review required for >400 LOC"
    for number, line in enumerate(code, 1):
        for kind, name in DECLARATION.findall(line):
            pattern = {
                "class": PASCAL_CASE,
                "class_name": PASCAL_CASE,
                "const": UPPER_SNAKE_CASE,
            }.get(kind, SNAKE_CASE)
            if not pattern.fullmatch(name):
                yield path, number, "error", "identifier-name", f"invalid {kind} name: {name}"


def script_code(lines):
    return [STRING_OR_COMMENT.sub(" ", line) for line in lines]


def references(path, lines, code, classes):
    for number, (original, clean) in enumerate(zip(lines, code), 1):
        if path.endswith(".gd"):
            for match in STRING_OR_COMMENT.finditer(original):
                token = match.group()
                if token.startswith("#"):
                    break
                prefix = original[:match.start()].rstrip()
                if re.search(r"\b(?:preload|load|extends)(?:\(\s*)?$", prefix):
                    targets = EXPLICIT_PATH.findall(token)
                    if targets:
                        yield posixpath.normpath(targets[0]), number
                    elif token[1:-1].endswith(".gd"):
                        yield posixpath.normpath(str(PurePosixPath(path).parent / token[1:-1])), number
            for name in sorted(set(re.findall(r"\b[A-Z][a-zA-Z0-9]*\b", clean)) & classes.keys()):
                target = classes[name]
                if target != path:
                    yield target, number
        elif original.lstrip().startswith("[ext_resource") or (
            path == "project.godot" and not original.lstrip().startswith(";")
        ):
            for target in EXPLICIT_PATH.findall(original):
                yield target, number


def check(root):
    files = dict(sources(root))
    code = {path: script_code(lines) for path, lines in files.items() if path.endswith(".gd")}
    classes = {}
    for path, lines in code.items():
        yield from check_naming_and_size(path, lines)
        for line in lines:
            match = re.match(r"^class_name\s+(\w+)", line)
            if match:
                classes[match[1]] = path
    graph = {path: set() for path in files}
    for path, lines in files.items():
        for target, number in references(path, lines, code.get(path, lines), classes):
            if target not in graph:
                if not (root / target).is_file():
                    yield path, number, "error", "missing-resource", target
                continue
            graph[path].add(target)
            if forbidden_dependency(path, target):
                yield path, number, "error", "dependency-direction", target
    try:
        tuple(TopologicalSorter({path: sorted(edges) for path, edges in graph.items()}).static_order())
    except CycleError as error:
        cycle = error.args[1]
        yield cycle[0], 1, "error", "dependency-cycle", " -> ".join(cycle)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[2])
    args = parser.parse_args()
    if not (args.root / "project.godot").is_file():
        parser.error("--root must contain project.godot")
    findings = sorted(set(check(args.root)))
    for path, line, severity, rule, message in findings:
        print(f"{path}:{line}: {severity} [{rule}] {message}")
    errors = sum(severity == "error" for _, _, severity, _, _ in findings)
    print(f"Architecture: {errors} error(s), {len(findings) - errors} warning(s).")
    return int(errors > 0)


if __name__ == "__main__":
    raise SystemExit(main())
