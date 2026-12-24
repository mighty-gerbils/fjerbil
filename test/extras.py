#!/usr/bin/env python3
"""extras.py OURS: what `fjerb wiki`, `org` and `user` have and fj hasn't, and `fjerb package`, on the test server at localhost:3118."""
import sys, os, json, subprocess, tempfile, time, urllib.request, urllib.error, base64
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; K = int(time.time()); D = f'drew/ex{K}'; O = f'eo{K}'; n = bad = 0
tokens = dict(l.split() for l in open('.out/tokens')); home = tempfile.mkdtemp(); os.makedirs(f'{home}/.local/share/forgejo-cli'); json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': tokens['drew']}}}, open(f'{home}/.local/share/forgejo-cli/keys.json', 'w'))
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
ok('remove a member', run('org', 'remove-member', O, 'ann'), out=f"ann isn't a member of {O} any more\n"); true('is out', [u['login'] for u in api('GET', f'/orgs/{O}/members')] == ['drew']); ok('rename', run('org', 'rename', O, O + 'b'), out=f'Renamed {O} to {O}b\n'); ok('taken', run('org', 'rename', O + 'b', 'drew'), 1, err='already exists'); ok('delete the org, no', run('org', 'delete', O + 'b', say='\n'), 1, out=None, err='Nothing was changed'); ok('delete the org', run('org', 'delete', O + 'b', '--yes'), out=f'Deleted {O}b\n'); ok('no such org', run('org', 'delete', O + 'b', '--yes'), 1, err='not found')
U = f'bl{K}'; api('POST', '/admin/users', {'username': U, 'email': f'{U}@example.com', 'password': 'password1'}); api('PUT', f'/user/block/{U}'); r = run('user', 'blocked'); true('blocked', f'- {U}, ' in r.stdout, r); api('PUT', f'/user/unblock/{U}'); true('not any more', U not in run('user', 'blocked').stdout)
U = f'no{K}'; api('POST', '/admin/users', {'username': U, 'email': f'{U}@example.com', 'password': 'password1', 'must_change_password': False}); t = api('POST', f'/admin/users/{U}/tokens', {'name': 'x', 'scopes': ['all']})['sha1']; h = tempfile.mkdtemp(); os.makedirs(f'{h}/.local/share/forgejo-cli'); json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': t}}}, open(f'{h}/.local/share/forgejo-cli/keys.json', 'w'))
ok('in no organisation', run('user', 'orgs', env={'HOME': h}), out='You are not a member of any organizations\n')
print(f'extras: {n - bad} of {n} right'); sys.exit(bool(bad))
