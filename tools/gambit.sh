#!/bin/sh
# gambit.sh FILE: Gambit's runtime library, libgambit.a, made for size: no C entries, -Os, no unwind tables, not position independent. For Linux, inside the image that we compile in; it has to be the same Gambit as there, with the same options but for these.
# gambit.sh -c FOLDER: only its C, made from Scheme, and the rest of its source: for other processors (tools/cross/gambit.sh).
set -e
only=; [ "$1" != -c ] || { only=1; shift; }
out=$1; work=$(mktemp -d); cd "$work"
v=0.19; sum=be3a05dca0c354d45171256ae23c87b23911a350b17f1ee8fe0cca1e74a592de
case "$(gxi --version)" in "Gerbil v$v on "*) ;; *) echo "gambit.sh is for Gerbil v$v" >&2; exit 1;; esac
curl -sSfL --retry 5 --retry-all-errors --retry-delay 20 -o gerbil.tar.gz "https://git.cons.io/mighty-gerbils/gerbil/releases/download/v$v/gerbil-v$v.tar.gz"
echo "$sum  gerbil.tar.gz" | sha256sum -c -
mkdir g; tar xzf gerbil.tar.gz -C g --strip-components=1; cd g/src/gambit
home=$(gxi -e '(begin (display (gerbil-home)) (newline))')
gsc -e '(begin (display (configure-command-string)) (newline))' | sed "s/'--enable-targets=js'//" > ours.sh; cat ours.sh
sh ours.sh > configured 2>&1 || { tail -20 configured; exit 1; }
cmp include/gambit.h "$home/include/gambit.h" || { echo "another gambit.h than the image's" >&2; exit 1; }
cp include/stamp-release.h include/stamp.h
cp "$(readlink -f "$(command -v gsc)")" gsc-boot   # the compiler is there already: no bootstrap
rts=${GAMBIT_C:--O2}   # for what is written in C: memory, files, starting. -Os saves 16 KB more, and rendering Markdown took 20% longer
cd lib; rm -f _*.c
sed 's/-fPIC//g; s/ -f -c / -f -c -no-c-entries /; s/^FLAGS_OPT = .*/FLAGS_OPT = -Os -fno-gcse -fno-pie -fno-asynchronous-unwind-tables -fno-unwind-tables -ffunction-sections -fdata-sections/; s/^FLAGS_OPT_RTS = .*/FLAGS_OPT_RTS = '"$rts"' -fno-pie -fno-asynchronous-unwind-tables -fno-unwind-tables -ffunction-sections -fdata-sections/' makefile > makefile.small
grep -n "^FLAGS_O" makefile.small
[ -z "$DRY" ] || { make -n -f makefile.small RC=: libgambit.a | cut -c1-400 | grep "gsc-boot\|gcc" | sed -n '1,3p;11,16p'; exit 0; }
if [ -n "$only" ]; then
  make -f makefile.small -j"$(getconf _NPROCESSORS_ONLN)" RC=: _gambit.c > made 2>&1 || { tail -40 made; exit 1; }
  cd ..; rm gsc-boot; tail -1 ours.sh > configured-as; mkdir -p "$out"; cp -a . "$out"; ls -l "$out"/lib/_*.c; exit
fi
make -f makefile.small -j"$(getconf _NPROCESSORS_ONLN)" RC=: libgambit.a > made 2>&1 || { tail -40 made; exit 1; }
cp libgambit.a "$out"; ls -l "$home/lib/libgambit.a" "$out"; size -t "$home/lib/libgambit.a" | tail -1; size -t "$out" | tail -1
