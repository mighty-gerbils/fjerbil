#!/usr/bin/env python3
"""remotes.py OURS: which address is asked for a git remote that uses SSH on another port, with made-up servers."""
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
    n += 1; asked.clear(); home = tempfile.mkdtemp(); os.makedirs(f'{home}/.local/share/forgejo-cli'); os.makedirs(f'{home}/p')
    json.dump({'hosts': {h: {'type': 'Application', 'token': 'x'} for h in hosts}, 'aliases': aliases}, open(f'{home}/.local/share/forgejo-cli/keys.json', 'w'))
    subprocess.run(['git', 'init', '-q', f'{home}/p'], check=True, env={'PATH': '/bin:/usr/bin', 'HOME': home}); open(f'{home}/p/.git/config', 'a').write(f'[remote "origin"]\n\turl = {remote}\n')
    r = subprocess.run([OURS, 'repo', 'view', *args], cwd=f'{home}/p', capture_output=True, text=True, timeout=30, env={'HOME': home, 'PATH': '/nothing'})
    if (set(asked) != {want} if want else asked) or r.returncode != 1 or not r.stderr.startswith('Error: '): bad += 1; print('WRONG', what, asked, r)
W, S, O = f'127.0.0.1:{web}', f'127.0.0.1:{ssh}', f'127.0.0.1:{other}'
check('as signed in', f'ssh://git@{S}/drew/one.git', [W], 'web'); check('an alias wins', f'ssh://git@{S}/drew/one.git', [W], 'other', {S: O}); check('--host wins', f'ssh://git@{S}/drew/one.git', [W], 'other', args=('drew/one', '--host', O))
check('not signed in: no port', f'ssh://git@{S}/drew/one.git', [], None); check('several: no port', f'ssh://git@{S}/drew/one.git', [W, O], None); check('without a port', f'ssh://git@{S}/drew/one.git', ['127.0.0.1', W], None); check('another host', f'ssh://git@{S}/drew/one.git', ['127.0.0.2:1'], None)
check('https keeps its port', f'https://{W}/drew/one.git', [O], 'web')
# whoever reads our output may leave: no complaint
r = subprocess.run(['sh', '-c', '"$0" --help | head -c 1; "$0" completion bash | head -c 1', OURS], capture_output=True, text=True); n += 1
if r.stderr or len(r.stdout) != 2: bad += 1; print('WRONG a reader that leaves', r)
print(f'remotes: {n - bad} of {n} right'); sys.exit(bool(bad))
