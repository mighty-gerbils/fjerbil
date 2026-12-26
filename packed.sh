# The packer of the patched Gerbil sources in $1, with an installed Gerbil v0.19: its tests, and a program made with packed: #t
set -x; here=$PWD
src=$(cd "$1" && pwd); export GERBIL_PATH="$(mktemp -d)"; top=$(mktemp -d); cp -R "$src/src/std" "$top/std"; cd "$top/std"
gxc -O make/pack.ss; gxc -O make.ss; gxtest make/pack-test.ss || echo "TESTS WRONG"
mkdir "$top/t"; cd "$top/t"; for f in build-packed-exe packed-program ordinary-program lib; do cp "$src/src/gerbil/test/test-$f.ss" .; done; echo '(package: test)' > gerbil.pkg
chmod +x *.ss; gxi ./test-build-packed-exe.ss
b=$(dirname "$(find "$GERBIL_PATH" .gerbil -name test-packed-program -type f 2>/dev/null | head -1)")
ls -l $b; du -k $b/*; for p in $b/*; do $p; echo; GERBIL_PACKED_EXECUTABLE=/nowhere $p; echo; done
if [ "$(uname)" = Darwin ]; then
  ls -lO $b; codesign -v $b/test-packed-program && echo "signature right"
  cp $b/test-packed-program cp; cp -c $b/test-packed-program cpc; ditto $b/test-packed-program dit; install -m755 $b/test-packed-program ins; tar cf x.tar -C $b test-packed-program; mkdir u v; tar xf x.tar -C u; tar --hfsCompression -xf x.tar -C v
  du -k cp cpc dit ins u/* v/*; ls -lO cp cpc dit ins u v
fi
grep -c . /dev/null; cd "$top/t"; for o in "-s" "-Wl,-x,-S"; do cc -o "s$o" -x c - $o <<<'static int q(int x){return x*2;} int main(int c,char**v){return q(c)-2;}'; "./s$o"; echo "$o: $?"; ls -l "s$o"; done
[ "$(uname)" != Darwin ] || python3 "$here/t.py" $b/test-packed-program $b/test-ordinary-program
sw_vers; /usr/bin/tar --version; xz --version; for f in --arm64 --x86; do rm -rf z; mkdir z; tar cf - -C $b test-ordinary-program | xz $f --lzma2=preset=9e,lc=2,lp=2 > f.tar.xz; /usr/bin/tar -xf f.tar.xz -C z; cmp $b/test-ordinary-program z/test-ordinary-program && echo "FILTER $f: this tar reads it"; done
