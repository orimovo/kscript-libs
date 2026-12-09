#!/usr/bin/env bash
# Prints "<name> <version>" for every library and provider: a provider's VERSION file, a library's library.version
# in its kscript.json. Each is released as the tag <name>/v<version> (README "Versions").
set -euo pipefail
cd "$(dirname "$0")/../.."
for dir in providers/*/; do
  [ -f "$dir/VERSION" ] && echo "$(basename "$dir") $(tr -d '[:space:]' < "$dir/VERSION")"
done
for manifest in libraries/*/kscript.json; do
  [ -f "$manifest" ] || continue
  python3 - "$manifest" <<'PY'
import json, re, sys
text = re.sub(r"/\*.*?\*/|//[^\n]*", "", open(sys.argv[1]).read(), flags=re.S)
data = json.loads(re.sub(r",(\s*[}\]])", r"\1", text))
print(data["name"], data["library"]["version"])
PY
done
