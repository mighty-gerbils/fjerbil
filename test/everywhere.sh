#!/bin/bash
# everywhere.sh PROGRAM: every test that needs neither the real fj nor containers, at the same time, with the server of test/server.sh. For Linux and Macs.
cd "$(dirname "$0")/.." || exit 1
ours=$1; bad=0; mkdir -p .out; rm -f .out/e-*
for t in api headers; do python3 test/$t.py "$ours" > .out/e-$t 2>&1; done &   # one after the other: they listen on the same port
for t in json-output prs reviews notifications dashboard issues repos files runners releases extras admin remotes setup; do python3 test/$t.py "$ours" > .out/e-$t 2>&1 & done
python3 tools/manual.py --check-page "$ours" > .out/e-manual 2>&1 && echo "the manual's page: right" > .out/e-manual &
wait
for f in .out/e-*; do echo "${f#.out/e-}: $(tail -n1 "$f" | cut -c1-300)"; done
if grep -a -n "WRONG\|Traceback\|NOT TESTED\|out of date" .out/e-*; then bad=1; for f in $(grep -a -l "WRONG\|Traceback" .out/e-*); do echo "== $f"; tail -30 "$f" | cut -c1-600; done; fi
exit $bad
