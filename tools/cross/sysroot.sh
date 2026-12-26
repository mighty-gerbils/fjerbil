#!/bin/sh
# sysroot.sh ARCH FOLDER: Alpine's C library, zlib and Linux's headers for another processor (Alpine's name for it), signed packages, unpacked into FOLDER. In an image of Alpine: nothing of it runs.
set -e
a=$1; s=$2; mkdir -p "$s/etc/apk/keys"
cp /usr/share/apk/keys/"$a"/* "$s/etc/apk/keys/"; cp /etc/apk/repositories "$s/etc/apk/"
apk add -q --root "$s" --arch "$a" --initdb --no-scripts musl-dev zlib-dev zlib-static linux-headers
ls -l "$s/usr/lib/libc.a" "$s/usr/lib/libz.a"
