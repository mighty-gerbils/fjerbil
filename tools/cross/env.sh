# env.sh, read by the others: what the processor $ARCH needs. That is Alpine's name.
#   triple: of Debian's compiler. host: for Gambit's configure. ssl: OpenSSL's name. flags: for all C. link: for the linker. filter: tools/pack/filter.h
#   tco: does each call at the end of a function become a jump? Gambit's code can count on that, or do without
tco=yes flags= link= filter=
case "$ARCH" in
  riscv64)     triple=riscv64-linux-gnu         host=riscv64-unknown-linux-musl         ssl=linux64-riscv64 filter=-DFILTER_RISCV;;
  armv7)       triple=arm-linux-gnueabihf       host=armv7-unknown-linux-musleabihf     ssl=linux-armv4 filter="-DFILTER_THUMB -DFILTER_WORD=4";;
  x86)         triple=i686-linux-gnu            host=i686-pc-linux-musl                 ssl=linux-x86         flags="-msse2 -mfpmath=sse" link=-fuse-ld=gold filter="-DFILTER_X86 -DFILTER_WORD=4";;   # the old floating point unit rounds twice. Debian's ld 2.44 makes a jump of a push in Alpine's crt1.o
  ppc64le)     triple=powerpc64le-linux-gnu     host=powerpc64le-unknown-linux-musl     ssl=linux-ppc64le     flags=-mlong-double-64 tco=no filter=-DFILTER_PPC;;   # musl's long double; no jumps to functions that are only known by address
  s390x)       triple=s390x-linux-gnu           host=s390x-ibm-linux-musl               ssl=linux64-s390x filter="-DFILTER_S390 -DFILTER_BIG=1";;
  loongarch64) triple=loongarch64-linux-gnu     host=loongarch64-unknown-linux-musl     ssl=linux64-loongarch64 filter=-DFILTER_LOONG;;
  *) echo "no such processor: $ARCH" >&2; exit 1;;
esac
export CROSS=$triple CROSS_FLAGS=$flags CROSS_LINK=$link
