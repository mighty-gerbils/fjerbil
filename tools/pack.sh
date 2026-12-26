#!/bin/sh
# pack.sh IN OUT: the static program IN as a small one, OUT, that unpacks itself into memory when it starts
set -e
in=$(realpath "$1"); out=$(realpath -m "$2"); cd "$(dirname "$0")/pack"
"${DOCKER:-podman}" run --rm --security-opt label=disable -v "$PWD:/pack:ro" -v "$in:/in/fj:ro" -v "$(dirname "$out"):/out" localhost/fjerbil-pack sh -ec '
  cd /tmp; cp /pack/stub.c /pack/packed.S .; zstd -q --ultra -22 --long=27 /in/fj -o fj.zst 2>/dev/null || zstd -q --ultra -22 /in/fj -o fj.zst
  gcc -Os -s -static -no-pie -ffunction-sections -Wl,--gc-sections -Wl,-z,noseparate-code -Wl,--build-id=none stub.c packed.S -lzstd -o "/out/'"$(basename "$out")"'"'
ls -l "$out"
