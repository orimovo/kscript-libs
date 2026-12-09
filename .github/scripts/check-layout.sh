#!/usr/bin/env bash
# Checks the repository's layout (README "Layout"): every library and provider has a README and tests, names are
# unique across libraries/ and providers/, manifests match their folders, and docs install by bare name.
set -uo pipefail
cd "$(dirname "$0")/../.."
problems=0
fail() { echo "::error file=$1::$2"; problems=$((problems + 1)); }

semver='^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-[0-9A-Za-z-]+(\.[0-9A-Za-z-]+)*)?$'
declare -A seen
for dir in libraries/*/ providers/*/; do
  [ -d "$dir" ] || continue
  dir=${dir%/}
  name=${dir#*/}
  kind=${dir%%/*}
  if [ -n "${seen[$name]:-}" ]; then fail "$dir" "$name is in both ${seen[$name]} and $dir: one repository can't publish a library and a provider with the same name."; fi
  seen[$name]=$dir
  [[ "$name" =~ ^[a-z0-9][a-z0-9-]*$ ]] || fail "$dir" "Name folders in lower-case words joined by hyphens: $name."
  [ -f "$dir/README.md" ] || fail "$dir" "$dir has no README.md."
  ls tests/"$name"/*.test.kscript > /dev/null 2>&1 || fail "$dir" "$dir has no tests: add tests/$name/<something>.test.kscript."
  if [ "$kind" = providers ]; then
    [ -f "$dir/$name.kscript" ] || fail "$dir" "A provider is one script named for its folder: $dir/$name.kscript."
    # Its version, released as the tag <name>/v<version> when it lands on main (README "Versions").
    if [ ! -f "$dir/VERSION" ]; then fail "$dir" "$dir has no VERSION file: its version, such as 1.0.0."
    elif ! grep -qE "$semver" "$dir/VERSION" || [ "$(wc -l < "$dir/VERSION")" -gt 1 ]; then
      fail "$dir/VERSION" "VERSION holds one version, such as 1.2.0: $(head -c 80 "$dir/VERSION")"
    fi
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
version = library.get("version")
if not version: errors.append('no "library.version"')
elif not re.fullmatch(r"(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-[0-9A-Za-z-]+(\.[0-9A-Za-z-]+)*)?", str(version)):
    errors.append(f'"library.version" {version!r} is not a version such as 1.2.0')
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
# A version after the name (kscript lib add isolink-connect@0.3.0, kscript provider add docker@1.2.0) is fine, and so is
# a provider's namespace (kscript provider add kscript/docker).
while IFS=: read -r file line _; do
  fail "$file" "line $line installs from a named repository (owner/repo@name or a GitHub URL). Write kscript lib add <name> or kscript provider add <name>."
done < <(grep -rnE 'kscript lib add [^ `]*(/[^ `]*@|github\.com/)|kscript provider add [^ `]*github\.com/' --include='*.md' --include='*.kscript' . || true)

if [ "$problems" -gt 0 ]; then echo "$problems layout problem(s)."; exit 1; fi
echo "Layout is fine: ${#seen[@]} libraries and providers."
