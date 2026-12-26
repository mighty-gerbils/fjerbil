#!/bin/sh
# program, step, bytes, seconds to compile, start in ms (the median of 21)
set -u
apk add -q linux-headers zstd zstd-dev zstd-static xz python3 upx >/dev/null 2>&1 || apk add -q linux-headers zstd zstd-dev zstd-static xz python3
lib=$(gxi -e '(begin (display (path-expand "lib/static" (gerbil-home))) (newline))')
sed -i 's/#include <linux\/stat.h>\\n/#include <sys\/stat.h>\\n#ifndef STATX_TYPE\\n#include <linux\/stat.h>\\n#endif\\n/' $lib/std__os__file.scm
for f in $lib/std__format__writer.scm $lib/std__encoding__json__writer.scm; do sed -i 's/^\( *"\)\(\/\* Gambit sets the x87 FPU .* return r;\\n}\)/\1#ifndef GERBIL_PRINT_FLOAT\\n#define GERBIL_PRINT_FLOAT\\n\2\\n#endif/' $f; done
p=$1; mkdir -p out
start() { python3 - "$1" <<'P'
import subprocess, sys, time, statistics
t = []
for _ in range(21):
    a = time.perf_counter(); subprocess.run([sys.argv[1]], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL); t.append(time.perf_counter() - a)
print(round(statistics.median(t) * 1000, 1))
P
}
row() { echo "ROW $p | $1 | $(stat -c %s "$2") | $3 | $(start "$2")"; }
check() { case $p in hello) ./out/$1 | grep -q "hello" && echo "$1 runs";; fetch) SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt ./out/$1 https://api.github.com/repos/gambit/gambit;; esac; }
make() { n=$1; what=$2; shift 2; a=$(date +%s); if gxc -exe "$@" -o out/$n $p.ss > out/$n.log 2>&1; then row "$what" out/$n $(( $(date +%s) - a )); check $n; else echo "ROW $p | $what | FAILED"; tail -5 out/$n.log; fi; }
case $2 in
 plain) make dyn "gxc -exe"; make static "-static" -static; cp out/static out/s; strip out/s; row "strip" out/s 0;;
 full) make full "-full-program-optimization" -static -full-program-optimization; strip out/full; row "strip" out/full 0;;
 noentries) make ne "no C entries" -static -full-program-optimization -gsc-flag -no-c-entries; strip out/ne; row "strip" out/ne 0;;
 os) make os "-Os" -static -full-program-optimization -gsc-flag -no-c-entries -cc-options "-Os"; strip out/os; row "strip" out/os 0;;
 unwind) make uw "no unwind tables" -static -full-program-optimization -gsc-flag -no-c-entries -cc-options "-Os -fno-asynchronous-unwind-tables -fno-unwind-tables"; strip out/uw; row "strip" out/uw 0;;
 all|libs) if [ $2 = libs ]; then for f in $lib/../libgambit.a /usr/lib/libc.a /usr/lib/libz.a /usr/lib/libssl.a /usr/lib/libcrypto.a; do objcopy --remove-section .eh_frame $f; done; echo "ROW $p | (libraries without unwind tables) |"; fi
  make all "no pie" -static -full-program-optimization -gsc-flag -no-c-entries -cc-options "-Os -fno-pie -fno-asynchronous-unwind-tables -fno-unwind-tables" -ld-options "-no-pie"; strip out/all; row "strip" out/all 0
  cd pack; zstd -q --ultra -22 ../out/all -o fj.zst; gcc -Os -s -static -no-pie -ffunction-sections -Wl,--gc-sections -Wl,-z,noseparate-code -Wl,--build-id=none stub.c packed.S -lzstd -o ../out/packed; cd ..; row "packed, zstd" out/packed 0
  xz -9e -k -c out/all > out/all.xz; echo "ROW $p | xz file | $(stat -c %s out/all.xz)"
  if command -v upx >/dev/null; then upx -q --best --lzma -o out/upx out/all >/dev/null && row "upx --lzma" out/upx 0; fi;;
esac
