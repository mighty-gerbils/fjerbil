#!/bin/sh
# bsd.sh: everything on a BSD where Gerbil is installed (tools/gerbil-bsd.sh): our own OpenSSL and Gambit runtime, the small program, and that one packed: out/fjerb and out/fjerb-unpacked. tools/bsd-arm64.sh starts it once more, for ARM64.
# What openssl and gambit are there already is taken. First: gcc, gmake, python3, bash, git, curl, perl5, zstd, coreutils, gsed, binutils.
set -e
cd "$(dirname "$0")/.."; here=$PWD
[ "$(uname)" != OpenBSD ] || ulimit -d unlimited   # Gambit takes more than the 4 GB that root gets
# the scripts want GNU's programs, which have a g before their names here
gnu=$(mktemp -d); for p in make sed readlink sha256sum nproc seq head tail sort cp; do ln -s "$(command -v g$p)" "$gnu/$p"; done; ln -s "$(command -v gnustat || command -v gstat)" "$gnu/stat"   # FreeBSD has another gstat
echo 'sysctl -n hw.ncpu' > "$gnu/getconf"; chmod +x "$gnu/getconf"   # only asked for the number of processors
command -v python3 >/dev/null || ln -s "$(ls /usr/pkg/bin/python3.* /usr/local/bin/python3.* 2>/dev/null | grep "[0-9]$" | tail -1)" "$gnu/python3"   # NetBSD has it by its version only
export PATH="$gnu:/opt/gerbil/bin:$PATH" CC="${CC:-gcc}" OUT="${OUT:-out}"
[ -d openssl/lib ] || tools/openssl.sh "$here/openssl"
[ -d gambit/lib ] || tools/gambit.sh "$here/gambit"
FJERBIL_SSL="$here/openssl" FJERBIL_GAMBIT="$here/gambit" tools/compile.sh small
file .small/bin/fjerb; readelf -d .small/bin/fjerb | grep NEEDED && { echo "it wants libraries"; exit 1; }
mkdir -p "$OUT"
if [ "$(uname)" != FreeBSD ]; then   # the launcher knows of the BSDs only how FreeBSD starts a program (tools/pack/freebsd.c). As for the Macs in build.yml
  cp .small/bin/fjerb "$OUT/fjerb"; tar cf - -C "$OUT" fjerb | xz -T1 --x86 --lzma2=preset=9e,lc=4 > "$OUT/fjerb.tar.xz"; ls -l "$OUT"; exit
fi
if [ ! -d /zstd ]; then   # as in Containerfile.pack
  z=$(mktemp -d); curl -sSfL --retry 5 --retry-all-errors --retry-delay 20 -o "$z/zstd.tar.gz" https://github.com/facebook/zstd/releases/download/v1.6.0/zstd-1.6.0.tar.gz
  echo "2ba599ae2a257976278e7e71e998433a387bfd18aa7b78678229fd5d84f5e9b8  $z/zstd.tar.gz" | sha256sum -c -
  mkdir /zstd; tar xzf "$z/zstd.tar.gz" -C /zstd --strip-components=1
fi
cp .small/bin/fjerb "$OUT/fjerb-unpacked"; sh tools/pack/pack.sh "$here/$OUT/fjerb-unpacked" "$here/$OUT/fjerb"; ls -l "$OUT"
