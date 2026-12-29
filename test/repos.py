#!/usr/bin/env python3
"""repos.py OURS: `fjerb branch`, and what `fjerb repo` and `fjerb tag` have and fj hasn't, on the test server at localhost:3118."""
from where import KEYS
import sys, os, json, subprocess, tempfile, time, urllib.request, urllib.error, base64
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; K = int(time.time()); O = f'ro{K}'; D = f'{O}/one'; n = bad = 0
tokens = dict(l.split() for l in open('.out/tokens')); homes = {}
for u in ('drew', 'ann', 'bob'):
    homes[u] = tempfile.mkdtemp(); os.makedirs(f'{homes[u]}/{KEYS}'); json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': tokens[u]}}}, open(f'{homes[u]}/{KEYS}/keys.json', 'w'))
def run(*a, say='', u='drew'): return subprocess.run([OURS, *a], cwd=homes[u], input=say, capture_output=True, text=True, timeout=40, env={'HOME': homes[u], 'PATH': '/nothing', 'FJ_FALLBACK_HOST': H})
def R(*a, d=None, **k): return run(*a, '-r', d or D, **k)
def ok(what, r, status=0, out='', err=''):   # out: all of it, err: a part; None: whatever
    global n, bad
    n += 1
    if r.returncode != status or (out is not None and r.stdout != out) or err not in r.stderr: bad += 1; print('WRONG', what, r.returncode, repr(r.stdout[-600:]), r.stderr[-600:])
def true(what, x, more=''):
    global n, bad
    n += 1
    if not x: bad += 1; print('WRONG', what, more)
def js(what, r, f):
    try: x = json.loads(r.stdout); good = r.returncode == 0 and f(x)
    except Exception as e: good = False
    true(what, good, r)
def api(m, p, b=None, u='drew'):
    q = urllib.request.Request(H + '/api/v1' + p, json.dumps(b).encode() if b is not None else None, {'Content-Type': 'application/json', 'Authorization': 'token ' + tokens[u]}, method=m); t = urllib.request.urlopen(q).read()
    return json.loads(t) if t.strip() else None
def names(): return sorted(b['name'] for b in api('GET', f'/repos/{D}/branches'))
api('POST', '/orgs', {'username': O}); api('POST', f'/orgs/{O}/repos', {'name': 'one', 'auto_init': True, 'default_branch': 'main', 'template': True}); api('POST', f'/orgs/{O}/teams', {'name': 'devs', 'permission': 'write', 'units': ['repo.code']})
api('POST', f'/repos/{D}/contents/dir%2Fa.txt', {'content': base64.b64encode(b'hello\n').decode(), 'message': 'Add a\n\nlong text', 'branch': 'main'})

ok('create a branch', R('branch', 'create', 'x/y'), out='Created the branch x/y\n'); ok('from', R('branch', 'create', 'z', '--from', 'x/y'), out=None); ok('again', R('branch', 'create', 'z'), 1, err='already exists'); true('they are there', names() == ['main', 'x/y', 'z'])
r = R('branch', 'list'); l = r.stdout.split('\n'); true('list', len(l) == 4 and l[0].startswith('* main ') and l[0].endswith(' Add a') and l[1].startswith('  x/y '), r); js('list --json', R('branch', 'list', '--json'), lambda x: len(x) == 3)
ok('rename', R('branch', 'rename', 'x/y', 'w'), out='Renamed the branch x/y to w\n'); ok('rename none', R('branch', 'rename', 'x/y', 'w'), 1, err='There is no branch x/y'); ok('delete, no', R('branch', 'delete', 'w', say='n\n'), 1, out=None, err='Nothing was changed'); ok('delete', R('branch', 'delete', 'w', '--yes'), out='Deleted the branch w\n'); ok('delete none', R('branch', 'delete', 'w', '-y'), 1, err='There is no branch w'); ok('delete the main one', R('branch', 'delete', 'main', '-y'), 1, err='default branch'); true('two left', names() == ['main', 'z'])
ok('none protected', R('branch', 'protections'), err='No branch is protected'); ok('protect', R('branch', 'protect', 'main', '--approvals', '2', '--check', 'ci', '-c', 'lint', '--signed'), out='main is protected:\nneeds 2 approvals; these checks must pass: ci, lint; only by pull request; signed commits only\n')
ok('protect more', R('branch', 'protect', 'main', '--push-user', 'drew', '--block-rejected', '-a', '1'), out='main is protected:\nneeds 1 approval; these checks must pass: ci, lint; may push: drew; signed commits only; a review that asks for changes stops it\n')
ok('a pattern', R('branch', 'protect', 'rel/*', '--push', '--admins', '--dismiss-stale', '--up-to-date', '--merge-user', 'drew'), out='rel/* is protected:\nwhoever may write may push; may merge: drew; new commits take approvals away; pull requests must be up to date; for administrators, too\n'); true('says protected', '(protected)' in R('branch', 'list').stdout)
r = R('branch', 'protections'); true('protections', r.stdout.count('\n') == 2 and 'main: needs 1 approval; ' in r.stdout and 'rel/*: ' in r.stdout, r); ok('unprotect', R('branch', 'unprotect', 'rel/*'), out="rel/* isn't protected any more\n"); R('branch', 'unprotect', 'main'); true('none left', api('GET', f'/repos/{D}/branch_protections') == []); ok('unprotect none', R('branch', 'unprotect', 'main'), 1, err='not found')

