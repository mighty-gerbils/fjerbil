#!/bin/sh
# play.sh [-f] [--pty] [--lang L] [scenario …]: plays the scenarios with the real fj and ours at the same time and shows where they differ. -f: on fresh servers
cd "$(dirname "$0")/.." || exit 1; . test/inside.sh
[ "$1" = -f ] && { shift; tools/ref.sh || exit 1; }
opts=; while [ "${1#--}" != "$1" ]; do opts="$opts $1"; [ "$1" = --lang ] && { opts="$opts $2"; shift; }; shift; done
files=; for s in "$@"; do files="$files test/scenarios/$s.txt"; done; [ -n "$files" ] || files=$(ls test/scenarios/*.txt)
inside python3 test/play.py fj 3117 $opts $files > .out/play-real.txt &
inside python3 test/play.py "$(test/as-fj.sh)" 3118 $opts $files > .out/play-ours.txt; wait
python3 - $opts <<'P'
import difflib,re,sys
known=set(open("test/known-differences.txt").read().split("\n")); new=[]
def cut(f):
    d={}
    for s in re.split(r'^===== ',open(f).read(),flags=re.M)[1:]:
        n,b=s.split('\n',1); d[n]=re.split(r'^(?=» )',b,flags=re.M)[1:]
    return d
a,b=cut('.out/play-real.txt'),cut('.out/play-ours.txt'); n=bad=0; shown=0
import os
for f in a:
    for x,y in zip(a[f],b.get(f,[])):
        n+=1
        if x!=y:
            bad+=1; c=x.split("\n")[0]
            if c not in known: new.append(f"{f} {c}")
            if shown<int(os.environ.get('SHOW','12')):
                shown+=1; print(f'--- {f}'); print('\n'.join(l[:220] for l in list(difflib.unified_diff(x.split('\n'),y.split('\n'),'real','ours',lineterm='',n=2))[2:][:24]))
                if x.split('\n')[0] not in '\n'.join(list(difflib.unified_diff(x.split('\n'),y.split('\n'),lineterm='',n=2))): print('  in '+x.split('\n')[0])
if bad>shown: print(f'{bad-shown} more that differ: SHOW=99 shows them')
print(f'{n-bad} of {n} steps the same')
if len(sys.argv)==1:   # the list is for English without a terminal
    print(f'{len(new)} differ that are not in test/known-differences.txt'+''.join('\n  NEW '+x for x in new)); sys.exit(bool(new) or n<700)
P
