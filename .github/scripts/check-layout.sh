#!/usr/bin/env bash
# Checks the repository's layout (README "Layout"): every library and provider has a README and tests, names are
# unique across libraries/ and providers/, manifests match their folders, and docs install by bare name.
set -uo pipefail
cd "$(dirname "$0")/../.."
problems=0
fail() { echo "::error file=$1::$2"; problems=$((problems + 1)); }

declare -A seen
for dir in libraries/*/ providers/*/; do
  [ -d "$dir" ] || continue
  dir=${dir%/}
  name=${dir#*/}
  kind=${dir%%/*}
  if [ -n "${seen[$name]:-}" ]; then fail "$dir" "$name is in both ${seen[$name]} and $dir: kscript lib add $name must find one."; fi
  seen[$name]=$dir
  [[ "$name" =~ ^[a-z0-9][a-z0-9-]*$ ]] || fail "$dir" "Name folders in lower-case words joined by hyphens: $name."
  [ -f "$dir/README.md" ] || fail "$dir" "$dir has no README.md."
  ls tests/"$name"/*.test.kscript > /dev/null 2>&1 || fail "$dir" "$dir has no tests: add tests/$name/<something>.test.kscript."
  if [ "$kind" = providers ]; then
    [ -f "$dir/$name.kscript" ] || fail "$dir" "A provider is one script named for its folder: $dir/$name.kscript."
  else
    manifest="$dir/kscript.json"
    if [ ! -f "$manifest" ]; then fail "$dir" "$dir has no kscript.json (name, library.version, library.entry)."; continue; fi
    python3 - "$manifest" "$name" <<'PY' || problems=$((problems + 1))
import json, os, re, sys
path, name = sys.argv[1], sys.argv[2]
text = re.sub(r"/\*.*?\*/|//[^\n]*", "", open(path).read(), flags=re.S)
data = json.loads(re.sub(r",(\s*[}\]])", r"\1", text))
library = data.get("library") or {}
errors = []
if data.get("name") != name: errors.append(f'"name" is {data.get("name")!r}, not the folder name {name!r}')
if not library.get("version"): errors.append('no "library.version"')
entry = library.get("entry")
if not entry or not os.path.isfile(os.path.join(os.path.dirname(path), entry)): errors.append(f'"library.entry" {entry!r} is not a file in the library')
for error in errors: print(f"::error file={path}::{error}")
sys.exit(1 if errors else 0)
PY
  fi
done

for dir in tests/*/ examples/*/; do
  [ -d "$dir" ] || continue
  name=$(basename "$dir")
  [ -n "${seen[$name]:-}" ] || fail "$dir" "$dir is for $name, which isn't in libraries/ or providers/."
done

# Install by name: the repositories a library comes from are listed once, in KScript's library-sources.json.
while IFS=: read -r file line _; do
  fail "$file" "line $line installs from a named repository (owner/repo@name or a GitHub URL). Write kscript lib add <name>."
done < <(grep -rnE 'kscript lib add [^ `]*(@|github\.com/)' --include='*.md' --include='*.kscript' . || true)

if [ "$problems" -gt 0 ]; then echo "$problems layout problem(s)."; exit 1; fi
echo "Layout is fine: ${#seen[@]} libraries and providers."
