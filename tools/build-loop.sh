#!/bin/sh
# build-loop.sh: builds, and shows only what matters of an error
cd "$(dirname "$0")/.." && tools/build.sh "$@" 2>&1 | grep -v "^ *$" | grep -A7 "ERROR\|rror:\|Unbound\|WARNING" | cut -c1-300 | head -${LINES_MAX:-14}
