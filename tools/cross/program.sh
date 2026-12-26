#!/bin/sh
# program.sh C GAMBIT SSL OUT: the program for $ARCH of the C of tools/compile.sh c, Gambit's runtime (gambit.sh) and OpenSSL
set -e
here=$(cd "$(dirname "$0")" && pwd); . "$here/env.sh"; c=$1 gambit=$2 ssl=$3 out=$4; . "$gambit/options"; FLAGS_OBJ=$(echo "$FLAGS_OBJ" | sed "s/-fPIC//")
work=$(mktemp -d)
while read -r o; do case "$o" in -I*/static*) ;; *) set -- "$@" $o;; esac; done < "$c/cc-options"; shift 4   # its folders are those of the image
echo "$*" "$FLAGS_OBJ" "$DEFS_OBJ"
for f in fjerb_ fjerb; do "$here/cc" -O1 -fexpensive-optimizations -fno-gcse $FLAGS_OBJ $DEFS_OBJ -I"$gambit" -I"$ssl/include" "$@" -w -c -o "$work/$f.o" "$c/$f.c"; done
s=$SYSROOT/usr/lib; mkdir "$work/l"; cp "$gambit/libgambit.a" "$ssl"/lib/lib*.a "$s/libz.a" "$work/l"; cp -a "$SYSROOT" "$work/sys"; export SYSROOT=$work/sys
for f in "$work"/l/*.a "$SYSROOT/usr/lib/libc.a"; do "$CROSS-objcopy" --remove-section .eh_frame "$f"; done   # C's unwind tables, as in tools/compile.sh
"$here/cc" -w -o "$out" "$work/fjerb.o" "$work/fjerb_.o" -Wl,--gc-sections -L"$work/l" -lgambit -lssl -lcrypto -lz -lm
"$CROSS-strip" "$out"; ls -l "$out"; rm -r "$work"
