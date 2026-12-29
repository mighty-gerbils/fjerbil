#!/usr/bin/env python3
"""files.py OURS: files changed on the server, editing webhooks, time spent, quotas and dates of notifications, on the test server at localhost:3118."""
from where import KEYS
import sys, os, json, subprocess, tempfile, time, urllib.request, urllib.error, base64
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; K = int(time.time()); O = f'fi{K}'; D = f'{O}/one'; n = bad = 0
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
import re
api('POST', '/orgs', {'username': O}); api('POST', f'/orgs/{O}/repos', {'name': 'one', 'auto_init': True, 'default_branch': 'main'})
def text(p, ref='main'): return base64.b64decode(api('GET', f'/repos/{D}/contents/{p}?ref={ref}')['content'])
def last(ref='main'): return api('GET', f'/repos/{D}/commits?sha={ref}&limit=1')[0]
def ed(name, script): p = f'{homes["drew"]}/{name}'; open(p, 'w').write('#!/bin/sh\n' + script); os.chmod(p, 0o755); return p

W = ('repo', 'write-file'); r = R(*W, 'a b/ü.txt', '--from', '-', '-m', 'Mine', say='one\n'); ok('add', r, out=f'Added a b/ü.txt in commit {last()["sha"][:10]}\n'); true('is there', text('a%20b/%C3%BC.txt') == b'one\n' and last()['commit']['message'].strip() == 'Mine', last())
r = R(*W, 'a b/ü.txt', '--from', '-', say='two\n'); ok('change', r, out=f'Changed a b/ü.txt in commit {last()["sha"][:10]}\n'); true('changed', text('a%20b/%C3%BC.txt') == b'two\n'); c = last()['sha']; ok('the same', R(*W, 'a b/ü.txt', '--from', '-', say='two\n'), err='like that already'); true('no commit', last()['sha'] == c)
raw = bytes(range(256)) * 5; open(f'{homes["drew"]}/raw', 'wb').write(raw); ok('binary', R(*W, '/raw.bin', '-f', 'raw'), out=None); true('all bytes', text('raw.bin') == raw); ok('empty', R(*W, 'empty', '-f', '-'), out=None); true('is empty', text('empty') == b''); ok('empty again', R(*W, 'empty', '-f', '-'), err='like that already')
e = ed('ed', 'case "$1" in *.txt) ;; *) exit 3;; esac\n/bin/cat "$1" > seen\necho more >> "$1"\n')
def edit(*a): return subprocess.run([OURS, *W, *a, '-r', D], cwd=homes['drew'], capture_output=True, text=True, timeout=40, env={'HOME': homes['drew'], 'PATH': '/nothing', 'FJ_FALLBACK_HOST': H, 'EDITOR': e})
ok('editor', edit('a b/ü.txt'), out=None); true('edited', text('a%20b/%C3%BC.txt') == b'two\nmore\n' and open(f'{homes["drew"]}/seen').read() == 'two\n'); ok('editor, new file', edit('new.txt'), out=None); true('new', text('new.txt') == b'more\n'); ok('editor, binary', edit('raw.bin'), 1, err="isn't text"); true('left alone', text('raw.bin') == raw)
ok('new branch', R(*W, 'new.txt', '-f', '-', '-B', 'side', say='s\n'), out=None); true('only there', text('new.txt', 'side') == b's\n' and text('new.txt') == b'more\n'); ok('on a branch', R(*W, 'new.txt', '-f', '-', '-b', 'side', say='t\n'), out=None); true('on it', text('new.txt', 'side') == b't\n')
ok('no branch', R(*W, 'new.txt', '-f', '-', '-b', 'none', say='t\n'), 1); ok('a folder', R(*W, 'a b', '-f', '-', say='t\n'), 1, err="isn't a file"); ok('may not', R(*W, 'new.txt', '-f', '-', say='t\n', u='ann'), 1); ok('no file here', R(*W, 'new.txt', '-f', 'none'), 1)
X = ('repo', 'delete-file'); r = R(*X, 'new.txt', '-m', 'Away'); ok('delete', r, out=f'Deleted new.txt in commit {last()["sha"][:10]}\n'); true('gone', 'new.txt' not in [f['name'] for f in api('GET', f'/repos/{D}/contents')] and last()['commit']['message'].strip() == 'Away'); ok('delete none', R(*X, 'new.txt'), 1, err='There is no file new.txt'); ok('delete a folder', R(*X, 'a b'), 1, err="isn't a file"); js('json', R(*X, 'empty', '--json'), lambda x: x['commit']['sha'])

