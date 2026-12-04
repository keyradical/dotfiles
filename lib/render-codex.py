#!/usr/bin/env python3
"""Write ~/.codex/config.toml: the repo file plus this machine's own tables.

    render-codex.py OUT BASE

Codex writes machine state into its config: trusted projects, hook hashes,
dismissed notices. Those tables are carried over from the current OUT; the
rest comes from BASE. Running it again gives the same file. A changed OUT is
first copied to OUT.bak.
"""
import os
import re
import sys
import tomllib

MACHINE_TABLES = ("projects", "hooks.state", "notice", "tui.model_availability_nux")
HEADER = re.compile(r"\s*\[\[?\s*([^\]]+?)\s*\]\]?\s*(#.*)?$")


def machine_sections(text):
    """The [table] sections of text that hold machine state, as text."""
    sections, current = [], None
    for line in text.splitlines():
        header = HEADER.match(line)
        if header:
            name = header.group(1)
            current = [] if any(name == t or name.startswith(t + ".") for t in MACHINE_TABLES) else None
            if current is not None:
                sections.append(current)
        if current is not None:
            current.append(line)
    return ["\n".join(lines).rstrip() for lines in sections]


def main():
    out, base = sys.argv[1:3]
    with open(base) as f:
        rendered = f.read().rstrip() + "\n"
    current = None
    if os.path.exists(out):
        with open(out) as f:
            current = f.read()
        for section in machine_sections(current):
            rendered += "\n" + section + "\n"
    try:
        tomllib.loads(rendered)
    except tomllib.TOMLDecodeError as e:
        sys.exit(f"[dotfiles] {out} not written, the result is not valid TOML: {e}")

    if os.path.islink(out):  # an old setup linked it into a repo
        os.remove(out)
    if current is not None and current != rendered:
        with open(out + ".bak", "w") as f:
            f.write(current)
        print(f"[dotfiles] {out} changed; the old file is {out}.bak")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w") as f:
        f.write(rendered)


if __name__ == "__main__":
    main()
