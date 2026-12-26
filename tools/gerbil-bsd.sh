#!/bin/sh
# gerbil-bsd.sh TREE: Gerbil for a BSD, which nobody gives away ready-made: compiled from its source in the folder TREE and installed in /opt/gerbil, for tools/compile.sh. An hour with 4 processors.
# What is finished is noted in TREE/done, so a TREE that was kept goes on where it stopped.
# First: gcc, GNU make, bash, git, curl, perl (.github/workflows/bsd.yml installs them).
set -e
tree=$1; v=0.19; sum=be3a05dca0c354d45171256ae23c87b23911a350b17f1ee8fe0cca1e74a592de   # as in tools/gambit.sh
mkdir -p "$tree/bin"; cd "$tree"; touch done; export PATH="$tree/bin:$PATH" GERBIL_BUILD_CORES="${GERBIL_BUILD_CORES:-$(getconf _NPROCESSORS_ONLN)}" CC=gcc
if [ "$(uname)" = OpenBSD ]; then   # GCC has another name, its own TLS library is not OpenSSL, and a process gets little memory
  export CC=egcc; ulimit -d "$(ulimit -Hd)"
  d=$(ls -d /usr/local/lib/eopenssl3* | tail -1); export PKG_CONFIG_PATH="$d/pkgconfig" LD_LIBRARY_PATH="$d"
fi
ln -sf "$(command -v gmake)" bin/make   # Gerbil and Gambit want GNU's
step() { name=$1; shift; grep -qx "$name" done && return; echo "== $name: $(date +%T)"; "$@" > "$name.log" 2>&1 || { tail -60 "$name.log"; echo "$name: failed" >&2; exit 1; }; echo "$name" >> done; }
get() {
  curl -sSfL --retry 5 --retry-all-errors --retry-delay 20 -o gerbil.tar.gz "https://git.cons.io/mighty-gerbils/gerbil/releases/download/v$v/gerbil-v$v.tar.gz"
  [ "$(openssl dgst -sha256 -r gerbil.tar.gz | cut -c1-64)" = $sum ] || { echo "another gerbil.tar.gz"; return 1; }
  rm -rf g new; mkdir new; tar xzf gerbil.tar.gz -C new && mv new/* g && rmdir new
}
# what is wrong in v0.19 on a BSD. std/net/ssl/libssl.ss: <arpa/inet.h> alone has AF_INET and in6_addr on Linux and macOS only
headers() { f=g/src/std/net/ssl/libssl.ss; sed 's|^(C-include "<arpa/inet.h>"$|(C-include "<sys/types.h>" "<sys/socket.h>" "<netinet/in.h>" "<arpa/inet.h>"|' $f > new && cat new > $f && rm new; grep '^(C-include.*netinet/in.h' $f; }
build() { (cd g && ./build.sh "$1"); }
step get get
# no march: the machine that runs it isn't this one. No SQLite: we don't use it
step configure sh -c 'cd g && ./configure --prefix=/opt/gerbil --disable-shared --enable-march= --disable-sqlite CC=$CC'
step headers headers
for s in prepare gambit boot-gxi stage0 stage1 stdlib libgerbil; do step $s build $s; done
echo "== install"; (cd g && ./install.sh > ../install.log 2>&1) || { tail -20 install.log; exit 1; }
/opt/gerbil/bin/gxi --version
