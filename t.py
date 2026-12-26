import subprocess, sys, time, statistics
def t(p):
    a = time.perf_counter(); subprocess.run([p], stdout=subprocess.DEVNULL); return (time.perf_counter() - a) * 1000
for _ in range(3): print({p.split('/')[-1]: round(statistics.median(t(p) for _ in range(31)), 1) for p in sys.argv[1:]})
for _ in range(3):
    for p in sys.argv[1:]: subprocess.run(['sudo', 'purge']); print('not in memory', p.split('/')[-1], round(t(p), 1))
