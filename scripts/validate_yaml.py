#!/usr/bin/env python3
"""Parse every YAML file in the library and report syntax errors."""

import pathlib
import sys

import yaml

ROOT = pathlib.Path(__file__).resolve().parent.parent
SKIP_DIRS = {".git", "node_modules"}


def main() -> int:
    failures = 0
    files = sorted(
        p
        for p in ROOT.rglob("*")
        if p.is_file()
        and p.suffix in {".yml", ".yaml"}
        and not SKIP_DIRS.intersection(p.parts)
    )
    for path in files:
        try:
            with path.open(encoding="utf-8") as fh:
                list(yaml.safe_load_all(fh))
        except yaml.YAMLError as exc:
            failures += 1
            print(f"FAIL {path.relative_to(ROOT)}: {exc}")
    print(f"Checked {len(files)} YAML files, {failures} failure(s).")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
