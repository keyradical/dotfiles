#!/usr/bin/env python3
"""Write a generated settings file: a base JSON file with overlays merged over it.

    render-settings.py OUT BASE [OVERLAY ...] [--keep KEY,...]

Missing overlays are skipped. In an overlay, null deletes a key, a list adds
its new items to the base list, and keys that start with "//" are comments.
--keep carries keys the tool itself writes (local state) over from the current
OUT. A changed OUT is first copied to OUT.bak, so edits made in the tool's own
UI are never lost silently.
"""
import argparse
import json
import os
import shutil
import sys


def load(path):
    if not os.path.isfile(path):
        return None
    with open(path) as f:
        return json.load(f)


def merge(base, over):
    for key, value in over.items():
        if key.startswith("//"):
            continue
        if value is None:
            base.pop(key, None)
        elif isinstance(value, dict) and isinstance(base.get(key), dict):
            merge(base[key], value)
        elif isinstance(value, list) and isinstance(base.get(key), list):
            base[key] += [item for item in value if item not in base[key]]
        else:
            base[key] = value
    return base


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("out")
    parser.add_argument("base")
    parser.add_argument("overlays", nargs="*")
    parser.add_argument("--keep", default="")
    args = parser.parse_args()

    result = load(args.base)
    if result is None:
        sys.exit(f"missing base settings: {args.base}")
    applied = []
    for path in args.overlays:
        overlay = load(path)
        if overlay is not None:
            merge(result, overlay)
            applied.append(path)

    if os.path.islink(args.out):  # an old setup linked it into a repo
        os.remove(args.out)
    current = load(args.out) or {}
    for key in filter(None, args.keep.split(",")):
        if key in current and key not in result:
            result[key] = current[key]

    rendered = json.dumps(result, indent=2) + "\n"
    if os.path.isfile(args.out):
        with open(args.out) as f:
            if f.read() != rendered:
                shutil.copy2(args.out, args.out + ".bak")
                print(f"[dotfiles] {args.out} changed; the old file is {args.out}.bak")
    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    with open(args.out, "w") as f:
        f.write(rendered)
    print(f"[dotfiles] {args.out}: overlays {', '.join(applied) or 'none'}")


if __name__ == "__main__":
    main()
