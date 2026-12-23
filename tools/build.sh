#!/bin/sh
# build.sh: compiles in the container fjerbil-build (started when it isn't there): .gerbil/bin/fj, quick to make and big.
# build.sh static: .static/bin/fj, the one to give away: no libraries needed.
cd "$(dirname "$0")/.." || exit 1
podman container exists fjerbil-build || podman run -d --name fjerbil-build --network host --security-opt label=disable -v "$PWD:$PWD" -w "$PWD" localhost/forgerbil-gerbil:latest sleep infinity >/dev/null
case "$1" in
  static) mkdir -p .static; rm -f .static/bin/fj; exec podman exec -e GERBIL_BUILD_CORES=8 -e GERBIL_PATH="$PWD/.static" -e FJERBIL_STATIC=1 -w "$PWD" fjerbil-build sh -c 'gxi build.ss compile && strip .static/bin/fj';;
  *) exec podman exec -e GERBIL_BUILD_CORES=8 -e GERBIL_PATH="$PWD/.gerbil" -w "$PWD" fjerbil-build gxi build.ss compile;;
esac
