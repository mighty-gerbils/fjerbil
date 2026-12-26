#!/bin/sh
# bsd.sh: every test on a new FreeBSD, as root: installs what they need, and runs them as somebody else, which Forgejo wants. The program is got/fjerb.
set -e
cd "$(dirname "$0")/.."; chmod +x got/*; ls -l got; got/fjerb version --verbose
for i in 1 2 3; do got/fjerb repo view git.cons.io/mighty-gerbils/fjerbil && break; [ $i != 3 ]; sleep 30; done   # a server with a certificate
pkg install -y bash python3 git gnupg curl forgejo17 >/dev/null
# The original, to compare with. FreeBSD's package of it is made without `version --check`, so it is compiled, once: real/fj
[ -x real/fj ] || { pkg install -y rust pkgconf >/dev/null; cargo install --quiet --locked --root /tmp/cargo --features update-check forgejo-cli@0.7.0; mkdir -p real; cp /tmp/cargo/bin/fj real/; }
cp real/fj /usr/local/bin/fj; fj version --verbose
forgejo=$(pkg info -l forgejo17 | grep -o '/.*/bin/forgejo\|/.*/sbin/forgejo' | head -1); "$forgejo" --version
# JOBS=1: this virtual machine is slow, and the two programs don't get equally far
# where the tests look for them
ln -sf /usr/local/bin/bash /bin/bash; ln -sf /usr/local/bin/git /usr/bin/git
pw useradd tester -m -s /bin/sh; t=/home/tester/fjerbil; cp -R . $t; chown -R tester $t
su -l tester -c "cd $t && export PATH=\$PATH:/usr/local/sbin LC_ALL=C.UTF-8 JOBS=1 && test/server.sh $forgejo && test/everywhere.sh $t/got/fjerb"
su -l tester -c "cd $t && export LC_ALL=C && python3 tools/manual.py --names $t/got/fjerb > names && wc -l names && [ -z \"\$(grep -v '^\$' tools/fj-0.7.0.txt | sort | (sort names > sorted; comm -23 - sorted))\" ]"
