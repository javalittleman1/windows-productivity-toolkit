"""Build the portable release archive and release notes using Git."""

import argparse
import re
import subprocess
from pathlib import Path


def git(*args, check=True):
    return subprocess.run(
        ["git", *args], check=check, text=True, capture_output=True
    )


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--tag", required=True)
    args = parser.parse_args()
    if not re.fullmatch(r"v\d+\.\d+\.\d+(?:-[A-Za-z0-9.-]+)?", args.tag):
        parser.error("Expected a version tag such as v0.1.0")

    root = Path(__file__).resolve().parents[1]
    output = root / "dist"
    output.mkdir(exist_ok=True)
    archive = output / "windows-productivity-toolkit.zip"
    git("archive", "--format=zip", "--prefix=Windows-Productivity-Toolkit/",
        f"--output={archive}", args.tag, "main.ahk", "modules", "README.md",
        "README.en.md", "docs", "assets")

    curated = root / "docs" / "releases" / f"{args.tag}.md"
    if curated.is_file():
        notes = curated.read_text(encoding="utf-8")
    else:
        previous = git("describe", "--tags", "--match", "v[0-9]*", "--abbrev=0",
                       f"{args.tag}^", check=False)
        revision = f"{previous.stdout.strip()}..{args.tag}" if previous.returncode == 0 else args.tag
        commits = git("log", "--format=- %s (%h)", revision).stdout.strip()
        notes = f"## Changes / 更新内容\n\n{commits}\n"
    (output / "RELEASE_NOTES.md").write_text(notes, encoding="utf-8")
    print(f"Created {archive} and release notes")


if __name__ == "__main__":
    main()
