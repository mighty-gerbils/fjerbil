mkdir plain small ditto; tar xJf fjerb.tar.xz -C plain
tar --hfsCompression -xJf fjerb.tar.xz -C small && echo "tar takes --hfsCompression"
ditto --hfsCompression plain/fjerb ditto/fjerb
for d in plain small ditto; do echo "== $d"; ls -lO $d/fjerb; du -k $d/fjerb; codesign -v $d/fjerb && echo "signature right"; $d/fjerb version --verbose; done
cp small/fjerb copy; install -m755 small/fjerb installed; mv small/fjerb moved; echo "== cp, install, mv"; du -k copy installed moved
cat > t.py <<'P'
import subprocess, time, statistics
def t(p, n=31):
    l = []
    for _ in range(n):
        a = time.perf_counter(); subprocess.run([p, 'version'], stdout=subprocess.DEVNULL); l.append(time.perf_counter() - a)
    return round(statistics.median(l) * 1000, 1)
for _ in range(3): print({p: t(p) for p in ('plain/fjerb', 'moved', 'ditto/fjerb')})
P
python3 t.py; sudo purge; for p in plain/fjerb moved; do sudo purge; /usr/bin/time -p $p version; done
