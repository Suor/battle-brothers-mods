#!/bin/bash
# Syncs a zip to the files listed on stdin and stamps it with its build: the game keeps it in ::_HackflowBuilds and logs it.
#     <list> | stamp_build.sh <zip> <sources...>     run from the mod's git checkout
set -e
zip=$1; shift
id=$(basename "$zip" _TMP.zip)
# The game takes all after the first dot for the extension
stamp="scripts/!mods_preload/zz_build_${id//./_}.nut"
dir=$(mktemp -d)
trap 'rm -r "$dir"' EXIT
mkdir -p "$dir/$(dirname "$stamp")"

old=$(unzip -p "$zip" "$stamp" 2>/dev/null) || old=
out=$(zip --filesync -r -@ "$zip")
changes=$(grep -vxF -e "deleting: $stamp" -e "Archive is current" <<< "$out") || true
# An unchanged zip keeps its build: filesync drops the stamp, as no source has it
if [[ -n $old && -z $changes ]]; then
    printf '%s\n' "$old" > "$dir/$stamp"
    (cd "$dir" && zip -q "$zip" "$stamp")
    echo "Archive is current"
    exit
fi
[[ -n $changes ]] && echo "$changes"

build=tmp.$(date +%Y%m%d.%H%M)
# Some vendored mods are no git checkouts: the time alone tells their builds apart
if hash=$(git rev-parse --short HEAD 2>/dev/null); then
    dirty=$(git diff --quiet HEAD -- "$@" && [ -z "$(git ls-files --others --exclude-standard -- "$@")" ] || echo -dirty)
    build=$build.$hash$dirty
fi
printf 'if (!("_HackflowBuilds" in getroottable())) ::_HackflowBuilds <- {};\n::_HackflowBuilds["%s"] <- "%s";\n::logInfo("%s build %s");\n' \
    "$id" "$build" "$id" "$build" > "$dir/$stamp"
(cd "$dir" && zip -q "$zip" "$stamp")
echo "Build $build"
