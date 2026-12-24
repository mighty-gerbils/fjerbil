#!/usr/bin/env python3
"""releases.py OURS: what `fjerb release` has and fj hasn't: latest, download, replace and asset rename, on the test server at localhost:3118."""
import sys, os, json, subprocess, tempfile, time, urllib.request
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; K = int(time.time()); D = f'drew/rl{K}'; n = bad = 0
token = dict(l.split() for l in open('.out/tokens'))['drew']; home = tempfile.mkdtemp(); os.makedirs(f'{home}/.local/share/forgejo-cli'); json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': token}}}, open(f'{home}/.local/share/forgejo-cli/keys.json', 'w'))
def run(*a): return subprocess.run([OURS, 'release', *a, '-r', D], cwd=home, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=40, env={'HOME': home, 'PATH': '/nothing', 'FJ_FALLBACK_HOST': H})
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
def put(f, t): open(f'{home}/{f}', 'w').write(t)
def get(f): return open(f'{home}/{f}', newline='').read()
def files(): return sorted(a['name'] for a in api('GET', f'/repos/{D}/releases/tags/v2')['assets'])
api('POST', '/user/repos', {'name': D[5:], 'auto_init': True, 'default_branch': 'main'}); ok('none yet', run('latest'), 1, err='not found')
put('a.txt', 'one'); put('b.txt', 'two'); put('c.zip', 'three')
true('made', run('create', 'v1', '--create-tag', '--body', 'x').returncode == 0 and run('create', 'v2', '--create-tag', '--body', 'About it', '--attach', 'a.txt', '--attach', 'b.txt', '--attach', 'c.zip').returncode == 0 and run('create', 'v3', '--create-tag', '--body', 'x', '--prerelease').returncode == 0)
r = run('latest'); true('latest', r.returncode == 0 and 'v2' in r.stdout and 'About it' in r.stdout, r); true('latest --json', json.loads(run('latest', '--json').stdout)['name'] == 'v2')
r = run('download', '--dir', 'x/y'); true('all of the latest', r.returncode == 0 and sorted(os.listdir(f'{home}/x/y')) == ['a.txt', 'b.txt', 'c.zip'] and get('x/y/c.zip') == 'three', r); r = run('download', 'v2', '-p', '*.txt', '-d', 'z'); true('a pattern', sorted(os.listdir(f'{home}/z')) == ['a.txt', 'b.txt'], r); r = run('download', 'v2', '-p', '?.zip', '-p', 'a*', '-d', 'q/'); true('two patterns', sorted(os.listdir(f'{home}/q')) == ['a.txt', 'c.zip'], r)
os.remove(f'{home}/a.txt'); r = run('download', '-p', '*.txt'); true('one is there', r.returncode == 1 and 'b.txt is there already' in r.stderr and not os.path.exists(f'{home}/a.txt'), r); put('b.txt', 'a longer text'); r = run('download', '-p', '*.txt', '--force'); true('force', r.returncode == 0 and (get('a.txt'), get('b.txt')) == ('one', 'two'), r)
ok('no such file', run('download', '-p', 'z*'), 1, err='no files like that'); ok('no files at all', run('download', 'v1'), 1, err='no files like that'); ok('no such release', run('download', 'v9'), 1, err='could not find release v9')
put('a.txt', 'new'); put('d.txt', 'four'); ok('replace', run('replace', 'v2', 'a.txt', f'{home}/d.txt'), out='Replaced a.txt\nAttached d.txt\n'); true('the files', files() == ['a.txt', 'b.txt', 'c.zip', 'd.txt'], files()); run('download', '-p', 'a.txt', '-d', 'n'); true('is the new one', get('n/a.txt') == 'new'); ok('one is missing', run('replace', 'v2', 'a.txt', 'none'), 1, out=None); true('nothing changed', files() == ['a.txt', 'b.txt', 'c.zip', 'd.txt'])
ok('rename', run('asset', 'rename', 'v2', 'd.txt', 'e.txt'), out='Renamed d.txt to e.txt\n'); true('renamed', files() == ['a.txt', 'b.txt', 'c.zip', 'e.txt']); ok('rename none', run('asset', 'rename', 'v2', 'd.txt', 'e.txt'), 1, err='asset not found')
print(f'releases: {n - bad} of {n} right'); sys.exit(bool(bad))
