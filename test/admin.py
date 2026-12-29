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

# quotas, for somebody of their own: other suites work as ann at the same time
P = f'qu{K}'; api('POST', '/admin/users', {'username': P, 'email': f'{P}@example.com', 'password': 'password1', 'must_change_password': False})
Q = lambda *a, **k: run('quota', *a, **k); R1, R2, G = f'r{K}', f's{K}', f'g{K}'; rule = lambda x: api('GET', f'/admin/quota/rules/{x}'); group = lambda: api('GET', f'/admin/quota/groups/{G}')
ok('rule', Q('rules', 'create', R1, '--limit', '1.5GB', '--for', 'assets:packages:all', '-f', 'git:lfs'), out=f'{R1}: 1.5 GB, assets:packages:all + git:lfs\n'); true('as asked', rule(R1) == {'name': R1, 'limit': 1500000000, 'subjects': ['size:assets:packages:all', 'size:git:lfs']}, rule(R1)); ok('rule again', Q('rules', 'create', R1, '-l', '1', '-f', 'all'), 1, err='already exists')
ok('no limit', Q('rules', 'create', R2, '-l', 'unlimited', '-f', 'all'), out=f'{R2}: no limit, all\n'); ok('a wrong subject', Q('rules', 'create', 'x', '-l', '1', '-f', 'size:all'), 2, err='invalid value'); ok('without a limit', Q('rules', 'create', 'x', '-f', 'all'), 2, err='--limit')
for s, want in (('2GiB', 2 << 30), ('500mb', 500000000), ('0', 0), ('1000', 1000), ('3 kB', 3000), ('0.5T', 500000000000), ('unlimited', -1)): r = Q('rules', 'edit', R1, '-l', s); true('size ' + s, r.returncode == 0 and rule(R1)['limit'] == want, (r, rule(R1)))
for s in ('', 'much', '5X', '1.5.2GB', '.', '-5', '9999999999TB', 'GB'): r = Q('rules', 'edit', R1, f'--limit={s}'); true('no size ' + s, r.returncode == 1 and "isn't a size" in r.stderr and rule(R1)['limit'] == -1, r)
ok('its subjects', Q('rules', 'edit', R1, '-f', 'assets:packages:all'), out=f'{R1}: no limit, assets:packages:all\n'); ok('nothing', Q('rules', 'edit', R1), 1, err='Nothing to change'); ok('no such rule', Q('rules', 'edit', 'none', '-l', '1'), 1, err='There is no rule none'); r = Q('rules', 'list'); true('rules', f'{R1}: no limit, assets:packages:all\n' in r.stdout and f'{R2}: no limit, all\n' in r.stdout, r)
ok('a group with no such rule', Q('groups', 'create', G, '-r', 'none'), 1, err='There is no rule none'); true('made neither', group() == 404 and rule('none') == 404)
ok('group', Q('groups', 'create', G, '--rule', R1), out=f'{G}\n  {R1}: no limit, assets:packages:all\n'); ok('an empty one', Q('groups', 'create', G + 'e'), out=f'{G}e\n  no rules\n'); r = Q('groups', 'list'); true('groups', f'{G}\n  {R1}: no limit, assets:packages:all\n' in r.stdout and f'{G}e\n  no rules\n' in r.stdout, r); ok('nobody in it', Q('groups', 'users', G), err=f'Nobody is in the group {G}')
r = Q('groups', 'add-user', G, P); true('in it', r.returncode == 0 and r.stdout == f'{P} is in the group {G} now\n' and "Forgejo refuses them: git:all, repos:all, git:lfs, assets:attachments:releases, assets:attachments:issues, assets:artifacts, assets:wiki\n" in r.stderr, r)
api('POST', '/admin/users/' + P + '/repos', {'name': f'q{K}', 'auto_init': True}); write = lambda f: api('POST', f'/repos/{P}/q{K}/contents/{f}', {'content': 'eA=='}, basic(P, 'password1')); true('Forgejo does refuse', write('a') == 413, 'or this Forgejo thinks otherwise')
ok('who', Q('groups', 'users', G), out=P + '\n'); ok('ann again', Q('groups', 'add-user', G, P), 1, err='already in group'); ok('no such person', Q('groups', 'add-user', G, 'none'), 1, err='does not exist'); r = Q('show', P); true('show', 'Limit for assets:packages:all: none\n' in r.stdout and 'refuses them' in r.stderr, r)
ok('another rule', Q('groups', 'add-rule', G, R2), out=f'{G}\n  {R1}: no limit, assets:packages:all\n  {R2}: no limit, all\n'); r = Q('show', P); true('all is named', 'refuses' not in r.stderr, r); true('and allowed', isinstance(write('b'), dict)); ok('that rule again', Q('groups', 'add-rule', G, R2), 1, err='already in group'); ok('no such rule', Q('groups', 'add-rule', G, 'none'), 1, err='There is no rule none'); ok('no such group', Q('groups', 'add-rule', 'none', R2), 1, err='There is no group none')
ok('out with it', Q('groups', 'remove-rule', G, R1), out=f'{G}\n  {R2}: no limit, all\n'); ok('not there', Q('groups', 'remove-rule', G, R1), 1, err=f"{R1} isn't in the group {G}"); ok('out with ann', Q('groups', 'remove-user', G, P), out=f"{P} isn't in the group {G} any more\n"); ok('ann is out', Q('groups', 'remove-user', G, P), 1, err=f"{P} isn't in the group"); ok('not for ann', Q('rules', 'list', u='ann'), 1, err='site admin')
ok('delete the group, no', Q('groups', 'delete', G, say='n\n'), 1, out=None, err='Nothing was changed'); ok('delete the group', Q('groups', 'delete', G, '-y'), out=f'Deleted {G}\n'); ok('the empty one', Q('groups', 'delete', G + 'e', '-y'), out=None); ok('no such group to delete', Q('groups', 'delete', G, '-y'), 1, err='There is no group'); ok('delete the rule, no', Q('rules', 'delete', R1, say='\n'), 1, out=None); ok('delete the rules', Q('rules', 'delete', R1, '--yes'), out=f'Deleted {R1}\n'); ok('and that', Q('rules', 'delete', R2, '-y'), out=None); true('all gone', group() == 404 and rule(R1) == 404 and rule(R2) == 404); api('DELETE', f'/repos/{P}/q{K}'); api('DELETE', f'/admin/users/{P}?purge=true')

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
# --for: a repository, an organisation and keys of somebody else
F = f'fo{K}'; api('POST', '/admin/users', {'username': F, 'email': f'{F}@example.com', 'password': 'password1', 'must_change_password': False})
def fj(*a, u='drew', say=''): return subprocess.run([OURS, *a], cwd=homes[u], input=say, capture_output=True, text=True, timeout=40, env={'HOME': homes[u], 'PATH': '/bin:/usr/bin', 'FJ_FALLBACK_HOST': H})
r = fj('repo', 'create', 'one', '--for', F, '-P', '-d', 'Theirs'); x = api('GET', f'/repos/{F}/one'); true('a repository for somebody', r.returncode == 0 and f'/{F}/one' in r.stdout and x['owner']['login'] == F and x['private'] and x['description'] == 'Theirs', r)
ok('the same again', fj('repo', 'create', 'one', '--for', F), 1, err='already exists'); ok('ann may not', fj('repo', 'create', 'two', '--for', F, u='ann'), 1, err='site admin'); ok('nobody', fj('repo', 'create', 'two', '--for', 'nosuchuser'), 1, err='not exist')
r = fj('org', 'create', F + 'o', '--for', F, '-v', 'private'); true('an organisation for somebody', r.returncode == 0 and api('GET', f'/orgs/{F}o')['visibility'] == 'private' and [o['username'] for o in api('GET', f'/users/{F}/orgs', auth=basic(F, 'password1'))] == [F + 'o'], r); ok('ann may not make one', fj('org', 'create', F + 'p', '--for', F, u='ann'), 1, err='site admin')
part = lambda b: len(b).to_bytes(4, 'big') + b
key = 'ssh-ed25519 ' + base64.b64encode(part(b'ssh-ed25519') + part(os.urandom(32))).decode(); keys = lambda: api('GET', f'/users/{F}/keys')
r = fj('user', 'key', 'upload', '-', '-t', 'laptop', '--for', F, say=key + '\n'); true('a key for somebody', r.returncode == 0 and [k['title'] for k in keys()] == ['laptop'], r); ok('the same key again', fj('user', 'key', 'upload', '-', '-t', 'other', '--for', F, say=key + '\n'), 1, err='has been used')
r = fj('user', 'key', 'list', '--for', F); true('their keys', 'laptop' in r.stdout and 'laptop' not in fj('user', 'key', 'list').stdout, r); i = str(keys()[0]['id']); ok('ann may not delete it', fj('user', 'key', 'delete', i, '--for', F, u='ann'), 1, err='site admin'); ok('delete their key', fj('user', 'key', 'delete', i, '--for', F), out=None); true('it is gone', not keys())
print(f'admin: {n - bad} of {n} right'); sys.exit(bool(bad))
