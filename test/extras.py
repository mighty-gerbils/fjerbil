#!/usr/bin/env python3
"""extras.py OURS: what `fjerb wiki`, `org` and `user` have and fj hasn't, and `fjerb package`, on the test server at localhost:3118."""
from where import KEYS
import sys, os, re, json, subprocess, tempfile, time, urllib.request, urllib.error, base64
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; K = int(time.time()); D = f'drew/ex{K}'; O = f'eo{K}'; n = bad = 0
tokens = dict(l.split() for l in open('.out/tokens')); home = tempfile.mkdtemp(); os.makedirs(f'{home}/{KEYS}'); json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': tokens['drew']}}}, open(f'{home}/{KEYS}/keys.json', 'w'))
def run(*a, say='', env={}): return subprocess.run([OURS, *a], cwd=home, input=say, capture_output=True, text=True, timeout=40, env={'HOME': home, 'PATH': '/bin:/usr/bin', 'FJ_FALLBACK_HOST': H, **env})
def ok(what, r, status=0, out='', err=''):
    global n, bad
    n += 1
    if r.returncode != status or (out is not None and r.stdout != out) or err not in r.stderr: bad += 1; print('WRONG', what, r.returncode, repr(r.stdout[-600:]), r.stderr[-600:])
def true(what, x, more=''):
    global n, bad
    n += 1
    if not x: bad += 1; print('WRONG', what, more)
def api(m, p, b=None, u='drew', raw=None, base='/api/v1'):
    q = urllib.request.Request(H + base + p, raw if raw is not None else json.dumps(b).encode() if b is not None else None, {'Content-Type': 'application/json' if raw is None else 'application/octet-stream', 'Authorization': 'token ' + tokens[u]}, method=m); t = urllib.request.urlopen(q).read()
    return json.loads(t) if t.strip() else None
api('POST', '/user/repos', {'name': D[5:], 'auto_init': True, 'default_branch': 'main'}); W = lambda *a, **k: run('wiki', *a, '-r', D, **k)
def pages(): return {p['title']: base64.b64decode(api('GET', f'/repos/{D}/wiki/page/{p["sub_url"].replace("%", "%25") if False else p["sub_url"]}')['content_base64']).decode() for p in api('GET', f'/repos/{D}/wiki/pages')}
ok('create', W('create', 'How to/build it', '--body', 'First', '-m', 'Begin'), out=f'Created the page How to/build it\n{H}/{D}/wiki/How-to%2Fbuild-it\n'); ok('again', W('create', 'How to/build it', '--body', 'x'), 1, err='already exists'); r = W('create', 'Über uns', '--body-file', '-', say='Ünï\n'); true('from standard input', r.returncode == 0 and pages() == {'How to/build it': 'First', 'Über uns': 'Ünï\n'}, (r, pages()))
ok('edit', W('edit', 'How to/build it', '--body', 'Second'), out='Changed the page How to/build it\n'); true('changed', pages()['How to/build it'] == 'Second'); ok('by its address', W('edit', 'How-to%2Fbuild-it', '--body', 'Third'), out=None); ok('only the title', W('edit', 'How to/build it', '--title', 'Building'), out='Changed the page Building\n'); true('renamed', pages().get('Building') == 'Third' and 'How to/build it' not in pages(), pages())
open(f'{home}/ed', 'w').write('#!/bin/sh\necho more >> "$1"\n'); os.chmod(f'{home}/ed', 0o755); r = W('edit', 'Building', env={'EDITOR': f'{home}/ed', 'VISUAL': ''}); true('in the editor', 'Third' in pages()['Building'] and 'more' in pages()['Building'], (r, pages()))
r = W('revisions', 'Über uns'); true('revisions', r.returncode == 0 and r.stdout.count('\n') == 1 and '(drew, ' in r.stdout, r); ok('no such page', W('edit', 'None', '--body', 'x'), 1, err='The wiki has no page None'); ok('delete, no', W('delete', 'Building', say='n\n'), 1, out=None, err='Nothing was changed'); ok('delete', W('delete', 'Building', '-y'), out='Deleted the page Building\n'); ok('and the other', W('delete', 'Über uns', '-y'), out=None); r = W('contents'); true('none left', r.stdout == '', r)

