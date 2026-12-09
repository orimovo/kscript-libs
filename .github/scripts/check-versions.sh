#!/usr/bin/env bash
# On a pull request: a library or provider whose files changed, but whose version is already released, ships nothing
# until its version is raised. Warns (a README fix needs no release), naming the file to change.
set -uo pipefail
cd "$(dirname "$0")/../.."
base=${1:?base commit}
git fetch --quiet --tags origin
while read -r name version; do
  dir=providers/$name; file=$dir/VERSION
  [ -d "$dir" ] || { dir=libraries/$name; file="$dir/kscript.json (library.version)"; }
  git diff --quiet "$base" -- "$dir" && continue
  if git rev-parse --quiet --verify "refs/tags/$name/v$version" > /dev/null; then
    echo "::warning file=$dir::$name changed, but $version is already released. Raise its version in $file to release the change."
  else
    echo "$name will be released as $name/v$version."
  fi
done < <(.github/scripts/versions.sh)
