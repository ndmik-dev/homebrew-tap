#!/bin/sh
# Run after publishing a WaneBar release. Review the diff before pushing.
set -eu
cd "$(dirname "$0")"
version=${1:?Usage: ./bump.sh 0.2.2}
printf '%s\n' "$version" | /usr/bin/grep -Ex '[0-9]+\.[0-9]+\.[0-9]+' >/dev/null || exit 2
url="https://github.com/ndmik-dev/wanebar/archive/refs/tags/v$version.tar.gz"
archive=$(mktemp)
trap 'rm -f "$archive"' EXIT
curl -fsSL "$url" -o "$archive"
sha=$(shasum -a 256 "$archive" | cut -d ' ' -f 1)
python3 - "$url" "$sha" <<'PY'
from pathlib import Path
import re, sys
path = Path("Formula/wanebar.rb")
text = path.read_text()
for key, value in zip(("url", "sha256"), sys.argv[1:]):
    text, count = re.subn(rf'^  {key} "[^"]+"$', f'  {key} "{value}"', text, flags=re.M)
    assert count == 1
path.write_text(text)
PY