for f in ('a.bin', 'b.bin'): api('PUT', f'/drew/generic/p{K}/1.0/{f}', raw=(f + str(K)).encode(), base='/api/packages')
P = f'p{K}'; r = run('package', 'list', P); true('packages', r.returncode == 0 and r.stdout.startswith(f'generic/{P} 1.0 (') and r.stdout.count('\n') == 1, r); ok('of a type', run('package', 'list', P, '--type', 'npm'), err='drew has no packages like that'); ok('of somebody', run('package', 'list', '--owner', 'ann'), err='ann has no packages')
r = run('package', 'view', 'generic', P, '1.0'); true('view', f'- a.bin, {len("a.bin" + str(K))} bytes, sha256 ' in r.stdout and '- b.bin, ' in r.stdout, r); ok('no such version', run('package', 'view', 'generic', P, '2.0'), 1, err='does not exist')
ok('link', run('package', 'link', 'generic', P, D[5:]), out=f'drew/generic/{P} is on the page of {D} now\n'); true('says so', D in run('package', 'list', P).stdout); ok('no such repository', run('package', 'link', 'generic', P, 'none'), 1, err='does not exist'); ok('unlink', run('package', 'unlink', 'generic', P), out=f"drew/generic/{P} isn't on the page of a repository any more\n"); ok('delete it, no', run('package', 'delete', 'generic', P, '1.0'), 1, out=None, err='Nothing was changed'); ok('delete it', run('package', 'delete', 'generic', P, '1.0', '--yes'), out=f'Deleted drew/generic/{P} 1.0\n'); ok('is gone', run('package', 'list', P), err='no packages')