C = ('repo', 'hooks'); h0 = api('POST', f'/repos/{D}/hooks', {'type': 'forgejo', 'active': True, 'branch_filter': 'main', 'authorization_header': 'Bearer q', 'events': ['push', 'issues_only', 'issue_label', 'pull_request_only', 'pull_request_review', 'release'], 'config': {'url': 'http://localhost:9/a', 'content_type': 'form', 'secret': 's'}}); i = str(h0['id'])
def hook(): return api('GET', f'/repos/{D}/hooks/{i}')
R(*C, 'edit', i, '--off'); h = hook(); true('only switched off', not h['active'] and sorted(h['events']) == sorted(h0['events']) and all(h[k] == h0[k] for k in ('branch_filter', 'authorization_header', 'config')), (h0, h))
ok('address', R(*C, 'edit', i, '-u', 'http://localhost:9/b', '--on'), out=None); h = hook(); true('the address', h['active'] and h['config'] == {**h0['config'], 'url': 'http://localhost:9/b'} and sorted(h['events']) == sorted(h0['events']) and h['branch_filter'] == 'main', h)
ok('events and branch', R(*C, 'edit', i, '-e', 'push', '-e', 'release', '-b', 'dev', '--authorization', 'Bearer z'), out=f'{i} http://localhost:9/b (forgejo): push, release (dev)\n' if hook()['events'][:2] == ['push', 'release'] else None); h = hook(); true('both', sorted(h['events']) == ['push', 'release'] and h['branch_filter'] == 'dev' and h['authorization_header'] == 'Bearer z', h)
ok('unknown event', R(*C, 'edit', i, '-e', 'push', '-e', 'zz'), out=None, err='left out: zz'); ok('on and off', R(*C, 'edit', i, '--on', '--off'), 2, err='cannot be used'); ok('no hook', R(*C, 'edit', '999999', '--on'), 1); ok('all branches', R(*C, 'edit', i, '-b', ''), out=None); true('no filter', hook()['branch_filter'] == '', hook())

T = ('repo', 'times'); ok('no times', R(*T), err='No time was recorded'); api('PUT', f'/repos/{D}/collaborators/ann'); a = api('POST', f'/repos/{D}/issues', {'title': 'First'})['number']; b = api('POST', f'/repos/{D}/issues', {'title': 'Second'})['number']
api('POST', f'/repos/{D}/issues/{a}/times', {'time': 3600}); api('POST', f'/repos/{D}/issues/{b}/times', {'time': 90}, 'ann'); api('POST', f'/repos/{D}/issues/{b}/times', {'time': 60, 'user_name': 'ann'}); day = lambda d: time.strftime('%Y-%m-%d', time.gmtime(time.time() + d * 86400))
r = R(*T); true('times', r.stdout.count('\n') == 4 and f'#{a} drew 1h, ' in r.stdout and ': First\n' in r.stdout and f'#{b} ann 1m30s, ' in r.stdout and '1h2m30s' in r.stdout.split('\n')[3], r); js('of ann', R(*T, '-u', 'ann', '--json'), lambda x: sorted(t['time'] for t in x) == [60, 90]); js('since', R(*T, '--since', day(-1), '--json'), lambda x: len(x) == 3); js('since tomorrow', R(*T, '--since', day(1), '--json'), lambda x: x == []); js('before', R(*T, '--before', day(-1), '--json'), lambda x: x == []); js('before tomorrow', R(*T, '--before', day(1), '--json'), lambda x: len(x) == 3); ok('nobody', R(*T, '-u', 'nobody'), 1); ok('no date', R(*T, '--since', 'x'), 2)

