"""stress.py OURS TIMES AT-ONCE: runs a few commands many times; one that takes 20 seconds is reported, with what the system says it does"""
import sys, os, re, time, subprocess, concurrent.futures as cf
s = open('test/prs.py').read(); s = s[:s.index("ok('no title'")]
sys.argv = [sys.argv[0], sys.argv[1], *sys.argv[2:]]; exec(compile(s, 'test/prs.py', 'exec'))
times, atonce = int(sys.argv[2]), int(sys.argv[3]); slow = []
C = [(['pr', 'create', '--body', 'x'], 'p'), (['repo', 'view'], 'p'), (['pr', 'search'], 'p'), (['branch', 'list'], 'p')]
def one(i):
    c, d = C[i % len(C)]; a = time.time(); p = subprocess.Popen([OURS, *c], cwd=f'{home}/{d}', stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, env=ENV)
    try: p.communicate(timeout=20)
    except subprocess.TimeoutExpired:
        what = ''
        if sys.platform == 'darwin': what = subprocess.run(f'ps -o pid,stat,time,command -p {p.pid}; sample {p.pid} 1 | head -120; lsof -nP -p {p.pid} | tail -12', shell=True, capture_output=True, text=True).stdout
        else: what = open(f'/proc/{p.pid}/wchan').read() + ' ' + open(f'/proc/{p.pid}/syscall').read() + subprocess.run(['ls', '-l', f'/proc/{p.pid}/fd'], capture_output=True, text=True).stdout
        try: p.communicate(timeout=40); how = f'ended after {time.time()-a:.0f} s'
        except subprocess.TimeoutExpired: p.kill(); p.communicate(); how = 'never ended'
        slow.append((c, how, what))
    return time.time() - a
with cf.ThreadPoolExecutor(atonce) as ex: T = sorted(ex.map(one, range(times)))
print(f'{times} times, {atonce} at once: median {T[len(T)//2]:.2f} s, longest {T[-1]:.2f} s, {len(slow)} over 20 s')
for c, how, what in slow[:3]: print('SLOW', c, how); print(what[:9000])
sys.exit(bool(slow))
