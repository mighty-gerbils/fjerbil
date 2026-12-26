#!/bin/sh
# bsd-arm64.sh: after tools/bsd.sh, on the same FreeBSD for x86-64: the same for ARM64, in out-arm64/. GitHub's ARM machines can't start another system fast, so the C compiler here makes ARM64's code.
# Gerbil itself runs as before, and compiles the same C; only our program, its OpenSSL and its Gambit runtime are for ARM64. For a machine that is thrown away: it changes what Gerbil compiles with.
set -e
cd "$(dirname "$0")/.."; here=$PWD
pkg install -y aarch64-gcc14 aarch64-freebsd-sysroot >/dev/null
gcc=$(ls /usr/local/bin/aarch64-unknown-freebsd*-gcc14); system=${gcc##*/}; system=${system%-gcc14}; root=/usr/local/freebsd-sysroot/aarch64
# LIBRARY_PATH means nothing to a compiler for another machine
printf '#!/bin/sh\nexec %s --sysroot=%s "$@" -L%s\n' "$gcc" "$root" "$here/openssl/lib" > /usr/local/bin/arm64-gcc; chmod +x /usr/local/bin/arm64-gcc
export FJERBIL_FOR=arm64 FILTER=-DFILTER_ARM64 CC=arm64-gcc GERBIL_GCC=arm64-gcc FJERBIL_HOST=$system FJERBIL_ROOT=$root OUT=out-arm64
sed "s/^C_COMPILER=.*/C_COMPILER=arm64-gcc/" /opt/gerbil/bin/gambuild-C > g.new; cat g.new > "$(realpath /opt/gerbil/bin/gambuild-C)"; rm g.new; grep '^C_COMPILER\|^FLAGS_OBJ\|^FLAGS_OPT' /opt/gerbil/bin/gambuild-C
# in the same places, or Gerbil's modules would be compiled again
for f in openssl gambit; do mv $f $f.x86; [ ! -e $f.arm64 ] || mv $f.arm64 $f; done
back() { for f in openssl gambit; do [ ! -e $f ] || mv $f $f.arm64; mv $f.x86 $f; done; }; trap back EXIT   # whatever happens: the next run takes them from GitHub's cache
tools/bsd.sh
