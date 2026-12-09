#!/usr/bin/env bash
# Tags every library and provider whose version has no tag yet, at the commit being released, and pushes the new
# tags. kscript lib add <name> or kscript provider add <name> installs the newest of them. A tag is never moved: projects pin the commit it named.
set -euo pipefail
cd "$(dirname "$0")/../.."
git fetch --quiet --tags origin
made=()
while read -r name version; do
  tag="$name/v$version"
  if git rev-parse --quiet --verify "refs/tags/$tag" > /dev/null; then continue; fi
  git tag "$tag" HEAD
  made+=("$tag")
done < <(.github/scripts/versions.sh)
if [ ${#made[@]} -eq 0 ]; then echo "Nothing to release: every version is already tagged."; exit 0; fi
git push --quiet origin "${made[@]/#/refs/tags/}"
printf 'Released %s\n' "${made[@]}"
