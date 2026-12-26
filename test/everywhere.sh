#!/bin/bash
# everywhere.sh PROGRAM: all tests without containers, with the servers of test/server.sh, new ones. For Linux and Macs. What compares with the real fj runs when fj (0.7.0) is in PATH.
cd "$(dirname "$0")/.." || exit 1
export HERE=1 FJ=$1 GIT_CONFIG_NOSYSTEM=1; bad=0; mkdir -p .out; rm -f .out/e-* .out/helps-*.json .out/errors-*
limit() { perl -e 'alarm shift; exec @ARGV or die' 480 "$@"; local s=$?; echo "$(date +%T) $* ended: $s" >> .out/everywhere.log; }   # a Mac has no timeout
: > .out/everywhere.log
many=20; [ "$(uname)" = Darwin ] && many=4   # how many suites at once: GitHub's Macs are slow, and then a command takes longer than its test allows
compare=; case "$(fj version 2>/dev/null)" in "fj v0.7.0"*) compare=1;; *) echo "without the real fj";; esac
{ if [ -n "$compare" ]; then
    limit test/play.sh > .out/e-0-play 2>&1; echo "$(tail -1 .out/everywhere.log | grep -q 'ended: 0$' && echo right || echo WRONG): $(grep 'steps the same' .out/e-0-play)" >> .out/e-0-play
    limit test/cli.sh > .out/e-0-cli 2>&1; [ "$(grep -c '204 of 204 the same\|errors: the same' .out/e-0-cli)" = 2 ] && echo "the same: right" >> .out/e-0-cli
    limit test/completions.sh > .out/e-0-completions 2>&1; [ "$(grep -c ^same .out/e-0-completions)" = 12 ] && echo "12 the same: right" >> .out/e-0-completions
  fi
  curl -s -o /dev/null -u drew:password1 -H 'Content-Type: application/json' -d '{"name":"one","auto_init":true}' http://localhost:3118/api/v1/user/repos   # some tests look at it; the scenarios make it too
  for t in api headers ${compare:+tasks web-page}; do limit python3 test/$t.py "$FJ" > .out/e-$t 2>&1; done &   # one after the other: they listen on the same port
  for t in json-output prs reviews notifications dashboard issues repos files runners releases extras admin remotes setup; do while [ "$(jobs -r | wc -l)" -ge "$many" ]; do sleep 0.3; done; limit python3 test/$t.py "$FJ" > .out/e-$t 2>&1 & done
  python3 tools/manual.py --check-page "$FJ" > .out/e-manual 2>&1 && echo "the manual's page: right" > .out/e-manual &
  wait; }
for f in .out/e-*; do l=$(tail -n1 "$f" | cut -c1-300); echo "${f#.out/e-}: $l"; grep -q 'right\|15 of 15 the same' <<<"$l" && ! grep -a -q "WRONG\|NOT TESTED\|Traceback" "$f" || { bad=1; wrong="$wrong $f"; }; done
for f in $wrong; do echo "== $f"; tail -60 "$f" | cut -c1-600; done
[ $bad = 0 ] || { cat .out/everywhere.log; echo "== errors of the servers (a: of the real fj, b: of ours)"; (cd "$(cat .out/server.top)" && grep -a "\[E\]\|locked" a/web.log b/web.log | tail -40 | cut -c1-300); }
exit $bad
