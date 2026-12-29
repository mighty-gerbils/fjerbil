#!/usr/bin/env python3
"""runners.py OURS: `fjerb actions runners`, variables and secrets with --org and --mine, and `repo checks`, on the test server at localhost:3118."""
from where import KEYS
import sys, os, json, subprocess, tempfile, time, urllib.request
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; K = int(time.time()); O = f'ru{K}'; D = f'{O}/one'; n = bad = 0
token = dict(l.split() for l in open('.out/tokens'))['drew']; home = tempfile.mkdtemp(); os.makedirs(f'{home}/{KEYS}'); json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': token}}}, open(f'{home}/{KEYS}/keys.json', 'w'))
def run(*a): return subprocess.run([OURS, *a], cwd=home, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=40, env={'HOME': home, 'PATH': '/nothing', 'FJ_FALLBACK_HOST': H})
def ok(what, r, status=0, out='', err=''):
    global n, bad
    n += 1
    if r.returncode != status or (out is not None and r.stdout != out) or err not in r.stderr: bad += 1; print('WRONG', what, r.returncode, repr(r.stdout[-600:]), r.stderr[-600:])
def true(what, x, more=''):
    global n, bad
    n += 1
    if not x: bad += 1; print('WRONG', what, more)
def api(m, p, b=None):
    q = urllib.request.Request(H + '/api/v1' + p, json.dumps(b).encode() if b is not None else None, {'Content-Type': 'application/json', 'Authorization': 'token ' + token}, method=m); t = urllib.request.urlopen(q).read()
    return json.loads(t) if t.strip() else None
api('POST', '/orgs', {'username': O}); api('POST', f'/orgs/{O}/repos', {'name': 'one', 'auto_init': True, 'default_branch': 'main'})
for where, base in ((('-r', D), f'/repos/{D}'), (('--org', O), f'/orgs/{O}'), (('--mine',), '/user')):
    w = where[0]; V, S, Q = f'V{K}', f'S{K}', f'r{K}'; mine = lambda: [x for x in api('GET', f'{base}/actions/runners?limit=50') if x['name'] == Q]
    r = run('actions', 'runners', 'add', Q, '-d', 'A test', *where); true(f'{w} add a runner', r.returncode == 0 and r.stdout.startswith('uuid: ') and '\ntoken: ' in r.stdout and 'uuid: ' + mine()[0]['uuid'] in r.stdout, r); i = mine()[0]['id']
    r = run('actions', 'runners', 'list', *where); true(f'{w} list', f'{i} {Q} (offline) - A test\n' in r.stdout, r); ok(f'{w} delete', run('actions', 'runners', 'delete', str(i), *where), out=f'Deleted runner {i}\n'); true(f'{w} gone', not mine())
    ok(f'{w} create a variable', run('actions', 'variables', 'create', V, 'one', *where), out=None); r = run('actions', 'variables', 'list', *where); true(f'{w} variables', f'{V} = one\n' in r.stdout, r); ok(f'{w} again', run('actions', 'variables', 'create', V, 'two', *where), 1, err='already exists'); ok(f'{w} force', run('actions', 'variables', 'create', V, 'two', '--force', *where), out=None); r = run('actions', 'variables', 'list', '--json', *where); true(f'{w} changed', any(x['name'] == V and x['data'] == 'two' for x in json.loads(r.stdout)), r)
    r = run('actions', 'variables', 'delete', V, *where); true(f'{w} delete it', r.returncode == 0 and V not in run('actions', 'variables', 'list', *where).stdout, r)
    ok(f'{w} create a secret', run('actions', 'secrets', 'create', S, 'x', *where), out=None); r = run('actions', 'secrets', 'list', *where); true(f'{w} secrets', f') {S}\n' in r.stdout, r); ok(f'{w} delete the secret', run('actions', 'secrets', 'delete', S, *where), out=None); true(f'{w} no secret', S not in run('actions', 'secrets', 'list', *where).stdout)
ok('no such organisation', run('actions', 'runners', 'list', '--org', 'nosuchorg'), 1, err='not found'); ok('both', run('actions', 'runners', 'list', '--org', O, '--mine'), 2, err='cannot be used with'); ok('none', run('actions', 'runners', 'list', '-r', D), err='No runners')
# Jobs that wait, with runners that we play ourselves: Forgejo's protocol for them takes JSON
import base64
def rpc(r, m, b): urllib.request.urlopen(urllib.request.Request(f'{H}/api/actions/runner.v1.RunnerService/{m}', json.dumps(b).encode(), {'Content-Type': 'application/json', 'x-runner-uuid': r['uuid'], 'x-runner-token': r['token']})).read()
def jobs(*a): r = run('actions', 'runners', 'jobs', *a); return sorted(r.stdout.splitlines()) if r.returncode == 0 else r
ok('no jobs', run('actions', 'runners', 'jobs', '-r', D), err='No jobs wait or run')
W = 'on: [push]\njobs:\n  build:\n    name: Build it\n    runs-on: gpu{K}\n    steps: [{run: "true"}]\n  many:\n    runs-on: [arm{K}, big{K}]\n    steps: [{run: "true"}]\n  after:\n    needs: [build]\n    runs-on: gpu{K}\n    steps: [{run: "true"}]\n'.replace('{K}', str(K))
api('POST', f'/repos/{D}/contents/.forgejo/workflows/a.yml', {'content': base64.b64encode(W.encode()).decode(), 'message': 'ci', 'branch': 'main'})
for _ in range(50):
    if len(jobs('-r', D)) == 2: break
    time.sleep(.2)
