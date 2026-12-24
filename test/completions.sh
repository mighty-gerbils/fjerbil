#!/bin/sh
# completions.sh: the scripts of `fj completion` beside the real fj's, for each shell and also under another name
cd "$(dirname "$0")/.." && mkdir -p .out/comp || exit 1
podman exec -e FJERB_HELP=fj -w "$PWD" fjerbil-real sh -c 'ours=$1; for s in bash elvish fish power-shell zsh nushell; do
  fj completion $s > .out/comp/$s.real; fj completion $s --bin-name my-fj > .out/comp/$s-b.real
  $ours completion $s > .out/comp/$s.ours 2>&1; $ours completion $s --bin-name my-fj > .out/comp/$s-b.ours 2>&1; done' sh "$(test/as-fj.sh)"
for f in .out/comp/*.real; do o=${f%.real}; if cmp -s $f $o.ours; then echo "same ${o##*/}"; else echo "DIFFERENT ${o##*/}"; diff $f $o.ours | head -${SHOW:-12} | cut -c1-250; fi; done