q = urllib.request.Request(f'{H}/api/packages/{O}/generic/thing/1.0/a.bin', b'x' * 1500000, {'Content-Type': 'application/octet-stream', 'Authorization': 'token ' + tokens['drew']}, method='PUT'); urllib.request.urlopen(q); up = lambda k: run('org', 'quota', O, *k)
r = up([]); true('org quota', r.returncode == 0 and 'Packages: 1.5 MB\n' in r.stdout and 'LFS: 0 B\n' in r.stdout and r.stdout.endswith('\nThe server names no limit. It may still have one\n'), r); ok('packages', up(['-f', 'packages']), out=None); r = up(['--files', 'packages']); true('lists it', r.stdout.startswith('1.5 MB  thing 1.0'), r); ok('nothing', up(['--files', 'artifacts']), err='Nothing there'); js('json', up(['--json']), lambda x: x['used']['size']['assets']['packages']['all'] == 1500000); ok('no org', run('org', 'quota', 'none' + O), 1); ok('not a member', run('org', 'quota', O, u='bob'), 1); ok('odd', up(['--files', 'x']), 2)
name = f'q{K}'; api('POST', '/admin/quota/groups', {'name': name, 'rules': [{'name': name + 'a', 'limit': 1000000, 'subjects': ['size:assets:packages:all']}, {'name': name + 'b', 'limit': -1, 'subjects': ['size:repos:all']}, {'name': name + 'c', 'limit': 200000000, 'subjects': ['size:all']}]})
try:
    api('PUT', f'/admin/quota/groups/{name}/users/{O}'); r = up([]); true('limits', 'Limit for assets:packages:all: 1.5 MB of 1 MB full\n' in r.stdout and 'Limit for repos:all: none\n' in r.stdout and re.search(r'Limit for all: 1\.\d MB of 200 MB\n', r.stdout), r)
finally:
    api('DELETE', f'/admin/quota/groups/{name}/users/{O}'); api('DELETE', f'/admin/quota/groups/{name}'); [api('DELETE', f'/admin/quota/rules/{name}{x}') for x in 'abc']
r = run('user', 'quota', u='bob'); true('mine', r.returncode == 0 and r.stdout.startswith('Repositories: '), r); js('my files', run('user', 'quota', '--files', 'attachments', '--json'), lambda x: isinstance(x, list))
r = subprocess.run([OURS, 'user', 'quota'], cwd=homes['drew'], capture_output=True, text=True, env={'HOME': homes['drew'], 'PATH': '/nothing', 'FJ_FALLBACK_HOST': 'http://localhost:3117', 'FJERB_HOST': 'http://localhost:3117', 'FJERB_TOKEN': tokens['drew']}); true('elsewhere, no trace of Scheme', 'ERROR IN' not in r.stderr, r)
# a server whose quotas are turned off hasn't the address, and says so in plain text
import http.server, threading
class Off(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self): t = b'404 page not found\n'; self.send_response(404); self.send_header('Content-Type', 'text/plain; charset=utf-8'); self.send_header('Content-Length', str(len(t))); self.end_headers(); self.wfile.write(t)
off = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Off); threading.Thread(target=off.serve_forever, daemon=True).start(); at = f'http://127.0.0.1:{off.server_port}'
for a in (['org', 'quota', 'some'], ['org', 'quota', 'some', '--files', 'packages'], ['user', 'quota'], ['admin', 'quota', 'rules', 'list'], ['admin', 'quota', 'groups', 'delete', 'g', '-y'], ['admin', 'quota', 'show', 'some']):
    r = subprocess.run([OURS, *a], cwd=homes['drew'], capture_output=True, text=True, env={'HOME': homes['drew'], 'PATH': '/nothing', 'FJ_FALLBACK_HOST': at, 'FJERB_HOST': at, 'FJERB_TOKEN': 'x'}); ok('no quotas: ' + ' '.join(a), r, 1, err='This server has no quotas')
r = run('org', 'quota', 'nobody-here'); ok('no such organisation', r, 1, err='not found')

api('POST', f'/repos/{D}/issues', {'title': 'Look, ann', 'body': '@ann', 'assignees': ['ann']}); L = lambda *a: R('notifications', 'list', '--json', *a, u='ann')
for _ in range(40):
    if json.loads(L().stdout or '[]'): break
    time.sleep(0.25)
js('notifications since yesterday', L('--since', day(-1)), lambda x: len(x) >= 1); js('since tomorrow', L('--since', day(1)), lambda x: x == []); js('before tomorrow', L('--before', day(1)), lambda x: len(x) >= 1); js('before yesterday', L('--before', day(-1)), lambda x: x == [])
print(f'files: {n - bad} of {n} right'); sys.exit(bool(bad))
