#!/bin/sh
# gerbil-bsd.sh TREE: Gerbil for a BSD, which nobody gives away ready-made: compiled from its source in the folder TREE and installed in /opt/gerbil, for tools/compile.sh. An hour with 4 processors.
# What is finished is noted in TREE/done, so a TREE that was kept goes on where it stopped.
# First: gcc, GNU make, bash, git, curl, perl, SQLite (.github/workflows/bsd.yml installs them).
set -e
tree=$1; v=0.19; sum=be3a05dca0c354d45171256ae23c87b23911a350b17f1ee8fe0cca1e74a592de   # as in tools/gambit.sh
mkdir -p "$tree/bin"; cd "$tree"; touch done; export PATH="$tree/bin:$PATH" GERBIL_BUILD_CORES="${GERBIL_BUILD_CORES:-$(sysctl -n hw.ncpu)}" CC=gcc
if [ "$(uname)" = OpenBSD ]; then   # GCC has another name, its own TLS library is not OpenSSL
  export CC=egcc; ulimit -d unlimited   # as root: finding out what depends on what takes more than the 4 GB that even root gets
  d=$(ls -d /usr/local/lib/eopenssl3* | tail -1); export PKG_CONFIG_PATH="$d/pkgconfig" LD_LIBRARY_PATH="$d" LIBRARY_PATH="$d" CPATH="/usr/local/include/${d##*/}"
fi
ln -sf "$(command -v gmake)" bin/make   # Gerbil and Gambit want GNU's
again=   # once a step had to run, all that come after it do
step() {
  name=$1; shift; [ -n "$again" ] || ! grep -qx "$name" done || return 0
  again=1; grep -vx "$name" done > kept || true; cat kept > done; echo "== $name: $(date +%T)"
  "$@" > "$name.log" 2>&1 || { tail -60 "$name.log"; echo "$name: failed" >&2; exit 1; }
  echo "$name" >> done
}
get() {
  curl -sSfL --retry 5 --retry-all-errors --retry-delay 20 -o gerbil.tar.gz "https://git.cons.io/mighty-gerbils/gerbil/releases/download/v$v/gerbil-v$v.tar.gz"
  [ "$(openssl dgst -sha256 -r gerbil.tar.gz | cut -c1-64)" = $sum ] || { echo "another gerbil.tar.gz"; return 1; }
  rm -rf g new; mkdir new; tar xzf gerbil.tar.gz -C new && mv new/* g && rmdir new
}
# What is wrong in v0.19 on a BSD: edit FILE SED-SCRIPT WHAT-HAS-TO-BE-THERE-THEN
edit() { ! grep -q "$3" "$1" || return 0; sed "$2" "$1" > new && cat new > "$1" && rm new; grep -q "$3" "$1" || { echo "$1 has changed"; return 1; }; }
# AF_INET and in6_addr come with <arpa/inet.h> on Linux and macOS only
headers() { edit g/src/std/net/ssl/libssl.ss 's|^(C-include "<arpa/inet.h>"$|(C-include "<sys/types.h>" "<sys/socket.h>" "<netinet/in.h>" "<arpa/inet.h>"|' '"<netinet/in.h>" "<arpa/inet.h>"'; }
# NetBSD and OpenBSD have no struct ip_mreq_source. Only its size is asked for; the options that use it are left out there by themselves
sockopt() { edit g/src/std/os/sockopt.ss 's|^(def-C-syscall (__getsockopt|(C-declare "#if defined(__NetBSD__) \|\| defined(__OpenBSD__)\\nstruct ip_mreq_source { struct in_addr a, b, c; };\\n#endif")\
&|' 'ip_mreq_source {'; }
# connect and bind want the size of an address of that family, not of the largest: it was seen on macOS only (EINVAL)
lengths() {
  edit g/src/std/os/sockaddr.ss 's/^ (darwin$/ (bsd/' '^ (bsd$' && edit g/src/std/os/socket.ss '/__APPLE__/s/.*/#if defined(__APPLE__) || defined(__FreeBSD__) || defined(__OpenBSD__) || defined(__NetBSD__)/' 'defined(__FreeBSD__)'
}
# OpenBSD, as the other two, has no libdl, and wants -lpthread
libraries() { for f in g/src/build/build-bach.ss g/src/gerbil/compiler/driver.ss; do edit $f 's/((or freebsd netbsd)/((or freebsd openbsd netbsd)/' 'freebsd openbsd netbsd' || return 1; done; }
# OpenBSD: Gerbil's modules find LibreSSL when they are loaded there, not OpenSSL, and cannot be. We only link with them; the index of the documentation is made by loading them
index() { edit g/src/build.sh 's/^  build_doc_index$/  : # no index/' '# no index'; }
build() { (cd g && ./build.sh "$1"); }
step get get
# no march: the machine that runs it isn't this one. We don't use SQLite, but without it v0.19 doesn't compile (std/ensemble/client/util wants std/ensemble/ucan/context)
step configure sh -c 'cd g && ./configure --prefix=/opt/gerbil --disable-shared --enable-march= CC=$CC'
for s in prepare gambit boot-gxi stage0; do step $s build $s; done
[ "$(uname)" != OpenBSD ] || step libraries libraries
step stage1 build stage1
for s in headers sockopt lengths; do step $s $s; done
[ "$(uname)" != OpenBSD ] || step index index
for s in stdlib libgerbil; do step $s build $s; done
echo "== install"; (cd g && ./install.sh > ../install.log 2>&1) || { tail -20 install.log; exit 1; }
/opt/gerbil/bin/gxi --version
