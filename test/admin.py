#!/usr/bin/env python3
"""admin.py OURS: `fjerb admin`, on the test server at localhost:3118."""
from where import KEYS
import sys, os, json, re, subprocess, tempfile, time, base64, urllib.request, urllib.error
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; K = int(time.time()); U = f'ad{K}'; n = bad = 0
tokens = dict(l.split() for l in open('.out/tokens')); homes = {}
for u in ('drew', 'ann'):
    homes[u] = tempfile.mkdtemp(); os.makedirs(f'{homes[u]}/{KEYS}'); json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': tokens[u]}}}, open(f'{homes[u]}/{KEYS}/keys.json', 'w'))
def run(*a, say='', u='drew'): return subprocess.run([OURS, 'admin', *a], cwd=homes[u], input=say, capture_output=True, text=True, timeout=40, env={'HOME': homes[u], 'PATH': '/bin:/usr/bin', 'FJ_FALLBACK_HOST': H})
def ok(what, r, status=0, out='', err=''):
    global n, bad
    n += 1
    if r.returncode != status or (out is not None and r.stdout != out) or err not in r.stderr: bad += 1; print('WRONG', what, r.returncode, repr(r.stdout[-600:]), r.stderr[-600:])
def true(what, x, more=''):
    global n, bad
    n += 1
    if not x: bad += 1; print('WRONG', what, more)
def api(m, p, b=None, auth='token ' + tokens['drew']):   # the answer, or the status when it's an error
    try: t = urllib.request.urlopen(urllib.request.Request(H + '/api/v1' + p, json.dumps(b).encode() if b is not None else None, {'Content-Type': 'application/json', 'Authorization': auth}, method=m)).read()
    except urllib.error.HTTPError as e: return e.code
    return json.loads(t) if t.strip() else None
basic = lambda u, p: 'Basic ' + base64.b64encode(f'{u}:{p}'.encode()).decode()
user = lambda u: next((x for x in api('GET', '/admin/users?limit=50') if x['login'] == u), None)

r = run('users', 'create', U, '-e', f'{U}@example.com', '--full-name', 'Ad Min'); m = re.fullmatch(f'Made the account {U}\nIts password: ([A-Za-z0-9]{{20}})\n', r.stdout); true('create', m and r.returncode == 0, r)
true('its password has to be changed', api('GET', '/user', auth=basic(U, m[1])) == 403); true('its name', user(U)['full_name'] == 'Ad Min'); ok('again', run('users', 'create', U, '-e', 'x@example.com'), 1, err='already exists')
ok('without an address', run('users', 'create', U + 'z'), 2, err='--email')
ok('own password', run('users', 'create', U + 'b', '-e', f'{U}b@example.com', '--password-stdin', '--admin', '--restricted', say='correct horse\nmore\n'), out=f'Made the account {U}b\n'); x = api('GET', '/user', auth=basic(U + 'b', 'correct horse')); true('it works', isinstance(x, dict) and x['is_admin'] and x['restricted'], x)
r = run('users', 'create', U + 'c', '-e', f'{U}c@example.com', '--keep-password'); true('keep', isinstance(api('GET', '/user', auth=basic(U + 'c', r.stdout.split()[-1])), dict), r)
r = run('users', 'list'); true('list', f'{U} <{U}@example.com>, last here never\n' in r.stdout and re.search(rf'{U}b <{U}b@example.com> \(administrator, restricted\), last here ', r.stdout), r); ok('not for ann', run('users', 'list', u='ann'), 1, err='site admin')
ok('lock', run('users', 'edit', U + 'c', '--lock', '--admin'), out=f'Changed the account {U}c\n'); x = user(U + 'c'); true('locked', x['prohibit_login'] and x['is_admin']); true('says so', f'{U}c <{U}c@example.com> (administrator, locked)' in run('users', 'list').stdout); ok('unlock', run('users', 'edit', U + 'c', '--unlock', '--no-admin', '--restricted'), out=None); x = user(U + 'c'); true('unlocked', not x['prohibit_login'] and not x['is_admin'] and x['restricted']); ok('not restricted', run('users', 'edit', U + 'c', '--unrestricted', '--email', f'{U}cc@example.com'), out=None); x = user(U + 'c'); true('changed', not x['restricted'] and x['email'] == f'{U}cc@example.com', x)
ok('both', run('users', 'edit', U + 'c', '--lock', '--unlock'), 2, err='cannot be used with'); ok('nothing', run('users', 'edit', U + 'c'), 1, err='Nothing to change'); ok('nobody', run('users', 'edit', U + 'none', '--lock'), 1, err='does not exist')
r = run('users', 'edit', U + 'c', '--new-password'); true('new password', r.stdout.startswith(f'Changed the account {U}c\nIts password: ') and api('GET', '/user', auth=basic(U + 'c', r.stdout.split()[-1])) == 403, r); ok('own new password', run('users', 'edit', U, '--password-stdin', say='battery staple'), out=None); true('accepted', api('GET', '/user', auth=basic(U, 'battery staple')) != 401); true('the old one is out', api('GET', '/user', auth=basic(U, m[1])) == 401)

