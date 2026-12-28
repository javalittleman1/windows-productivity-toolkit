"""Check required project files and README image links."""

import re
import struct
from pathlib import Path

root = Path(__file__).resolve().parents[1]
main = (root / "main.ahk").read_text(encoding="utf-8-sig")
icon = (root / "assets" / "toolkit.ico").read_bytes()
if len(icon) < 6 or struct.unpack_from("<HH", icon) != (0, 1):
    raise SystemExit("Invalid toolkit icon.")
if not (root / "assets" / "toolkit.png").is_file() or "assets\\toolkit.ico" not in main:
    raise SystemExit("Missing toolkit icon assets or tray setup.")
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
catalog = set(re.findall(r'";([a-z]+)", \{render:', expander))
triggers = set(re.findall(r"^:[^:]+:;([a-z]+)::", expander, re.MULTILINE))
calls = set(re.findall(r'ExpandCatalogText\(";([a-z]+)"\)', expander))
if not catalog or catalog != triggers or triggers != calls:
    raise SystemExit("Expansion catalog and hotstring declarations must match.")
if "modules\\ExpansionHints.ahk" not in main:
    raise SystemExit("Missing expansion hints module.")
if "modules\\WindowTransfer.ahk" not in main or not (root / "modules" / "WindowTextReader.ps1").is_file():
    raise SystemExit("Missing window text transfer module or reader.")
print("Project files, README images, and expansion settings are valid.")