line = lambda name, state, labels: f'{D} #1 {name} ({state}): {labels}'
G, AB = f'gpu{K}', f'arm{K}, big{K}'; nobody = [line('Build it', 'no runner fits', G), line('many', 'no runner fits', AB)]
for where in (('-r', D), ('--org', O)): true(f'{where[0]} nobody can', jobs(*where) == nobody, jobs(*where))
true('--mine has none', not any(D in l for l in jobs('--mine'))); r = run('admin', 'runners', 'jobs'); true('admin', all(l in r.stdout.splitlines() for l in nobody), r)
ok('by label', run('actions', 'runners', 'jobs', '-l', G, '-r', D), out=nobody[0] + '\n'); ok('by labels', run('actions', 'runners', 'jobs', '-l', f'arm{K},big{K}', '-r', D), out=nobody[1] + '\n'); ok('one label is too few', run('actions', 'runners', 'jobs', '-l', f'arm{K}', '-r', D), err='No jobs')
r = run('actions', 'runners', 'jobs', '--json', '-r', D); true('jobs --json', sorted(x['name'] for x in json.loads(r.stdout)) == ['Build it', 'many'], r); ok('--json without any', run('actions', 'runners', 'jobs', '--json', '-l', 'nothing', '-r', D), out='[]\n')
# Forgejo 16 tells no address of a job: the same server, with that taken out on the way
import http.server, threading
class Old(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        r = urllib.request.urlopen(urllib.request.Request(H + self.path, headers={'Authorization': self.headers['Authorization']})); b = r.read()
        if '/runners/jobs' in self.path: b = json.dumps([{k: v for k, v in x.items() if k != 'html_url'} for x in json.loads(b) or []]).encode()
        self.send_response(200); [self.send_header(k, r.headers[k]) for k in ('Content-Type', 'X-Total-Count') if r.headers[k]]; self.send_header('Content-Length', str(len(b))); self.end_headers(); self.wfile.write(b)
    def log_message(self, *a): pass
old = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Old); threading.Thread(target=old.serve_forever, daemon=True).start(); port = old.server_port
json.dump({'hosts': {h: {'type': 'Application', 'token': token} for h in ('localhost:3118', f'localhost:{port}')}}, open(f'{home}/{KEYS}/keys.json', 'w'))
r = subprocess.run([OURS, '-H', f'http://localhost:{port}', 'actions', 'runners', 'jobs', '--org', O], cwd=home, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=40, env={'HOME': home, 'PATH': '/nothing'}); true('Forgejo 16', sorted(r.stdout.splitlines()) == nobody, r)
r = subprocess.run([OURS, 'actions', 'runners', 'jobs', '-r', f'http://localhost:{port}/{D}'], cwd=home, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=40, env={'HOME': home, 'PATH': '/nothing', 'FJ_FALLBACK_HOST': 'http://localhost:1'}); true('the server that --repo names', sorted(r.stdout.splitlines()) == nobody, r)
P = api('POST', f'/orgs/{O}/actions/runners', {'name': f'p{K}'}); rpc(P, 'Declare', {'version': 'v12.0.0', 'labels': [G, f'arm{K}']}); true('one is free', jobs('-r', D) == [line('Build it', 'a runner is free', G), nobody[1]], jobs('-r', D))
ok('list, own only', run('actions', 'runners', 'list', '-r', D), err='No runners'); r = run('actions', 'runners', 'list', '--all', '-r', D); true('list --all', f' p{K} (idle): {G}, arm{K}\n' in r.stdout, r); r = run('admin', 'runners', 'list', '--all'); true('admin list --all', f' p{K} (idle)' in r.stdout, r); true('admin list', f' p{K} ' not in run('admin', 'runners', 'list').stdout)
rpc(P, 'FetchTask', {'tasksVersion': 0}); true('one runs', jobs('-r', D) == [line('Build it', 'running', G), nobody[1]], jobs('-r', D))
D = f'{O}/two'; api('POST', f'/orgs/{O}/repos', {'name': 'two', 'auto_init': True, 'default_branch': 'main'}); sha = api('GET', f'/repos/{D}/branches/main')['commit']['id']; ok('no checks', run('repo', 'checks', '-r', D), err='No checks'); ok('set one', run('repo', 'set-check', 'main', 'lint', 'success', '-d', 'All fine', '-u', 'https://example.com/1', '-r', D), out=f'Reported lint for {sha[:10]}\n'); ok('set another', run('repo', 'set-check', sha, 'build', 'failure', '-r', D), out=None)
r = run('repo', 'checks', '-r', D); true('checks', 'lint: All fine https://example.com/1\n' in r.stdout and 'build\n' in r.stdout and r.stdout.count('\n') == 2, r); ok('bad state', run('repo', 'set-check', 'main', 'x', 'fine', '-r', D), 2, err='invalid value'); ok('no such commit', run('repo', 'set-check', 'none', 'x', 'success', '-r', D), 1, err='not found')
print(f'runners: {n - bad} of {n} right'); sys.exit(bool(bad))
