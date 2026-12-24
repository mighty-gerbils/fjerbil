#!/bin/sh
# build.sh: compiles in the container fjerbil-build (started when it isn't there): .gerbil/bin/fjerb, quick to make and big.
# build.sh static: .static/bin/fjerb, the one to give away: no libraries needed.
# build.sh small: .small/bin/fjerb, the same without the code it never uses (a quarter of an hour, 8 GB of memory), and .small/bin/fjerb-packed, which unpacks itself into memory.
cd "$(dirname "$0")/.." || exit 1
podman container exists fjerbil-build || podman run -d --name fjerbil-build --network host --security-opt label=disable -v "$PWD:$PWD" -w "$PWD" localhost/forgerbil-gerbil:latest sleep infinity >/dev/null
# :std/git, until Gerbil has it: compiled like our own modules, but its package is std
std() { podman exec -e GERBIL_BUILD_CORES=8 -e GERBIL_PATH="$PWD/$1" -e S="$PWD/$1/lib/static" -w "$PWD/vendor/std" fjerbil-build sh -c '
    G=$(ls -d /opt/gerbil/v0.19*); [ -f $G/lib/std/git.ssi ] && exit
    gxi build.ss compile || exit 1
    # object files: Gerbil has them ready for its own modules, and takes these for some
    cd $S; for m in std__git*.scm; do m=${m%.scm}; [ $m.o -nt $m.scm ] || echo $m; done | xargs -r -P 8 -I M sh -c "gsc -c -o M.c M.scm && gsc -obj -cc-options \"-Os -fno-asynchronous-unwind-tables -fno-unwind-tables\" -o M.o M.c"' >/dev/null || exit 1; }
case "$1" in
  static) mkdir -p .static; std .static; rm -f .static/bin/fjerb; exec podman exec -e GERBIL_BUILD_CORES=8 -e GERBIL_PATH="$PWD/.static" -e FJERBIL_STATIC=1 -w "$PWD" fjerbil-build sh -c 'gxi build.ss compile && strip .static/bin/fjerb';;
  small) mkdir -p .small; std .small; rm -f .small/bin/fjerb*
    # All modules become one C file here, and two of Gerbil's define the same helper: both ask whether it's there, neither says that it is.
    podman exec -e GERBIL_PATH="$PWD/.small" -e FJERBIL_STATIC=small -w "$PWD" fjerbil-build sh -c '
      apk add -q linux-headers
      sed -i "s/#ifndef ___GERBIL_FFI_RELEASE_PKEY\\\\n\\(static\\)/#ifndef ___GERBIL_FFI_RELEASE_PKEY\\\\n#define ___GERBIL_FFI_RELEASE_PKEY\\\\n\\1/" /opt/gerbil/v0.19*/lib/static/std__crypto__libcrypto.scm /opt/gerbil/v0.19*/lib/static/std__net__ssl__libssl.scm
      gxi build.ss compile && strip .small/bin/fjerb' && ls -l .small/bin/fjerb && exec tools/pack.sh .small/bin/fjerb .small/bin/fjerb-packed;;
  *) std .gerbil; exec podman exec -e GERBIL_BUILD_CORES=8 -e GERBIL_PATH="$PWD/.gerbil" -w "$PWD" fjerbil-build gxi build.ss compile;;
esac
