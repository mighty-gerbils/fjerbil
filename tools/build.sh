#!/bin/sh
# build.sh: compiles in the container fjerbil-build (started when it isn't there): .gerbil/bin/fjerb, quick to make and big.
# build.sh static: .static/bin/fjerb, the one to give away: no libraries needed.
# build.sh small: .small/bin/fjerb, the same without the code it never uses (a quarter of an hour, 8 GB of memory), and .small/bin/fjerb-packed, which unpacks itself into memory.
cd "$(dirname "$0")/.." || exit 1
podman container exists fjerbil-build || podman run -d --name fjerbil-build --network host --security-opt label=disable -v "$PWD:$PWD" -w "$PWD" localhost/forgerbil-gerbil:latest sleep infinity >/dev/null
# packages of Gerbil's, at the commits that we were tested with: :clan/git and :clan/pregexp
packages() { for p in gerbil-git=48297a0bebcf85255226a1afee0aa0942674c819 gerbil-pregexp=995b15a16f31f87030091e7e7645eb17b03fe89d; do
  podman exec -e GERBIL_BUILD_CORES=8 -e GERBIL_PATH="$PWD/$1" -e P=${p%=*} -e COMMIT=${p#*=} -w "$PWD" fjerbil-build sh -c '
    d=.packages/$P; [ -d $d ] || git clone -q https://git.cons.io/mighty-gerbils/$P.git $d || exit 1; cd $d
    [ "$(git rev-parse HEAD)" = $COMMIT ] || { git fetch -q origin && git checkout -q $COMMIT; } || exit 1
    gxi build.ss compile' >/dev/null || { echo "could not build $p" >&2; exit 1; }; done; }
case "$1" in
  static) mkdir -p .static; packages .static; rm -f .static/bin/fjerb; exec podman exec -e GERBIL_BUILD_CORES=8 -e GERBIL_PATH="$PWD/.static" -e FJERBIL_STATIC=1 -w "$PWD" fjerbil-build sh -c 'gxi build.ss compile && strip .static/bin/fjerb';;
  small) mkdir -p .small; packages .small; rm -f .small/bin/fjerb*
    # All modules become one C file here. Two of Gerbil's define the same helper there, and one takes a struct from Linux that musl has too.
    podman exec -e GERBIL_PATH="$PWD/.small" -e FJERBIL_STATIC=small -w "$PWD" fjerbil-build sh -c '
      apk add -q linux-headers
      cd /opt/gerbil/v0.19*/lib/static
      grep -q STATX_TYPE std__os__file.scm || sed -i "s/#include <linux\/stat.h>\\\\n/#include <sys\/stat.h>\\\\n#ifndef STATX_TYPE\\\\n#include <linux\/stat.h>\\\\n#endif\\\\n/" std__os__file.scm
      grep -q "ifndef STATX_TYPE" std__os__file.scm || echo "std/os/file has changed" >&2
      for f in std__format__writer.scm std__encoding__json__writer.scm; do grep -q GERBIL_PRINT_FLOAT $f || sed -i "s/^\( *\"\)\(\/\* Gambit sets the x87 FPU .* return r;\\\\n}\)/\1#ifndef GERBIL_PRINT_FLOAT\\\\n#define GERBIL_PRINT_FLOAT\\\\n\2\\\\n#endif/" $f; done; cd - >/dev/null
      gxi build.ss compile && strip .small/bin/fjerb' && ls -l .small/bin/fjerb && exec tools/pack.sh .small/bin/fjerb .small/bin/fjerb-packed;;
  *) packages .gerbil; exec podman exec -e GERBIL_BUILD_CORES=8 -e GERBIL_PATH="$PWD/.gerbil" -w "$PWD" fjerbil-build gxi build.ss compile;;
esac
