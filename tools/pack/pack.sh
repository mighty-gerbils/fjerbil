#!/bin/sh
# pack.sh IN OUT, in the image of Containerfile.pack (tools/pack.sh starts it): compresses IN in four frames that can be unpacked at the same time, and puts the launcher before them.
# A frame can't refer to the one before, so a cut costs up to 25 KB, or nothing, depending on the place. So: try 61 places, and take the three that give small frames of about the same work.
# Each has its checksum, so that a damaged download says so instead of running: about half a millisecond.
set -e
in=$1; out=$2; here=$(dirname "$0"); work=$(mktemp -d); cd "$work"
gcc -O2 "$here/filter.c" -o filter
code=$(readelf -SW "$in" | awk '{ sub(/^ *\[ *[0-9]+\] */, "") } $1 == ".text" { print $4, $5 }'); code="$((0x${code% *})) $((0x${code#* }))"   # where it is in the file, and its size
# Where it wants to be in memory: the address of its first byte, up to where its zeros end, and how large the machine's pages can be
set -- $(readelf -lW "$in" | awk '$1 == "LOAD" { if (!n++) base = $3; at = $3; size = $6 } END { print base, at, size }'); base=$1; span=$(($2 + $3 - $1))
case "$(uname -m)" in aarch64) page=65536;; *) page=4096;; esac
original=$in; ./filter "$in" whole $code; in=$PWD/whole   # to find the cuts; then each part by itself
size=$(stat -c %s "$in"); [ "$span" -ge "$size" ] || span=$size; jobs=$(nproc); [ "$jobs" -le 6 ] || jobs=6
packed() { zstd -q --ultra -22 | wc -c; }
i=0; for p in $(seq 12 72); do
  (c=$((size * p / 96)); echo "$c $(head -c $c "$in" | packed) $(tail -c +$((c + 1)) "$in" | packed)" > "try.$p") &
  i=$((i + 1)); [ $((i % jobs)) != 0 ] || wait
done; wait
# Milliseconds of a frame, measured: 1 for each 340 KB to read, and 1 for each 2.35 MB to write. One is worth 7000 bytes: the longest frame is what a start waits for.
cuts=$(cat try.* | sort -n | awk -v size="$size" '
  { at[NR] = $1; before[NR] = $2; sum[NR] = $2 + $3; if (!least || sum[NR] < least) least = sum[NR]; whole = sum[NR] }
  function ms(i, j) { return ((j > n ? least : before[j]) - (i ? before[i] : 0)) / 340000 + ((j > n ? size : at[j]) - (i ? at[i] : 0)) / 2350000 }
  function max(a, b) { return a > b ? a : b }
  END { n = NR; best = -1
    for (a = 1; a < n; a++) for (b = a + 1; b < n; b++) for (c = b + 1; c <= n; c++) {
      cost = sum[a] + sum[b] + sum[c] - 3 * least + 7000 * max(max(ms(0, a), ms(a, b)), max(ms(b, c), ms(c, n + 1)))
      if (best < 0 || cost < best) { best = cost; found = at[a] " " at[b] " " at[c] } }
    print found }')
./filter "$original" parts $code $cuts; in=$PWD/parts
from=0; k=0; for to in $cuts $size; do
  tail -c +$((from + 1)) "$in" | head -c $((to - from)) > "part.$k"; zstd -q --ultra -22 "part.$k" -o "part.$k.zst" &
  from=$to; k=$((k + 1))
done; wait
cat part.0.zst part.1.zst part.2.zst part.3.zst > fj.zst; cat part.0 part.1 part.2 part.3 | cmp - "$in"; zstd -dqc fj.zst | cmp - "$in"
cp "$here/stub.c" "$here/filter.h" "$here/packed.S" .; l=/zstd/lib
# Only what takes the time is made for speed, and that without room between loops: 12 KB less, as fast. The other copy of the decoder, for processors with BMI2, was 20 KB for 1 ms
small="-ffunction-sections -fdata-sections -fno-asynchronous-unwind-tables -fno-unwind-tables -fno-pie -I$l -DXXH_NAMESPACE=ZSTD_ -DZSTD_LEGACY_SUPPORT=0 -DZSTD_STRIP_ERROR_STRINGS=1 -DHUF_FORCE_DECOMPRESS_X1 -DZSTD_FORCE_DECOMPRESS_SEQUENCES_SHORT -DDYNAMIC_BMI2=0 -DZSTD_DISABLE_ASM"
gcc -c -O2 -fno-align-functions -fno-align-loops -fno-align-jumps -fno-align-labels $small -DCODE=${code% *} -DCODE_SIZE=${code#* } -DBASE=$base -DSPAN=$span -DPAGE=$page stub.c $l/decompress/zstd_decompress_block.c $l/decompress/huf_decompress.c
gcc -c -Os $small packed.S $l/common/entropy_common.c $l/common/error_private.c $l/common/fse_decompress.c $l/common/xxhash.c $l/common/zstd_common.c $l/decompress/zstd_decompress.c $l/decompress/zstd_ddict.c
# At an address where the program doesn't want to be. No relro and no whole pages: their padding was up to 4 KB each
gcc -s -static -no-pie -Wl,-Ttext-segment=0x10000000 -Wl,--gc-sections -Wl,-z,noseparate-code -Wl,-z,norelro -Wl,-z,common-page-size=64 -Wl,--build-id=none ./*.o -o "$out"
echo "frames:$(for f in part.?.zst; do printf ' %s' "$(stat -c %s $f)"; done), launcher: $(($(stat -c %s "$out") - $(stat -c %s fj.zst)))"
cd /; rm -r "$work"
