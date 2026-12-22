"""Check required project files and README image links."""

import re
from pathlib import Path

root = Path(__file__).resolve().parents[1]
main = (root / "main.ahk").read_text(encoding="utf-8-sig")
for include in re.findall(r"^#Include\s+(.+)$", main, re.MULTILINE):
    path = root / include.strip().replace("\\", "/")
    if not path.is_file():
        raise SystemExit(f"Missing include: {path}")
for readme in ("README.md", "README.en.md"):
    content = (root / readme).read_text(encoding="utf-8-sig")
    for image in re.findall(r"!\[[^\]]*\]\(([^)]+)\)", content):
        if not (root / image).is_file():
            raise SystemExit(f"Missing image in {readme}: {image}")
expander = (root / "modules" / "TextExpander.ahk").read_text(encoding="utf-8-sig")
hotstrings = re.findall(r"^:([^:]+):;[a-z]+::", expander, re.MULTILINE)
if not hotstrings or any("?" not in options for options in hotstrings):
    raise SystemExit("Text expansion triggers must allow recognition after a terminal prompt.")
if 'Hotstring("Reset")' not in expander:
    raise SystemExit("Missing hotstring reset after Ctrl+C.")
print("Project files, README images, and hotstring settings are present.")
