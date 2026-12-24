#!/usr/bin/env python3
"""runners.py OURS: `fjerb actions runners`, variables and secrets with --org and --mine, and `repo checks`, on the test server at localhost:3118."""
import sys, os, json, subprocess, tempfile, time, urllib.request
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; K = int(time.time()); O = f'ru{K}'; D = f'{O}/one'; n = bad = 0
token = dict(l.split() for l in open('.out/tokens'))['drew']; home = tempfile.mkdtemp(); os.makedirs(f'{home}/.local/share/forgejo-cli'); json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': token}}}, open(f'{home}/.local/share/forgejo-cli/keys.json', 'w'))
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
sha = api('GET', f'/repos/{D}/branches/main')['commit']['id']; ok('no checks', run('repo', 'checks', '-r', D), err='No checks'); ok('set one', run('repo', 'set-check', 'main', 'lint', 'success', '-d', 'All fine', '-u', 'https://example.com/1', '-r', D), out=f'Reported lint for {sha[:10]}\n'); ok('set another', run('repo', 'set-check', sha, 'build', 'failure', '-r', D), out=None)
r = run('repo', 'checks', '-r', D); true('checks', 'lint: All fine https://example.com/1\n' in r.stdout and 'build\n' in r.stdout and r.stdout.count('\n') == 2, r); ok('bad state', run('repo', 'set-check', 'main', 'x', 'fine', '-r', D), 2, err='invalid value'); ok('no such commit', run('repo', 'set-check', 'none', 'x', 'success', '-r', D), 1, err='not found')
print(f'runners: {n - bad} of {n} right'); sys.exit(bool(bad))