api('PUT', f'/repos/{D}/teams/devs'); ok('for whom', R('tag', 'protect', 'v*'), 1, err='Who may make them?'); ok('no protected tags', R('tag', 'protections'), err='No tags are protected'); r = R('tag', 'protect', 'v*', '--user', 'drew', '--team', 'devs'); i = api('GET', f'/repos/{D}/tag_protections')[0]['id']; ok('protect tags', r, out=f'Tags like v* are protected:\n{i} v*: only drew, devs\n'); ok('protected tags', R('tag', 'protections'), out=f'{i} v*: only drew, devs\n'); ok('unprotect tags', R('tag', 'unprotect', str(i)), out=f'Took away protection {i}\n'); r = R('tag', 'list'); true('tag list still works', r.returncode == 0, r)

C = ('repo', 'collaborators'); ok('no collaborators', R(*C, 'list'), err='No collaborators'); ok('add two', R(*C, 'add', 'ann', 'bob', '-p', 'read'), out=f'ann has read access to {D} now\nbob has read access to {D} now\n'); ok('change', R(*C, 'add', 'ann'), out=f'ann has write access to {D} now\n'); ok('list them', R(*C, 'list'), out='- ann (write)\n- bob (read)\n'); js('collaborators --json', R(*C, 'list', '--json'), lambda x: x[0]['permission'] == 'write'); ok('remove', R(*C, 'remove', 'bob'), out=f'bob has no access to {D} any more\n'); ok('nobody', R(*C, 'add', 'nobody'), 1, err='does not exist')
api('DELETE', f'/repos/{D}/teams/devs'); C = ('repo', 'teams'); ok('add a team', R(*C, 'add', 'devs'), out=f'The team devs works on {D} now\n'); ok('teams', R(*C, 'list'), out='- devs (write)\n- Owners (owner)\n' if api('GET', f'/repos/{D}/teams')[0]['name'] == 'devs' else '- Owners (owner)\n- devs (write)\n'); ok('remove the team', R(*C, 'remove', 'devs'), out=None); ok('teams of a user', R(*C, 'list', d='drew/one'), 1, err='405')

subprocess.run(['ssh-keygen', '-q', '-t', 'ed25519', '-N', '', '-f', f'{homes["drew"]}/k'], check=True); key = open(f'{homes["drew"]}/k.pub').read()
C = ('repo', 'keys'); ok('no keys', R(*C, 'list'), err='No deploy keys'); r = R(*C, 'add', 'server', 'k.pub'); i = api('GET', f'/repos/{D}/keys')[0]['id']; true('add a key', r.returncode == 0 and r.stdout.startswith(f'{i} server SHA256:') and '(may read)' in r.stdout, r); true('list keys', R(*C, 'list').stdout == r.stdout); ok('delete the key', R(*C, 'delete', str(i)), out=f'Deleted deploy key {i}\n'); r = R(*C, 'add', 'w', '-', '--write', say=key); true('from standard input, writing', '(may read and write)' in r.stdout and not api('GET', f'/repos/{D}/keys')[0]['read_only'], r); ok('not a key', R(*C, 'add', 'w', '-', say='zz'), 1, err='Invalid key')

