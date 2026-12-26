#!/bin/sh
# pack.sh IN OUT, in the image of Containerfile.pack (tools/pack.sh starts it): compresses IN in four frames that can be unpacked at the same time, and puts the launcher before them.
# A frame can't refer to the one before, so a cut costs up to 25 KB, or nothing, depending on the place. So: try 31 places, and take the three that give small frames of about the same work.
set -e
in=$1; out=$2; here=$(dirname "$0"); work=$(mktemp -d); cd "$work"
gcc -O2 "$here/filter.c" -o filter
# Where in the file the code is and the data (from .rodata to the end of .data), and the addresses of the whole program: each a start and a size
places=$( (readelf -SW "$in"; readelf -lW "$in") | awk '
  function n(x,  i, v) { v = 0; x = tolower(x); sub(/^0x/, "", x); for (i = 1; i <= length(x); i++) v = v * 16 + index("0123456789abcdef", substr(x, i, 1)) - 1; return v }
  { sub(/^ *\[ *[0-9]+\] */, "") }
  $1 == ".text" { code = n($4); size = n($5) } $1 == ".rodata" { data = n($4) } $1 == ".data" { end = n($4) + n($5) }
  $1 == "LOAD" { if (!base) base = n($3); last = n($3) + n($6) }
  END { printf "%d %d %d %d %d %d", code, size, data, end - data, base, last - base }')
original=$in; ./filter "$in" whole $places; in=$PWD/whole   # to find the cuts; then each part by itself
size=$(stat -c %s "$in"); jobs=$(nproc); [ "$jobs" -le 6 ] || jobs=6
packed() { zstd -q --ultra -22 | wc -c; }
i=0; for p in $(seq 6 36); do
  (c=$((size * p / 48)); echo "$c $(head -c $c "$in" | packed) $(tail -c +$((c + 1)) "$in" | packed)" > "try.$p") &
  i=$((i + 1)); [ $((i % jobs)) != 0 ] || wait
done; wait
# Milliseconds of a frame: 1 for each 143 KB to read, and 1 for each 3 MB to write. One is worth 1500 bytes: evener frames were 20 KB bigger and only 1 ms faster.
cuts=$(cat try.* | sort -n | awk -v size="$size" '
  { at[NR] = $1; before[NR] = $2; sum[NR] = $2 + $3; if (!least || sum[NR] < least) least = sum[NR]; whole = sum[NR] }
  function ms(i, j) { return ((j > n ? least : before[j]) - (i ? before[i] : 0)) / 143000 + ((j > n ? size : at[j]) - (i ? at[i] : 0)) / 3000000 }
  function max(a, b) { return a > b ? a : b }
  END { n = NR; best = -1
    for (a = 1; a < n; a++) for (b = a + 1; b < n; b++) for (c = b + 1; c <= n; c++) {
      cost = sum[a] + sum[b] + sum[c] - 3 * least + 1500 * max(max(ms(0, a), ms(a, b)), max(ms(b, c), ms(c, n + 1)))
      if (best < 0 || cost < best) { best = cost; found = at[a] " " at[b] " " at[c] } }
    print found }')
./filter "$original" parts $places $cuts; in=$PWD/parts
from=0; k=0; for to in $cuts $size; do
  tail -c +$((from + 1)) "$in" | head -c $((to - from)) > "part.$k"; zstd -q --ultra -22 "part.$k" -o "part.$k.zst" &
  from=$to; k=$((k + 1))
done; wait
cat part.0.zst part.1.zst part.2.zst part.3.zst > fj.zst; cat part.0 part.1 part.2 part.3 | cmp - "$in"; zstd -dqc fj.zst | cmp - "$in"
cp "$here/stub.c" "$here/filter.h" "$here/packed.S" .; l=/zstd/lib
options="-DPLACES=$(echo $places | tr " " ,) -ffunction-sections -fdata-sections -fno-asynchronous-unwind-tables -fno-unwind-tables \
  -I$l -DXXH_NAMESPACE=ZSTD_ -DZSTD_LEGACY_SUPPORT=0 -DZSTD_STRIP_ERROR_STRINGS=1 -DHUF_FORCE_DECOMPRESS_X1 -DZSTD_FORCE_DECOMPRESS_SEQUENCES_SHORT"
gcc -Os $options -c stub.c $l/common/entropy_common.c $l/common/error_private.c $l/common/fse_decompress.c $l/common/xxhash.c $l/common/zstd_common.c $l/decompress/zstd_d*ct.c $l/decompress/zstd_decompress.c
gcc -O2 $options -c $l/decompress/zstd_decompress_block.c $l/decompress/huf_decompress.c $l/decompress/huf_decompress_amd64.S packed.S   # most of the time is spent here
gcc -s -static -no-pie -Wl,--gc-sections -Wl,-z,noseparate-code -Wl,--build-id=none *.o -o "$out"
echo "frames:$(for f in part.?.zst; do printf ' %s' "$(stat -c %s $f)"; done), launcher: $(($(stat -c %s "$out") - $(stat -c %s fj.zst)))"
cd /; rm -r "$work"