open(f'{home}/p.png', 'wb').write(base64.b64decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==')); open(f'{home}/not.png', 'w').write('zz')
api('POST', '/orgs', {'username': O}); t = api('GET', f'/orgs/{O}/teams')[0]['id']; api('PUT', f'/teams/{t}/members/ann'); face = lambda p: api('GET', p)['avatar_url']
ok('org avatar', run('org', 'avatar', O, 'p.png'), out='Changed the picture\n'); f = face(f'/orgs/{O}'); ok('unset it', run('org', 'avatar', O, '--unset'), out='Removed the picture\n'); true('was changed', face(f'/orgs/{O}') != f); ok('which', run('org', 'avatar', O), 1, err='Which picture?'); ok('not a picture', run('org', 'avatar', O, 'not.png'), 1, err='unknown format'); f = face('/user'); ok('user avatar', run('user', 'avatar', 'p.png'), out='Changed the picture\n'); true('is another', face('/user') != f); ok('unset mine', run('user', 'avatar', '-u'), out='Removed the picture\n')
def public():
    try: api('GET', f'/orgs/{O}/public_members/drew'); return True
    except urllib.error.HTTPError as e: return e.code != 404
ok('public', run('org', 'visibility', O, '--set', 'public'), out=f'You are now a public member of {O}\n'); true('is public', public()); ok('private', run('org', 'visibility', O, '--set', 'private'), out=f'You are now a private member of {O}\n'); true('is private', not public())
# webhooks of an organisation, as an owner and as one who isn't, and one's own
for W2, path, who in ((('org', 'hooks'), f'/orgs/{O}/hooks', (O,)), (('user', 'hooks'), '/user/hooks', ()), (('admin', 'hooks'), '/admin/hooks', ())):
    old = [x['id'] for x in api('GET', path)]; h = lambda *a, **k: run(*W2, a[0], *who, *a[1:], **k); get = lambda: api('GET', f'{path}/{i}')
    if not old: ok(f'{W2[0]}: no hooks', h('list'), err='No webhooks')
    r = h('add', 'http://localhost:9/x', '-e', 'push', '-e', 'release', '--secret', 's', '--branch', 'main'); i = max(x['id'] for x in api('GET', path)); x = get()
    ok(f'{W2[0]}: add', r, out=f'{i} http://localhost:9/x (forgejo): {", ".join(x["events"])} (main)\n'); true(f'{W2[0]}: as asked', sorted(x['events']) == ['push', 'release'] and x['active'] and x['branch_filter'] == 'main', x)
    r = h('list'); true(f'{W2[0]}: list', r.returncode == 0 and f'{i} http://localhost:9/x (forgejo): ' in r.stdout, r); ok(f'{W2[0]}: an unknown event', h('add', 'http://localhost:9/y', '-e', 'zz'), 1, err="doesn't know the event zz"); true(f'{W2[0]}: only one', len(api('GET', path)) == len(old) + 1)
    r = h('edit', str(i), '--off'); y = get(); ok(f'{W2[0]}: off', r, out=None); true(f'{W2[0]}: only that', not y['active'] and {**y, 'active': 1, 'updated_at': 1} == {**x, 'active': 1, 'updated_at': 1}, (x, y))
    ok(f'{W2[0]}: edit', h('edit', str(i), '--on', '-u', 'http://localhost:9/z', '-e', 'create', '--authorization', 'Bearer q'), out=f'{i} http://localhost:9/z (forgejo): create (main)\n'); y = get(); true(f'{W2[0]}: edited', y['active'] and y['authorization_header'] == 'Bearer q' and y['config']['url'] == 'http://localhost:9/z', y)
    ok(f'{W2[0]}: no such hook', h('edit', '999999', '--on'), 1); ok(f'{W2[0]}: delete', h('delete', str(i)), out=f'Deleted webhook {i}\n'); true(f'{W2[0]}: is gone', len(api('GET', path)) == len(old)); ok(f'{W2[0]}: delete again', h('delete', str(i)), 1)
bobhome = tempfile.mkdtemp(); os.makedirs(f'{bobhome}/{KEYS}'); json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': tokens['bob']}}}, open(f'{bobhome}/{KEYS}/keys.json', 'w'))
true('not an owner', run('org', 'hooks', 'add', O, 'http://localhost:9/x', env={'HOME': bobhome}).returncode == 1 and api('GET', f'/orgs/{O}/hooks') == [])
ok('no such organisation', run('org', 'hooks', 'list', 'none' + O), 1)
# a hook that new repositories get isn't in a list
n0 = len(api('GET', '/admin/hooks')); r = run('admin', 'hooks', 'add', f'http://localhost:9/new{K}', '--new-repos'); m = re.match(rf'(\d+) http://localhost:9/new{K} \(forgejo\): push\n$', r.stdout); true('for new repositories', m and "doesn't list" in r.stderr and len(api('GET', '/admin/hooks')) == n0, r); api('POST', '/user/repos', {'name': f'h{K}'})
true('it has the hook', [x['config']['url'] for x in api('GET', f'/repos/drew/h{K}/hooks')].count(f'http://localhost:9/new{K}') == 1); ok('delete that', run('admin', 'hooks', 'delete', m[1] if m else '0'), out=None); ok('not for bob', run('admin', 'hooks', 'list', env={'HOME': bobhome}), 1)
# OAuth applications, as bob
A = lambda *a, **k: run('user', 'applications', *a, env={'HOME': bobhome}, **k); apps = lambda: api('GET', '/user/applications/oauth2?limit=50', u='bob'); ok('no applications', A('list'), err='You have no OAuth')
r = A('add', 'Shop', '--redirect', 'https://shop.example/a', '-r', 'https://shop.example/b'); x = (apps() or [{}])[0]; i = str(x.get('id')); m = re.fullmatch(rf'Added the application Shop, number {i}\nClient ID: (\S+)\nSecret: (gto_\w+)\n', r.stdout); true('application', m and m[1] == x['client_id'] and "isn't shown again" in r.stderr and x['confidential_client'] and x['redirect_uris'] == ['https://shop.example/a', 'https://shop.example/b'], r)
ok('applications', A('list'), out=f'{i} Shop: {x.get("client_id")}, https://shop.example/a https://shop.example/b\n'); ok('no address', A('add', 'x'), 2, err='--redirect'); ok('nothing to change', A('edit', i), 1, err='Nothing to change')
ok('edit, no', A('edit', i, '-n', 'Store', say='n\n'), 1, out=None, err='Nothing was changed'); true('as before', apps() == [x]); r = A('edit', i, '-n', 'Store', '-y'); y = apps()[0]; m2 = re.search('Secret: (gto_\\w+)\n', r.stdout); true('only its name', y == {**x, 'name': 'Store'}, (x, y)); true('a new secret', m2 and m and m2[1] != m[1], r)
r = A('edit', i, '--public', '-r', 'http://127.0.0.1/', '-y'); y = apps()[0]; true('public', 'Secret' not in r.stdout and not y['confidential_client'] and y['redirect_uris'] == ['http://127.0.0.1/'] and y['name'] == 'Store', (r, y)); ok('says so', A('list'), out=f'{i} Store: {x.get("client_id")} (public), http://127.0.0.1/\n')
r = A('edit', i, '--confidential'); true('without a question', r.returncode == 0 and 'Secret: gto_' in r.stdout and apps()[0]['confidential_client'], r); ok('both', A('edit', i, '--public', '--confidential'), 2, err='cannot be used with'); true("not drew's", run('user', 'applications', 'delete', i, '-y').returncode == 1 and apps())
ok('delete, no', A('delete', i, say='n\n'), 1, out=None); ok('delete it', A('delete', i, '-y'), out='Deleted Store\n'); true('is gone', apps() == []); ok('delete again', A('delete', i, '-y'), 1)
B = lambda c, *a, **k: run('org', c, O, *a, **k); blocked = lambda: [x['block_id'] for x in api('GET', f'/orgs/{O}/list_blocked')]; bob = api('GET', '/users/bob')['id']
ok('blocked nobody', B('blocked'), err=f"{O} hasn't blocked anybody"); ok('block', B('block', 'bob'), out='Blocked bob\n'); true('is blocked', blocked() == [bob], blocked()); r = B('blocked'); true('says who', r.returncode == 0 and r.stdout.startswith('- bob, ') and r.stdout.count('\n') == 1, r)
r = B('blocked', '--json'); true('as JSON', [x['login'] for x in json.loads(r.stdout)] == ['bob'], r); ok('unblock', B('unblock', 'bob'), out='Unblocked bob\n'); true('is not', blocked() == []); ok('block nobody', B('block', f'none{K}'), 1); ok('block an organisation', B('block', O), 1, err='not a user')
true('not an owner', B('block', 'ann', env={'HOME': bobhome}).returncode == 1 and blocked() == [])
ok('remove a member', run('org', 'remove-member', O, 'ann'), out=f"ann isn't a member of {O} any more\n"); true('is out', [u['login'] for u in api('GET', f'/orgs/{O}/members')] == ['drew']); ok('rename', run('org', 'rename', O, O + 'b'), out=f'Renamed {O} to {O}b\n'); ok('taken', run('org', 'rename', O + 'b', 'drew'), 1, err='already exists'); ok('delete the org, no', run('org', 'delete', O + 'b', say='\n'), 1, out=None, err='Nothing was changed'); ok('delete the org', run('org', 'delete', O + 'b', '--yes'), out=f'Deleted {O}b\n'); ok('no such org', run('org', 'delete', O + 'b', '--yes'), 1, err='not found')
U = f'bl{K}'; api('POST', '/admin/users', {'username': U, 'email': f'{U}@example.com', 'password': 'password1'}); api('PUT', f'/user/block/{U}'); r = run('user', 'blocked'); true('blocked', f'- {U}, ' in r.stdout, r); api('PUT', f'/user/unblock/{U}'); true('not any more', U not in run('user', 'blocked').stdout)
U = f'no{K}'; api('POST', '/admin/users', {'username': U, 'email': f'{U}@example.com', 'password': 'password1', 'must_change_password': False}); t = api('POST', f'/admin/users/{U}/tokens', {'name': 'x', 'scopes': ['all']})['sha1']; h = tempfile.mkdtemp(); os.makedirs(f'{h}/{KEYS}'); json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': t}}}, open(f'{h}/{KEYS}/keys.json', 'w'))
ok('in no organisation', run('user', 'orgs', env={'HOME': h}), out='You are not a member of any organizations\n')
print(f'extras: {n - bad} of {n} right'); sys.exit(bool(bad))
