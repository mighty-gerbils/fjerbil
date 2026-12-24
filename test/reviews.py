#!/usr/bin/env python3
"""reviews.py OURS: `fjerb pr review` approve, request-changes, comment, dismiss, undismiss, unrequest and delete, on the test server at localhost:3118. The pull request is drew's, ann and bob review it."""
import sys, os, json, subprocess, tempfile, time, base64, urllib.request
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; R = f'rev{int(time.time())}'; D = f'drew/{R}'; P = D + '#1'; n = bad = 0
tokens = dict(l.split() for l in open('.out/tokens')); homes = {}
for u, t in tokens.items():
    homes[u] = tempfile.mkdtemp(); os.makedirs(f'{homes[u]}/.local/share/forgejo-cli')
    json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': t}}}, open(f'{homes[u]}/.local/share/forgejo-cli/keys.json', 'w'))
def run(u, *a, inp='', env={}): return subprocess.run([OURS, *a], cwd=homes[u], input=inp, capture_output=True, text=True, timeout=30, env={'HOME': homes[u], 'PATH': os.environ['PATH'], 'FJ_FALLBACK_HOST': H, **env})
def review(u, *a, **k): return run(u, 'pr', 'review', P, *a, **k)
def ok(what, r, status=0, out='', err=''):   # out: all of it; err: a part
    global n, bad
    n += 1
    if r.returncode != status or (out is not None and r.stdout != out) or err not in r.stderr: bad += 1; print('WRONG', what, r.returncode, repr(r.stdout[-600:]), r.stderr[-600:])
def true(what, x):
    global n, bad
    n += 1
    if not x: bad += 1; print('WRONG', what)
def api(m, p, b=None, u='drew'):
    q = urllib.request.Request(H + '/api/v1' + p, json.dumps(b).encode() if b is not None else None, {'Content-Type': 'application/json', 'Authorization': 'token ' + tokens[u]}, method=m); t = urllib.request.urlopen(q).read()
    return json.loads(t) if t else None
def reviews(): return [x for x in api('GET', f'/repos/{D}/pulls/1/reviews') if x['state'] != 'REQUEST_REVIEW']
def comments(i): return api('GET', f'/repos/{D}/pulls/1/reviews/{i}/comments')

old = ''.join(f'line {i}\n' for i in range(1, 41)).replace('line 21\n', '-- a/zz\n'); new = old.replace('line 5\n', 'five\n').replace('line 20\n', '').replace('-- a/zz\n', '++ b/zz\n').replace('line 30\n', 'line 30\nmore\n')
files = {'a.txt': (old, new), 'dir:1/ü "x".txt': ('one\n', 'two\n'), 'gone.txt': ('x\ny\n', None), 'new.txt': (None, 'n')}
api('POST', '/user/repos', {'name': R, 'auto_init': True, 'default_branch': 'main'})
b64 = lambda s: base64.b64encode(s.encode()).decode()
api('POST', f'/repos/{D}/contents', {'branch': 'main', 'message': 'old', 'files': [{'operation': 'create', 'path': p, 'content': b64(o)} for p, (o, _) in files.items() if o]})
sha = lambda p: next(x['sha'] for x in api('GET', f'/repos/{D}/git/trees/main?recursive=1')['tree'] if x['path'] == p)
api('POST', f'/repos/{D}/contents', {'branch': 'main', 'new_branch': 'topic', 'message': 'new', 'files': [{'operation': 'delete', 'path': p, 'sha': sha(p)} if w is None else {'operation': 'update' if o else 'create', 'path': p, 'content': b64(w), **({'sha': sha(p)} if o else {})} for p, (o, w) in files.items()]})
for u in ('ann', 'bob'): api('PUT', f'/repos/{D}/collaborators/{u}', {'permission': 'write'})
api('POST', f'/repos/{D}/pulls', {'head': 'topic', 'base': 'main', 'title': 'P'})

