#!/bin/sh
# Points a formula at a published release. The bump workflow runs it; by hand, review the diff before pushing.
set -eu
cd "$(dirname "$0")"
usage="Usage: ./bump.sh <formula> <version>, for example ./bump.sh wend 0.2.2"
formula=${1:?$usage}
version=${2:?$usage}
printf '%s\n' "$formula" | grep -Ex '[a-z]+' >/dev/null && [ -f "Formula/$formula.rb" ] || { echo "No formula $formula" >&2; exit 2; }
printf '%s\n' "$version" | grep -Ex '[0-9]+\.[0-9]+\.[0-9]+' >/dev/null || { echo "$usage" >&2; exit 2; }
url="https://github.com/ndmik-dev/$formula/archive/refs/tags/v$version.tar.gz"
archive=$(mktemp)
trap 'rm -f "$archive"' EXIT
curl -fsSL "$url" -o "$archive"
sha=$(shasum -a 256 "$archive" | cut -d ' ' -f 1)
python3 - "Formula/$formula.rb" "$url" "$sha" <<'PY'
from pathlib import Path
import re, sys
path = Path(sys.argv[1])
text = path.read_text()
for key, value in zip(("url", "sha256"), sys.argv[2:]):
    text, count = re.subn(rf'^  {key} "[^"]+"$', f'  {key} "{value}"', text, flags=re.M)
    assert count == 1
path.write_text(text)
PY
