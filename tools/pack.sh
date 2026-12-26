#!/bin/sh
# pack.sh IN OUT: the static program IN as a small one, OUT, that unpacks itself into memory when it starts. A minute, and the image localhost/fjerbil-pack: podman build -t localhost/fjerbil-pack -f Containerfile.pack
set -e
in=$(realpath "$1"); out=$(realpath -m "$2"); cd "$(dirname "$0")/pack"
"${DOCKER:-podman}" run --rm --security-opt label=disable -v "$PWD:/pack:ro" -v "$in:/in/fj:ro" -v "$(dirname "$out"):/out" "${IMAGE:-localhost/fjerbil-pack}" sh /pack/pack.sh /in/fj "/out/$(basename "$out")"
ls -l "$out"
