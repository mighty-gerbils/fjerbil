#!/bin/sh
# gambit.sh FOLDER: Gambit's runtime, ready to be compiled for one program by less.py, for size: no interpreter and REPL (gambit-less.py), no C entries, -Os, no unwind tables, not position independent. For Linux, inside the image that we compile in; it has to be the same Gambit as there, with the same options but for these.
# gambit.sh -c FOLDER: the same with all that configure needs, for other processors (tools/cross/gambit.sh).
set -e
here=$(cd "$(dirname "$0")"; pwd)
cross=; [ "$1" != -c ] || { cross=1; shift; }
out=$1; work=$(mktemp -d); cd "$work"
v=0.19; sum=be3a05dca0c354d45171256ae23c87b23911a350b17f1ee8fe0cca1e74a592de
case "$(gxi --version)" in "Gerbil v$v on "*) ;; *) echo "gambit.sh is for Gerbil v$v" >&2; exit 1;; esac
curl -sSfL --retry 5 --retry-all-errors --retry-delay 20 -o gerbil.tar.gz "https://git.cons.io/mighty-gerbils/gerbil/releases/download/v$v/gerbil-v$v.tar.gz"
echo "$sum  gerbil.tar.gz" | sha256sum -c -
mkdir g; tar xzf gerbil.tar.gz -C g; cd g/*/src/gambit
home=$(gxi -e '(begin (display (gerbil-home)) (newline))')
gsc -e '(begin (display (configure-command-string)) (newline))' | sed "s/'--enable-targets=js'//" > ours.sh; cat ours.sh
[ -z "$FJERBIL_HOST" ] || echo "$(cat ours.sh) --host=$FJERBIL_HOST CC=$CC" > ours.sh   # for another machine: tools/bsd-arm64.sh
sh ours.sh > configured 2>&1 || { tail -20 configured; exit 1; }
cmp include/gambit.h "$home/include/gambit.h" || { echo "another gambit.h than the image's" >&2; exit 1; }
cp include/stamp-release.h include/stamp.h
cp "$(readlink -f "$(command -v gsc)")" gsc-boot   # the compiler is there already: no bootstrap
rts=${GAMBIT_C:--O2}   # for what is written in C: memory, files, starting. -Os saves 16 KB more, and rendering Markdown took 20% longer
cd lib; rm -f _*.c _*.o
sed 's/-fPIC//g; s/ -f -c / -f -c -no-c-entries /; s/^FLAGS_OPT = .*/FLAGS_OPT = -Os -fno-gcse -fno-pie -fno-asynchronous-unwind-tables -fno-unwind-tables -ffunction-sections -fdata-sections/; s/^FLAGS_OPT_RTS = .*/FLAGS_OPT_RTS = '"$rts"' -fno-pie -fno-asynchronous-unwind-tables -fno-unwind-tables -ffunction-sections -fdata-sections/' makefile > makefile.small
grep -n "^FLAGS_O" makefile.small
[ -z "$DRY" ] || { make -n -f makefile.small RC=: libgambit.a | cut -c1-400 | grep "gsc-boot\|gcc" | sed -n '1,3p;11,16p'; exit 0; }
python3 "$here/gambit-less.py" .
[ -n "$cross" ] || make -f makefile.small -j"$(getconf _NPROCESSORS_ONLN)" RC=: $(sed -n 's/^NORMAL_O = //p' makefile.small) > made 2>&1 || { tail -40 made; exit 1; }
cd ..; mkdir -p "$out"; if [ -n "$cross" ]; then tail -1 ours.sh > configured-as; cp -r . "$out/"; else cp -r bin include lib gsc-boot "$out/"; fi
python3 -c 'import sys; sys.path.insert(0, sys.argv[1]); import less; less.shake_runtime(None, sys.argv[2])' "$here" "$out"
rm -f "$out"/lib/_*.c; ls "$out/lib"; du -sh "$out"
