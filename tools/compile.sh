#!/bin/sh
# compile.sh [static|small|c]: compiles where Gerbil is installed: in the container (tools/build.sh starts it), on GitHub's machines, on a Mac.
# Without a word: .gerbil/bin/fjerb. static, small: see tools/build.sh.
# FJERBIL_SSL names a folder with our own static OpenSSL (tools/openssl.sh): smaller than Alpine's. On a Mac, where a program always needs the system's own libraries, it needs no others then.
set -e
cd "$(dirname "$0")/.."
case "$1" in static|small) out=.$1; export FJERBIL_STATIC=$1;; c) out=.c; export FJERBIL_STATIC=small;; *) out=.gerbil;; esac
export GERBIL_PATH="$PWD/$out" GERBIL_BUILD_CORES="${GERBIL_BUILD_CORES:-4}"
mac=; [ "$(uname)" = Darwin ] && mac=1
linux=; [ "$(uname)" = Linux ] && linux=1
mkdir -p $out; rm -f $out/bin/fjerb*
lib=$(gxi -e '(begin (display (path-expand "lib/static" (gerbil-home))) (newline))')
change() { sed "$1" "$2" > "$out/changed"; cat "$out/changed" > "$2"; rm "$out/changed"; }   # sed -i differs between systems

if [ -z "$mac" ] && [ -n "$FJERBIL_SSL" ]; then export CPATH="$FJERBIL_SSL/include" LIBRARY_PATH="$FJERBIL_SSL/lib"; fi
if [ -n "$mac" ] && [ -n "$FJERBIL_SSL" ]; then   # Gerbil's modules name the folder of their own OpenSSL, which is a shared one
  for f in "$lib"/*.ldd; do if grep -q '"-L[^"]*openssl' "$f"; then change "s|\"-L[^\"]*openssl[^\"]*\"|\"-L$FJERBIL_SSL/lib\"|g" "$f"; fi; done
fi

# :clan/git, a package, at the commit that we were tested with
commit=4e71956efb4da39ce03580a6882e47f6c2ce7209; d=.packages/gerbil-git
try() { "$@" || { sleep 20; "$@"; } || { sleep 60; "$@"; }; }   # a server that doesn't answer for a moment
[ -d $d ] || try git clone -q https://git.cons.io/mighty-gerbils/gerbil-git.git $d
(cd $d; [ "$(git rev-parse HEAD)" = $commit ] || { try git fetch -q origin && git checkout -q $commit; }
  p=../../tools/cross/gerbil-git.patch; [ "$1" != c ] || git apply -R --check $p 2>/dev/null || git apply $p   # for 32 bits
  gxi build.ss compile >/dev/null) || { echo "could not build :clan/git" >&2; exit 1; }

if [ "$FJERBIL_STATIC" = small ]; then
  # All modules become one C file here. Two of Gerbil's define the same helper there, and one takes a struct from Linux that musl has too.
  f=$lib/std__os__file.scm
  if [ -z "$mac" ]; then
    command -v apk >/dev/null && apk add -q linux-headers
    [ -z "$linux" ] || grep -q STATX_TYPE "$f" || change 's/#include <linux\/stat.h>\\n/#include <sys\/stat.h>\\n#ifndef STATX_TYPE\\n#include <linux\/stat.h>\\n#endif\\n/' "$f"
    [ -z "$linux" ] || grep -q "ifndef STATX_TYPE" "$f" || echo "std/os/file has changed" >&2
    # C's unwind tables: our own code has none, by an option in build.ss, but these libraries do: 1 MB, for C++ and debuggers
    [ "$(uname)" = OpenBSD ] ||   # its objcopy is of 2006, and breaks them
    for f in "$lib/../libgambit.a" $FJERBIL_ROOT/usr/lib/libc.a $FJERBIL_ROOT/usr/lib/libz.a $FJERBIL_ROOT/usr/lib/libssl.a $FJERBIL_ROOT/usr/lib/libcrypto.a; do [ ! -f "$f" ] || objcopy --remove-section .eh_frame "$f"; done
  fi
  for f in "$lib/std__format__writer.scm" "$lib/std__encoding__json__writer.scm"; do
    grep -q GERBIL_PRINT_FLOAT "$f" || change 's/^\( *"\)\(\/\* Gambit sets the x87 FPU .* return r;\\n}\)/\1#ifndef GERBIL_PRINT_FLOAT\\n#define GERBIL_PRINT_FLOAT\\n\2\\n#endif/' "$f"
    grep -q GERBIL_PRINT_FLOAT "$f" || echo "$f has changed" >&2
  done
fi
if [ "$FJERBIL_STATIC" = small ]; then   # less.py sees the whole program before gsc does, and leaves out what it can't use. With FJERBIL_GAMBIT, a folder made by tools/gambit.sh, of Gambit's runtime too
  bin=$(cd "$lib/../../bin"; pwd); command -v apk >/dev/null && apk add -q python3
  if [ -x "$bin/gsc" ]; then export FJERBIL_GSC="$bin/gsc"; fi
  cc=$(sed -n 's/^C_COMPILER="\([^" ]*\)"$/\1/p' "$bin/gambuild-C" 2>/dev/null || true); [ -z "$cc" ] || export GERBIL_GCC="${GERBIL_GCC:-$cc}"
  export FJERBIL_LIBGAMBIT="$lib/../libgambit.a" GERBIL_GSC="$PWD/tools/less.py"
  if [ "$1" = c ]; then   # nothing is compiled or linked: the C is kept instead
    rm -rf .c/c; mkdir -p .c/c; export FJERBIL_C="$PWD/.c/c" REAL_GSC="${FJERBIL_GSC:-$(command -v gsc)}" FJERBIL_GSC="$PWD/tools/cross/keep-c" GERBIL_GCC="$PWD/tools/cross/keep-ld"
    gxi build.ss compile; ls -l .c/c; exit
  fi
fi
gxi build.ss compile
if [ -n "$1" ]; then
  strip $out/bin/fjerb
  [ -z "$mac" ] || { codesign -f -s - $out/bin/fjerb; codesign -v $out/bin/fjerb; }   # strip breaks the signature, and an arm64 Mac runs nothing without one
fi
ls -l $out/bin/fjerb
