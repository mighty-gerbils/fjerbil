#!/bin/sh
# mac-openssl.sh FOLDER: a static OpenSSL for a Mac, the version of Homebrew's gerbil-scheme-with-ssl, with the certificates of macOS
set -e
v=4.1.1; sum=cb6a1080edd2f71fd0cf785d57df479fe67998aa166151f407cb50e50db8fc62; work=$(mktemp -d); cd "$work"
curl -sSfL -o openssl.tar.gz "https://github.com/openssl/openssl/releases/download/openssl-$v/openssl-$v.tar.gz"
echo "$sum  openssl.tar.gz" | shasum -a 256 -c -
tar xzf openssl.tar.gz; cd "openssl-$v"
./Configure "darwin64-$(uname -m)-cc" --prefix="$1" --openssldir=/etc/ssl --libdir=lib no-shared no-tests no-apps -Os
make -j"$(sysctl -n hw.ncpu)" >/dev/null; make install_dev >/dev/null; ls -l "$1/lib"