ok('own', review('drew', 'approve'), 1, err='approve your own pull is not allowed')
ok('none', review('drew', 'dismiss', 'ann'), 1, err='ann has no review on #1')
ok('changes', review('ann', 'request-changes', '--body', 'No: ünï', '--line', 'a.txt:5:new five', '-l', 'a.txt:^20:gone', '-l', 'a.txt:27-30:a range: with a colon', '-l', 'dir:1/ü "x".txt:1:odd name', '-l', 'gone.txt:^2:deleted', '-l', 'new.txt:1:first', '-l', 'a.txt:20:odd line'), out='Requested changes on #1, with 7 comments on lines\n')
v = reviews()[-1]; true('changes there', v['state'] == 'REQUEST_CHANGES' and v['body'] == 'No: ünï' and v['user']['login'] == 'ann')
c = {x['body']: x for x in comments(v['id'])}; last = lambda b: c[b]['diff_hunk'].split('\n')[-1]
true('on the right lines', len(c) == 7 and [last('new five'), last('gone'), last('a range: with a colon'), last('odd name'), last('deleted'), last('first'), last('odd line')] == ['+five', '-line 20', '+more', '+two', '-y', '+n', '+++ b/zz'])
true('range', c['a range: with a colon']['extra_lines_count'] == 3 and c['odd name']['path'] == 'dir:1/ü "x".txt' and c['deleted']['path'] == 'gone.txt')
r = review('bob', 'list', '--comments'); true('lines in the list', all(x in r.stdout for x in ('In a.txt:5:', 'In a.txt:^20:', 'In gone.txt:^2:')) and ':0:' not in r.stdout)
before = len(reviews())
ok('no such line', review('ann', 'comment', '--line', 'a.txt:12:x'), 1, err="The diff doesn't show line 12 of a.txt. It shows: 2-8, 17-")
ok('no such old line', review('ann', 'comment', '--line', 'a.txt:^12:x'), 1, err='line 12 of a.txt as it was before')
ok('range too long', review('ann', 'comment', '--line', 'a.txt:7-18:x'), 1, err='line 7-18')
ok('no such file', review('ann', 'comment', '--line', 'b.txt:1:x'), 1, err="doesn't change b.txt. It changes: a.txt, ")
for l in ('a.txt', 'a.txt:5', 'a.txt:5:', 'a.txt:x:y', 'a.txt:0:y', 'a.txt:6-5:y', 'a.txt:^:y'): ok(l, review('ann', 'comment', '--line', l), 1, err="This isn't PATH:LINE:TEXT: " + l)
ok('no text', review('ann', 'request-changes', '--body', ''), 1, err='nothing was sent'); ok('two bodies', review('ann', 'approve', '--body', 'x', '--body-file', 'y'), 2, err='cannot be used with')
true('nothing sent', len(reviews()) == before)
ok('one line', review('bob', 'comment', '--line', 'a.txt:5:x'), out='Reviewed #1, with 1 comment on a line\n')
ok('editor', review('bob', 'comment', env={'EDITOR': "sh -c 'echo From the editor > \"$0\"'"}), out=None); true('editor text', reviews()[-1]['body'].strip() == 'From the editor')
ok('stdin', review('bob', 'comment', '--body-file', '-', inp='From stdin'), out='Reviewed #1\n'); true('stdin text', reviews()[-1]['body'] == 'From stdin')
r = review('ann', 'approve', '--json'); true('json', r.returncode == 0 and json.loads(r.stdout)['state'] == 'APPROVED')
ok('approve', review('bob', 'approve', '--body', 'Good'), out='Approved #1\n')
ok('dismiss', review('drew', 'dismiss', 'Ann', '-m', 'Why'), out='Dismissed the review of ann on #1\n'); true('dismissed the newest', [x['dismissed'] for x in reviews() if x['user']['login'] == 'ann' and x['state'] == 'APPROVED'] == [True])
r = review('drew', 'undismiss', 'ann', '--json'); true('undismiss', r.returncode == 0 and json.loads(r.stdout)['state'] == 'APPROVED' and not json.loads(r.stdout)['dismissed'])
i = str(next(x['id'] for x in reviews() if x['user']['login'] == 'bob' and x['state'] == 'APPROVED')); ok('dismiss by id', review('drew', 'dismiss', i), out='Dismissed the review of bob on #1\n')
ok('nothing left', review('drew', 'dismiss', 'bob'), 1, err='bob has no review here that can be dismissed'); ok('may not', review('ann', 'dismiss', 'ann'), 1, err='Must be repo admin')
ok('several', review('bob', 'delete', 'bob'), 1, err='Give the id of one: '); k = len(reviews()); ok('delete', review('bob', 'delete', i), out='Deleted the review of bob on #1\n'); true('deleted', len(reviews()) == k - 1)
asked = lambda: [x['login'] for x in api('GET', f'/repos/{D}/pulls/1')['requested_reviewers'] or []]
ok('request', review('drew', 'request', 'ann', 'bob'), out=None); true('asked', sorted(asked()) == ['ann', 'bob']); ok('unrequest', review('drew', 'unrequest', 'bob'), out='Took back the request for a review of #1\n'); true('asked no longer', asked() == ['ann'])
ok('unrequest nobody', review('drew', 'unrequest'), 2, out='', err='required'); ok('unrequest unknown', review('drew', 'unrequest', 'nobodyx'), 1, err='nobodyx')
r = run('ann', 'pr', 'review', P, 'approve', env={'FJERB_HELP': 'fj'}); true('hidden from fj', r.returncode == 2)
print(f'reviews: {n - bad} of {n} right'); sys.exit(bool(bad))