r = run('tokens', 'create', U + 'b', 'one', '--scope', 'read:user', '-s', 'read:repository'); t = r.stdout.strip(); true('token', re.fullmatch('[0-9a-f]{40}', t) and "isn't shown again" in r.stderr, r); true('it works', api('GET', '/user', auth='token ' + t)['login'] == U + 'b'); true('for that only', api('POST', '/user/repos', {'name': 'x'}, 'token ' + t) == 403)
r = run('tokens', 'list', U + 'b'); true('tokens', r.stdout.startswith('one (read:') and 'read:user' in r.stdout and 'read:repository' in r.stdout, r); ok('no scope', run('tokens', 'create', U, 'x'), 2, err='--scope'); ok('no such scope', run('tokens', 'create', U, 'x', '-s', 'fly'), 1, out=None); ok('delete it, no', run('tokens', 'delete', U + 'b', 'one', say='n\n'), 1, out=None, err='Nothing was changed'); ok('delete it', run('tokens', 'delete', U + 'b', 'one', '-y'), out=f'Deleted the token one of {U}b\n'); ok('none left', run('tokens', 'list', U + 'b'), err='has no access tokens'); true('is out', api('GET', '/user', auth='token ' + t) == 401)

api('POST', f'/admin/users/{U}/orgs', {'username': U + 'o', 'full_name': 'The Org', 'visibility': 'private'}); orgs = ''.join(run('orgs', '-p', str(p)).stdout for p in range(1, 4)); true('orgs', f'{U}o (The Org), private\n' in orgs, orgs)
ok('emails', run('emails', U + 'b@'), out=f'{U}b@example.com: {U}b\n'); true('all emails', 'ann@example.com: ann\n' in ''.join(run('emails', '-p', str(p)).stdout for p in range(1, 4))); ok('no such', run('emails', f'none{K}'), err='No addresses')
ok('rename', run('users', 'rename', U + 'c', U + 'd'), out=f'Renamed {U}c to {U}d\n'); ok('taken', run('users', 'rename', U + 'd', 'ann'), 1, err='already taken'); ok('delete, no', run('users', 'delete', U + 'd', say='\n'), 1, out=None, err='Nothing was changed'); ok('delete', run('users', 'delete', U + 'd', '--yes'), out=f'Deleted {U}d\n'); true('is gone', not user(U + 'd'))
ok('has an organisation', run('users', 'delete', U, '-y'), 1, err='organizations'); true('still there', user(U)); ok('purge', run('users', 'delete', U, '--purge', '-y'), out=f'Deleted {U}\n'); true('gone too', not user(U)); ok('and the other', run('users', 'delete', U + 'b', '-y'), out=None)

r = run('cron', 'list'); true('cron', re.search(r'^update_mirrors \(@every 10m\): last .*, next .*$', r.stdout, re.M) and r.stdout.count('\n') == len(api('GET', '/admin/cron?limit=50')), r); k = lambda: next(x for x in api('GET', '/admin/cron?limit=50') if x['name'] == 'check_repo_stats')['exec_times']; was = k(); ok('run', run('cron', 'run', 'check_repo_stats'), out='Started check_repo_stats\n')
for _ in range(40):
    if k() > was: break
    time.sleep(0.1)
true('it ran', k() > was); ok('no such task', run('cron', 'run', 'none'), 1, err='not found')
r = run('runners', 'add', f'r{K}', '-d', 'For all'); true('runner', re.fullmatch(r'uuid: \S+\ntoken: \S+\n', r.stdout), r); m = re.search(rf'^(\d+) r{K} \(offline\).* For all$', run('runners', 'list').stdout, re.M); true('is listed', m); true('for the whole forge', m and api('GET', f'/admin/actions/runners/{m[1]}')['owner_id'] == 0); ok('delete the runner', run('runners', 'delete', m[1] if m else '0'), out=None); true('no more', f'r{K}' not in run('runners', 'list').stdout)
ok('unadopted', run('unadopted', 'list'), err='No such folders'); ok('adopt', run('unadopted', 'adopt', 'drew/none'), 1, err='not found'); ok('what', run('unadopted', 'adopt', 'none'), 1, err="isn't an owner and a name")
# the API's description calls the filter `pattern`, but Forgejo reads `query`. Its folders can't be made from here, so a made-up server says what it's asked
import http.server, threading
asked = []
class Made(http.server.BaseHTTPRequestHandler):
    def do_GET(self): asked.append(self.path); b = b'["drew/old"]'; self.send_response(200); self.send_header('Content-Length', str(len(b))); self.send_header('X-Total-Count', '1'); self.end_headers(); self.wfile.write(b)
    def log_message(self, *a): pass
s = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Made); threading.Thread(target=s.serve_forever, daemon=True).start()
ok('folders', run('unadopted', 'list', 'drew/*', '-H', f'http://127.0.0.1:{s.server_port}'), out='drew/old\n'); true('the filter', asked and 'query=drew%2F' in asked[0], asked)
# a server west of UTC: somebody who never signed in has a date in 1969
class West(Made):
    def do_GET(self):
        l = [{'id': i, 'login': f'u{i}', 'email': 'e', 'active': True, 'last_login': d} for i, d in enumerate(['1969-12-31T17:00:00-07:00', '1970-01-01T01:00:00+01:00', '0001-01-01T00:00:00Z', '2026-12-25T17:00:00-07:00'])]
        b = json.dumps(l).encode(); self.send_response(200); self.send_header('Content-Length', str(len(b))); self.send_header('X-Total-Count', '4'); self.end_headers(); self.wfile.write(b)
w = http.server.ThreadingHTTPServer(('127.0.0.1', 0), West); threading.Thread(target=w.serve_forever, daemon=True).start()
r = run('users', 'list', '-H', f'http://127.0.0.1:{w.server_port}'); true('never, in another time zone', ['never' in l for l in r.stdout.splitlines()[:4]] == [True, True, True, False], r)
print(f'admin: {n - bad} of {n} right'); sys.exit(bool(bad))
