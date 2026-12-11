#!/bin/bash
# Adds a build stamp to an installed zip: the game keeps it in ::_HackflowBuilds and logs it.
#     stamp_build.sh <zip> <sources...>     run from the mod's git checkout
set -e
zip=$1; shift
id=$(basename "$zip" _TMP.zip)
build=tmp.$(date +%Y%m%d.%H%M)
# Some vendored mods are no git checkouts: the time alone tells their builds apart
if hash=$(git rev-parse --short HEAD 2>/dev/null); then
    dirty=$(git diff --quiet HEAD -- "$@" && [ -z "$(git ls-files --others --exclude-standard -- "$@")" ] || echo -dirty)
    build=$build.$hash$dirty
fi
# The game takes all after the first dot for the extension
stamp="scripts/!mods_preload/zz_build_${id//./_}.nut"
dir=$(mktemp -d)
mkdir -p "$dir/$(dirname "$stamp")"
printf 'if (!("_HackflowBuilds" in getroottable())) ::_HackflowBuilds <- {};\n::_HackflowBuilds["%s"] <- "%s";\n::logInfo("%s build %s");\n' \
    "$id" "$build" "$id" "$build" > "$dir/$stamp"
(cd "$dir" && zip -q "$zip" "$stamp")
rm -r "$dir"
echo "Build $build"
