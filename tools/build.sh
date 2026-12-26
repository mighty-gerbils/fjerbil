#!/bin/sh
# build.sh: compiles in the container fjerbil-build (started when it isn't there): .gerbil/bin/fjerb, quick to make and big.
# build.sh static: .static/bin/fjerb: no libraries needed.
# build.sh small: .small/bin/fjerb, the same without the code it never uses (a quarter of an hour, 8 GB of memory), and .small/bin/fjerb-packed, the one to give away, which unpacks itself into memory. GitHub makes it too, and for other machines: .github/workflows/build.yml.
cd "$(dirname "$0")/.." || exit 1
podman container exists fjerbil-build || podman run -d --name fjerbil-build --network host --security-opt label=disable -v "$PWD:$PWD" -w "$PWD" localhost/forgerbil-gerbil:latest sleep infinity >/dev/null
podman exec -e GERBIL_BUILD_CORES="${GERBIL_BUILD_CORES:-8}" -w "$PWD" fjerbil-build tools/compile.sh "$1" || exit 1
[ "$1" != small ] || exec tools/pack.sh .small/bin/fjerb .small/bin/fjerb-packed
