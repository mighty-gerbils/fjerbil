#!/bin/sh
# cross.sh ARCH C OUT: the program for another processor of Linux, OUT/fjerb-unpacked and packed OUT/fjerb. In the image of Containerfile.cross, on x86-64.
# ARCH is Alpine's name: riscv64, armv7, x86, ppc64le, s390x, loongarch64. C is the folder that tools/compile.sh c made (.c/c), with FJERBIL_GAMBIT from tools/gambit.sh -c: the C of the program, and in gambit the runtime with only what the program needs.
# What it needs is kept in cross/ARCH: sys (tools/cross/sysroot.sh made it, in Alpine) and ssl.
set -e
cd "$(dirname "$0")/.."; export ARCH=$1; c=$(realpath "$2"); mkdir -p "$3"; out=$(realpath "$3"); d=$PWD/cross/$ARCH; export SYSROOT=$d/sys; . tools/cross/env.sh
[ -d "$d/ssl/lib" ] || CC="$PWD/tools/cross/cc" AR="$CROSS-ar" RANLIB="$CROSS-ranlib" OPENSSL_TARGET=$ssl tools/openssl.sh "$d/ssl"
rm -rf "$d/gambit"; tools/cross/gambit.sh "$c/gambit" "$d/gambit"
tools/cross/program.sh "$c" "$d/gambit" "$d/ssl" "$out/fjerb-unpacked"
CC="$PWD/tools/cross/cc" FILTER="$filter" sh "$PWD/tools/pack/pack.sh" "$out/fjerb-unpacked" "$out/fjerb"; ls -l "$out"
