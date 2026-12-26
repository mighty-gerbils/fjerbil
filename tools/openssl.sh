#!/bin/sh
# openssl.sh FOLDER: a static OpenSSL of our own, with only what a TLS client needs (openssl-less.pl) and what fjerb's code names. For Macs, whose Gerbil has a shared one, and for Linux, where Alpine's has everything: that was 0.4 MB more in the packed program.
# Look for a new version before each release: its faults are ours. On a Mac it takes the certificates of macOS.
set -e; here=$(cd "$(dirname "$0")" && pwd)
v=4.1.1; sum=cb6a1080edd2f71fd0cf785d57df479fe67998aa166151f407cb50e50db8fc62; work=$(mktemp -d); cd "$work"
curl -sSfL --retry 5 --retry-all-errors --retry-delay 20 -o openssl.tar.gz "https://github.com/openssl/openssl/releases/download/openssl-$v/openssl-$v.tar.gz"
if command -v openssl >/dev/null; then [ "$(openssl dgst -sha256 -r openssl.tar.gz | cut -c1-64)" = $sum ] || { echo "another openssl.tar.gz"; exit 1; }; elif command -v sha256sum >/dev/null; then echo "$sum  openssl.tar.gz" | sha256sum -c -; else echo "$sum  openssl.tar.gz" | shasum -a 256 -c -; fi
tar xzf openssl.tar.gz; cd "openssl-$v"
case "$(uname -s)-$(uname -m)" in
  *BSD-*) case "${FJERBIL_FOR:-$(uname -m)}" in amd64|x86_64) target=BSD-x86_64;; *) target=BSD-aarch64;; esac; export CC="${CC:-gcc}" MAKE=gmake; flags="-Os -fno-pie -fno-asynchronous-unwind-tables -fno-unwind-tables -ffunction-sections -fdata-sections";;
  Darwin-*) target=darwin64-$(uname -m)-cc; flags=-Os;;
  *) target=${OPENSSL_TARGET:-linux-$(uname -m)}; flags="-Os -fno-pie -fno-asynchronous-unwind-tables -fno-unwind-tables -ffunction-sections -fdata-sections";;
esac
certificates=/etc/ssl; [ "$(uname)" != NetBSD ] || certificates=/etc/openssl
perl "$here/openssl-less.pl"
./Configure "$target" --prefix="$1" --openssldir=$certificates --libdir=lib no-shared no-module no-tests no-apps no-docs \
  no-quic no-dtls no-cmp no-cms no-ts no-ocsp no-ct no-srp no-srtp no-gost no-comp no-async no-ssl-trace no-nextprotoneg no-legacy no-ec2m \
  no-aria no-idea no-seed no-rc2 no-rc5 no-md2 no-md4 no-mdc2 no-sm2 no-sm3 no-sm4 no-ml-dsa no-slh-dsa no-lms \
  no-argon2 no-bf no-blake2 no-camellia no-cast no-cmac no-dsa no-hmac-drbg-kdf no-ikev2kdf no-kbkdf no-krb5kdf no-ocb no-pvkkdf no-rc4 no-rmd160 no-siphash no-siv \
  no-snmpkdf no-srtpkdf no-sshkdf no-sskdf no-x942kdf no-x963kdf no-whirlpool no-ech no-rfc3779 no-multiblock no-http no-dgram no-psk no-secure-memory no-thread-pool no-integrity-only-ciphers $flags >configured 2>&1 || { tail -20 configured; exit 1; }
[ -z "$CONFIGURE_ONLY" ] || exit 0
"${MAKE:-make}" -j"$(getconf _NPROCESSORS_ONLN)" >made 2>&1 || { tail -40 made; exit 1; }
"${MAKE:-make}" install_dev >/dev/null; ls -l "$1/lib"
