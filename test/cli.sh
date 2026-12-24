#!/bin/sh
# cli.sh: help pages and command-line errors of ours beside those recorded from the real fj (.out/*-real*)
cd "$(dirname "$0")/.." || exit 1
R="podman exec -e FJERB_HELP=fj -w $PWD fjerbil-real"
export FJERB_HELP=fj   # without our own help texts
E="podman exec -e FJERB_HELP -w /tmp fjerbil-real sh"   # not in here: this repository has a remote
podman container exists fjerbil-real || podman run -d --name fjerbil-real --init --network host --security-opt label=disable -v "$PWD:$PWD" -v "$HOME/.cache/fjerbil-scratch:$HOME/.cache/fjerbil-scratch" -w "$PWD" localhost/fjerbil-test sleep infinity >/dev/null
[ -f .out/helps-real.json ] || $R python3 test/helps.py fj .out/helps-real.json
[ -f .out/errors-real.txt ] || $E "$PWD/test/cli-errors.sh" fj > .out/errors-real.txt 2>&1
$R python3 test/helps.py "$(test/as-fj.sh)" .out/helps-ours.json &
$E "$PWD/test/cli-errors.sh" "$(test/as-fj.sh)" > .out/errors-ours.txt 2>&1 &
wait
python3 - <<'P'
import json,difflib
a,b=[json.load(open(f'.out/helps-{x}.json')) for x in('real','ours')]
bad=[k for k in a if a[k]!=b.get(k)]; print('help:',len(a)-len(bad),'of',len(a),'the same',bad[:12])
for k in bad[:3]:
    for x,y in zip(a[k],b.get(k,['',''])):
        if x!=y: print('\n'.join(list(difflib.unified_diff(x.split('\n'),y.split('\n'),k,'ours',lineterm='',n=1))[:20])); break
P
diff .out/errors-real.txt .out/errors-ours.txt > .out/errors.diff && echo "errors: the same" || { echo "errors:"; head -${1:-80} .out/errors.diff; }
