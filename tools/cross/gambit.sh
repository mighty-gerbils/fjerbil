#!/bin/sh
# gambit.sh SOURCE FOLDER: Gambit's runtime for $ARCH: FOLDER/libgambit.a, gambit.h, and options: those that Gambit compiles C with.
# SOURCE is what tools/gambit.sh leaves when it has made the C from Scheme, which is the same for every processor. The options for configure are the image's own.
set -e
here=$(cd "$(dirname "$0")" && pwd); . "$here/env.sh"; src=$(realpath "$1"); out=$(realpath -m "$2"); work=$(mktemp -d); cp -a "$src/." "$work"; cd "$work"; mkdir -p "$out"
size="-fno-pie -fno-asynchronous-unwind-tables -fno-unwind-tables -ffunction-sections -fdata-sections"
eval "set -- $(sed 's/^[^ ]* //' configured-as)"   # without the word ./configure
[ $tco = yes ] || { for a in "$@"; do shift; [ "$a" = --enable-trust-c-tco ] || set -- "$@" "$a"; done; set -- "$@" --disable-trust-c-tco; }
echo "configure $* --build=x86_64-pc-linux-gnu --host=$host"
./configure "$@" CC="$here/cc" --build=x86_64-pc-linux-gnu --host="$host" > configured 2>&1 || { tail -20 configured; exit 1; }
cp include/stamp-release.h include/stamp.h
# what configure found out about the compiler, for the program too
awk -F= '{ sub(/^ */, "") } /^(CORCXXFLAGS_GAMBUILD|FLAGS_OBJ|DEFS_OBJ)=/ && !seen[$1]++' bin/gambuild-C.unix > "$out/options"; cat "$out/options"
cd lib; touch _*.c; sleep 1; touch _gambit.c   # made last, from the others: older than one of them, make would want the compiler
sed "s/-fPIC//g; s/^FLAGS_OPT = .*/FLAGS_OPT = -Os -fno-gcse $size/; s/^FLAGS_OPT_RTS = .*/FLAGS_OPT_RTS = ${GAMBIT_C:--O2} $size/" makefile > makefile.small
make -f makefile.small -j"$(getconf _NPROCESSORS_ONLN)" RC=: AR="$CROSS-ar" RANLIB="$CROSS-ranlib" libgambit.a > made 2>&1 || { tail -40 made; exit 1; }
cp libgambit.a ../include/gambit.h "$out"; ls -l "$out"; cd /; rm -r "$work"
