# inside.sh, for . : inside COMMAND … runs it where the real fj is: in the container fjerbil-real, or right here when HERE is set and fj is in PATH (test/everywhere.sh)
inside() { if [ -n "$HERE" ]; then (cd "${AT:-$PWD}" && FJERB_HELP=fj "$@"); else podman exec -e FJERB_HELP=fj -w "${AT:-$PWD}" fjerbil-real "$@"; fi; }