C = ('repo', 'hooks'); ok('no hooks', R(*C, 'list'), err='No webhooks'); r = R(*C, 'add', 'http://localhost:9/x', '-e', 'push', '-e', 'release', '--secret', 's', '--branch', 'main'); h = api('GET', f'/repos/{D}/hooks')[0]; i = h['id']; ok('add a hook', r, out=f'{i} http://localhost:9/x (forgejo): {", ".join(h["events"])} (main)\n'); true('as asked', sorted(h['events']) == ['push', 'release'] and h['active'] and h['config']['content_type'] == 'json', h)
ok('list hooks', R(*C, 'list'), out=r.stdout); ok('an unknown event', R(*C, 'add', 'http://localhost:9/y', '-e', 'zz'), 1, err="doesn't know the event zz"); true('only one', len(api('GET', f'/repos/{D}/hooks')) == 1); ok('test it', R(*C, 'test', str(i)), out=f'Sent a test message to webhook {i}\n'); ok('delete the hook', R(*C, 'delete', str(i)), out=f'Deleted webhook {i}\n'); js('slack', R(*C, 'add', 'http://localhost:9/s', '--form', '--json'), lambda x: x['config']['content_type'] == 'form' and x['events'] == ['push'])

C = ('repo', 'topics'); ok('no topics', R(*C, 'list'), err='No topics'); ok('add topics', R(*C, 'add', 'cli', 'scheme'), out=f'Added the topic cli to {D}\nAdded the topic scheme to {D}\n'); ok('topics', R(*C, 'list'), out='cli\nscheme\n'); ok('remove a topic', R(*C, 'remove', 'cli'), out=f'Took the topic cli from {D}\n'); ok('not a topic', R(*C, 'add', 'A_b'), 1, err='invalid'); js('topics --json', R(*C, 'list', '--json'), lambda x: x == ['scheme'])
C = ('repo', 'mirrors'); ok('no mirrors', R(*C, 'list'), err="It isn't pushed anywhere"); ok('not a mirror', R(*C, 'pull'), 1, err='not a mirror'); ok('no such mirror', R(*C, 'delete', 'zz'), 1, out=None); ok('sync none', R(*C, 'sync'), out=None)
# the test server pushes to no local address, so a made-up one takes this
import http.server, threading
sent = []
class Fake(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        sent.append((self.path, json.loads(self.rfile.read(int(self.headers['Content-Length']))))); b = json.dumps({'remote_name': 'remote_mirror_x', 'remote_address': 'https://example.com/copy.git', 'interval': '8h0m0s', 'sync_on_commit': True, 'last_update': None, 'last_error': '', 'public_key': ''}).encode()
        self.send_response(200); self.send_header('Content-Type', 'application/json'); self.send_header('Content-Length', str(len(b))); self.end_headers(); self.wfile.write(b)
    def log_message(self, *a): pass
fake = http.server.HTTPServer(('localhost', 0), Fake); threading.Thread(target=fake.serve_forever, daemon=True).start()
ok('add a mirror', R(*C, 'add', 'https://example.com/copy.git', '--user', 'me', '--password-file', '-', '--on-commit', d=f'http://localhost:{fake.server_port}/a/b', say='secret\n'), out='remote_mirror_x https://example.com/copy.git, 8h0m0s, and whenever something is pushed\n')
true('what it sent', sent == [('/api/v1/repos/a/b/push_mirrors', {'remote_address': 'https://example.com/copy.git', 'interval': '8h0m0s', 'sync_on_commit': True, 'use_ssh': False, 'remote_username': 'me', 'remote_password': 'secret'})], sent); fake.shutdown()

ok('not a fork', R('repo', 'sync'), 1, err='must be a fork'); api('POST', f'/repos/{D}/forks', {'name': 'fk'}, 'ann'); F = 'ann/fk'; time.sleep(1); ok('nothing to sync', R('repo', 'sync', d=F, u='ann'), out='main has everything of the original already\n'); api('POST', f'/repos/{D}/contents/b', {'content': 'YQ==', 'message': 'b', 'branch': 'main'}); time.sleep(0.5); ok('sync', R('repo', 'sync', d=F, u='ann'), out='Brought 1 commit into main\n')
api('POST', f'/repos/{F}/contents/own', {'content': 'YQ==', 'message': 'own', 'branch': 'main'}, 'ann'); api('POST', f'/repos/{D}/contents/c', {'content': 'YQ==', 'message': 'c', 'branch': 'main'}); time.sleep(0.5); ok('diverged', R('repo', 'sync', d=F, u='ann'), 1, err='has commits of its own'); ok('forks', R('repo', 'forks'), out='ann/fk\n'); api('DELETE', f'/repos/{F}', u='ann')
ok('nobody starred it', R('repo', 'stargazers'), err='Nobody'); api('PUT', f'/user/starred/{D}', u='ann'); ok('stargazers', R('repo', 'stargazers'), out='ann\n')

r = R('repo', 'commits'); l = r.stdout.split('\n'); true('commits', len(l) == 5 and ' c (drew, ' in l[0] and ' Add a (drew, ' in l[2], r); r = R('repo', 'commits', '--path', 'dir'); true('of a path', r.stdout.count('\n') == 1 and 'Add a' in r.stdout, r); r = R('repo', 'commits', '-b', 'z', '--json'); js('of a branch', r, lambda x: len(x) == 2); ok('no such branch', R('repo', 'commits', '-b', 'none'), 1, out=None)
ok('files', R('repo', 'files'), out='README.md\nb\nc\ndir/\n'); ok('a folder', R('repo', 'files', 'dir/'), out='a.txt\n'); ok('a file', R('repo', 'files', 'dir/a.txt'), out='hello\n'); ok('of a branch', R('repo', 'files', '--ref', 'z'), out='README.md\ndir/\n'); ok('no such file', R('repo', 'files', 'none'), 1, err='not found'); js('a file --json', R('repo', 'files', 'b', '--json'), lambda x: x['content'] == 'YQ==')

r = run('repo', 'generate', D, f'gen{K}', '-P', '-d', 'About'); x = api('GET', f'/repos/drew/gen{K}'); true('generate', r.returncode == 0 and r.stdout == f'Created drew/gen{K}: {H}/drew/gen{K}\n' and x['private'] and x['description'] == 'About' and api('GET', f'/repos/drew/gen{K}/contents/dir')[0]['name'] == 'a.txt', r); ok('to an owner', run('repo', 'generate', D, f'{O}/two'), out=None); true('is there', api('GET', f'/repos/{O}/two')['name'] == 'two')
api('POST', '/user/repos', {'name': f't{K}'}, 'ann'); T = f'ann/t{K}'; ok('transfer, no', R('repo', 'transfer', 'bob', d=T, u='ann', say='\n'), 1, out=None, err='Nothing was changed'); ok('transfer', R('repo', 'transfer', 'bob', '--yes', d=T, u='ann'), out=f'Asked bob to take {T}\n'); ok('reject', R('repo', 'reject-transfer', d=T, u='bob'), out=f'Refused {T}\n'); R('repo', 'transfer', 'bob', '-y', d=T, u='ann'); ok('accept', R('repo', 'accept-transfer', d=T, u='bob'), out=f'You have {T} now\n'); true('is theirs', api('GET', f'/repos/bob/t{K}', u='bob')['owner']['login'] == 'bob'); ok('none to accept', R('repo', 'accept-transfer', d=D), 1, err='not found')
r = run('repo', 'migrate', f'{H}/drew/secret', f'mi{K}', '--login', say='drew\nTopSecret1\n'); true('a password is not repeated', r.returncode == 1 and '://localhost:3118/drew/secret' in r.stderr and 'TopSecret1' not in r.stdout + r.stderr, r)
print(f'repos: {n - bad} of {n} right'); sys.exit(bool(bad))
