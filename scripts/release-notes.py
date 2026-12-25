#!/usr/bin/env python3
"""Checks that an app's checkout is ready to be released as a version and prints the release notes.

Usage: release-notes.py <checkout> <formula> <version>
"""
import plistlib
import re
import sys
from pathlib import Path


def notes(root: Path, formula: str, version: str) -> str:
    if not re.fullmatch(r"\d+\.\d+\.\d+", version):
        sys.exit(f"'{version}' is not a version like 1.2.3")
    plist = plistlib.loads((root / "Bundling/Info.plist").read_bytes())["CFBundleShortVersionString"]
    if plist != version:
        sys.exit(f"Bundling/Info.plist says {plist}, the tag says {version}")
    for source in sorted((root / "Sources").rglob("*.swift")):
        for found in re.findall(r'static let version = "([^"]+)"', source.read_text()):
            if found != version:
                sys.exit(f"{source.relative_to(root)} says {found}, the tag says {version}")
    sections = re.split(r"^## ", (root / "CHANGELOG.md").read_text(), flags=re.M)[1:]
    for section in sections:
        heading, _, body = section.partition("\n")
        if re.match(rf"\[?{re.escape(version)}\]?[\s(]", heading + " ") and body.strip():
            return f"{body.strip()}\n\nUpgrade with `brew upgrade {formula}`, then run `{formula}-install`."
    sys.exit(f"CHANGELOG.md has no notes for {version}")


if __name__ == "__main__":
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    print(notes(Path(sys.argv[1]), sys.argv[2], sys.argv[3]))
