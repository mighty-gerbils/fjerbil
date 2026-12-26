#!/bin/sh
# bsd.sh: every test on a new FreeBSD, as root: installs what they need, and runs them as somebody else, which Forgejo wants. The program is got/fjerb.
set -e
cd "$(dirname "$0")/.."; chmod +x got/*; ls -l got; got/fjerb version --verbose
for i in 1 2 3; do got/fjerb repo view git.cons.io/mighty-gerbils/fjerbil && break; [ $i != 3 ]; sleep 30; done   # a server with a certificate
pkg install -y bash python3 git gnupg curl forgejo17 >/dev/null
# the newest fj is in the other branch of the packages
mkdir -p /usr/local/etc/pkg/repos; echo 'late: { url: "pkg+https://pkg.FreeBSD.org/${ABI}/latest", mirror_type: "srv", signature_type: "fingerprints", fingerprints: "/usr/share/keys/pkg", enabled: yes }' > /usr/local/etc/pkg/repos/late.conf
pkg install -y -r late forgejo-cli >/dev/null || echo "no fj"; fj version || true
forgejo=$(pkg info -l forgejo17 | grep -o '/.*/bin/forgejo\|/.*/sbin/forgejo' | head -1); "$forgejo" --version
[ -e /bin/bash ] || ln -s /usr/local/bin/bash /bin/bash
pw useradd tester -m -s /bin/sh; t=/home/tester/fjerbil; cp -R . $t; chown -R tester $t
su -l tester -c "cd $t && export PATH=\$PATH:/usr/local/sbin LC_ALL=C.UTF-8 && test/server.sh $forgejo && test/everywhere.sh $t/got/fjerb"
su -l tester -c "cd $t && export LC_ALL=C && python3 tools/manual.py --names $t/got/fjerb > names && wc -l names && [ -z \"\$(grep -v '^\$' tools/fj-0.7.0.txt | sort | (sort names > sorted; comm -23 - sorted))\" ]"
