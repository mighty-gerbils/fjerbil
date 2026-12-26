"""stress.py OURS TIMES AT-ONCE: runs a few commands many times, to find one that hangs. After 20 seconds it's looked at five times in two seconds.
It's WRONG when it never ends (60 seconds), or when an answer is there each time and it doesn't read it. Only waiting for the server isn't: Forgejo runs on the same machine, and GitHub's Macs are slow."""
import sys, os, re, time, subprocess, concurrent.futures as cf
s = open('test/prs.py').read(); s = s[:s.index("ok('no title'")]
sys.argv = [sys.argv[0], sys.argv[1], *sys.argv[2:]]; exec(compile(s, 'test/prs.py', 'exec'))
times, atonce = int(sys.argv[2]), int(sys.argv[3]); slow = []
C = [(['pr', 'create', '--body', 'x'], 'p'), (['repo', 'view'], 'p'), (['pr', 'search'], 'p'), (['branch', 'list'], 'p')]
def one(i):
    c, d = C[i % len(C)]; a = time.time(); p = subprocess.Popen([OURS, *c], cwd=f'{home}/{d}', stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, env=ENV)
    try: p.communicate(timeout=20)
    except subprocess.TimeoutExpired:
        what = ''; port = re.search(r':(\d+)', H)[1]; unread = 0
        for _ in range(5):   # bytes that the system has for a program that asked the server: the second column
            if sys.platform == 'darwin':
                mine = re.findall(r'[:.](\d+)->\S*[:.]' + port, subprocess.run(['lsof', '-nP', '-a', '-iTCP', '-p', str(p.pid)], capture_output=True, text=True).stdout)
                l = [(x[5], x[1], x[2]) for x in map(str.split, subprocess.run(['netstat', '-an', '-p', 'tcp'], capture_output=True, text=True).stdout.split('\n')) if len(x) > 5 and x[4].endswith('.' + port) and x[3].split('.')[-1] in mine]
            else: l = [tuple(x.split()[:3]) for x in subprocess.run(['ss', '-tnpH'], capture_output=True, text=True).stdout.split('\n') if f'pid={p.pid},' in x]
            what += f'connections (state, unread, unsent): {l}\n'; unread += any(int(x[1]) for x in l); time.sleep(0.4)
        if sys.platform == 'darwin': what += subprocess.run(f'ps -o pid,stat,time,command -p {p.pid}; sample {p.pid} 1 | sed -n "/Call graph/,/Binary Images/p" | head -60', shell=True, capture_output=True, text=True).stdout
        else: what += open(f'/proc/{p.pid}/wchan').read() + ' ' + open(f'/proc/{p.pid}/syscall').read() + subprocess.run(['ls', '-l', f'/proc/{p.pid}/fd'], capture_output=True, text=True).stdout
        try: p.communicate(timeout=60); how = f'ended after {time.time()-a:.0f} s'
        except subprocess.TimeoutExpired: p.kill(); p.communicate(); how = 'WRONG: never ended'
        slow.append((c, 'WRONG: an answer that it did not read' if unread == 5 else how, what))
    return time.time() - a
with cf.ThreadPoolExecutor(atonce) as ex: T = sorted(ex.map(one, range(times)))
print(f'{times} times, {atonce} at once: median {T[len(T)//2]:.2f} s, longest {T[-1]:.2f} s, {len(slow)} over 20 s')
for c, how, what in slow[:3]: print('SLOW', c, how); print(what[:9000])
sys.exit(any('WRONG' in how for _, how, _ in slow))
