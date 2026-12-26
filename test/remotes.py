#!/usr/bin/env python3
"""remotes.py OURS: which address is asked for a git remote that uses SSH on another port, with made-up servers."""
from where import KEYS
import sys, os, json, socket, subprocess, tempfile, threading
OURS = os.path.abspath(sys.argv[1]); n = bad = 0; asked = []
def listen(name):   # says who was asked; hangs up at once
    s = socket.create_server(('127.0.0.1', 0))
    def serve():
        while True:
            c, _ = s.accept(); asked.append(name); c.close()
    threading.Thread(target=serve, daemon=True).start(); return s.getsockname()[1]
web, ssh, other = listen('web'), listen('ssh'), listen('other')
def check(what, remote, hosts, want, aliases={}, args=()):
    global n, bad
    n += 1; asked.clear(); home = tempfile.mkdtemp(); os.makedirs(f'{home}/{KEYS}'); os.makedirs(f'{home}/p')
    json.dump({'hosts': {h: {'type': 'Application', 'token': 'x'} for h in hosts}, 'aliases': aliases}, open(f'{home}/{KEYS}/keys.json', 'w'))
    subprocess.run(['git', 'init', '-q', f'{home}/p'], check=True, env={'GIT_CONFIG_NOSYSTEM': '1', 'PATH': '/bin:/usr/bin', 'HOME': home}); open(f'{home}/p/.git/config', 'a').write(f'[remote "origin"]\n\turl = {remote}\n')
    r = subprocess.run([OURS, 'repo', 'view', *args], cwd=f'{home}/p', capture_output=True, text=True, timeout=30, env={'HOME': home, 'PATH': '/nothing'})
    if (set(asked) != {want} if want else asked) or r.returncode != 1 or not r.stderr.startswith('Error: '): bad += 1; print('WRONG', what, asked, r)
W, S, O = f'127.0.0.1:{web}', f'127.0.0.1:{ssh}', f'127.0.0.1:{other}'
check('as signed in', f'ssh://git@{S}/drew/one.git', [W], 'web'); check('an alias wins', f'ssh://git@{S}/drew/one.git', [W], 'other', {S: O}); check('--host wins', f'ssh://git@{S}/drew/one.git', [W], 'other', args=('drew/one', '--host', O))
check('not signed in: no port', f'ssh://git@{S}/drew/one.git', [], None); check('several: no port', f'ssh://git@{S}/drew/one.git', [W, O], None); check('without a port', f'ssh://git@{S}/drew/one.git', ['127.0.0.1', W], None); check('another host', f'ssh://git@{S}/drew/one.git', ['127.0.0.2:1'], None)
check('https keeps its port', f'https://{W}/drew/one.git', [O], 'web')
# not on a branch, as with jj, and several remotes
h = tempfile.mkdtemp(); E = {'PATH': '/bin:/usr/bin', 'HOME': h}; g = lambda *a: subprocess.run(['git', '-C', h, *a], check=True, capture_output=True, env=E); g('init', '-q', '-b', 'main'); g('remote', 'add', 'origin', f'http://{W}/me/one.git'); g('remote', 'add', 'upstream', f'http://{O}/drew/one.git'); g('-c', 'user.name=d', '-c', 'user.email=d@example.com', 'commit', '-q', '--allow-empty', '-m', 'x')
for what, before, args, want in (('on a branch: say which', None, (), None), ('detached: origin', ('checkout', '-q', '--detach'), (), 'web'), ('detached, -R', None, ('-R', 'upstream'), 'other'), ('detached, a setting', ('config', 'fjerb.remote', 'upstream'), (), 'other'), ('no origin', ('remote', 'remove', 'origin'), (), 'other')):
    if before: g(*before)
    asked.clear(); r = subprocess.run([OURS, 'repo', 'view', *args], cwd=h, capture_output=True, text=True, timeout=30, env={'HOME': h, 'PATH': '/nothing'}); n += 1
    if set(asked) != ({want} if want else set()) or r.returncode != 1: bad += 1; print('WRONG', what, asked, r)
# whoever reads our output may leave: no complaint
r = subprocess.run(['sh', '-c', '"$0" --help | head -c 1; "$0" completion bash | head -c 1', OURS], capture_output=True, text=True); n += 1
if r.stderr or len(r.stdout) != 2: bad += 1; print('WRONG a reader that leaves', r)
print(f'remotes: {n - bad} of {n} right'); sys.exit(bool(bad))
