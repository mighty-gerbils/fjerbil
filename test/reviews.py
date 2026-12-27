#!/usr/bin/env python3
"""reviews.py OURS: `fjerb pr review` approve, request-changes, comment, dismiss, undismiss, unrequest and delete, on the test server at localhost:3118. The pull request is drew's, ann and bob review it."""
from where import KEYS
import sys, os, json, subprocess, tempfile, time, base64, urllib.request
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; R = f'rev{int(time.time())}'; D = f'drew/{R}'; P = D + '#1'; n = bad = 0
tokens = dict(l.split() for l in open('.out/tokens')); homes = {}
for u, t in tokens.items():
    homes[u] = tempfile.mkdtemp(); os.makedirs(f'{homes[u]}/{KEYS}')
    json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': t}}}, open(f'{homes[u]}/{KEYS}/keys.json', 'w'))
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
# a review that isn't sent yet
mine = lambda u='bob', s='PENDING': [x for x in api('GET', f'/repos/{D}/pulls/1/reviews', u=u) if x['state'] == s and x['user']['login'] == u]; draft = lambda *a, u='bob', **k: review(u, 'draft', *a, **k)
ok('no draft', draft(), err='You have no unsent review of #1'); ok('no draft, json', draft('--json'), out='null\n'); ok('none to discard', draft('--discard'), 1, err='no unsent review')
ok('draft', draft('-l', 'a.txt:5:first'), out='Not sent yet: your review of #1, with 1 comment on a line\n'); ok('more', draft('-l', 'a.txt:^20:second\nwith two lines', '-l', 'new.txt:1:third'), out='Not sent yet: your review of #1, with 3 comments on lines\n'); true('one draft', len(mine()) == 1 and not [x for x in api('GET', f'/repos/{D}/pulls/1/reviews', u='ann') if x['state'] == 'PENDING'])
ids = sorted(c['id'] for c in api('GET', f"/repos/{D}/pulls/1/reviews/{mine()[0]['id']}/comments", u='bob')); r = draft(); true('shown', r.returncode == 0 and r.stdout.startswith('Not sent yet') and all(x in r.stdout for x in (f'{ids[0]} a.txt:5: first\n', f'{ids[1]} a.txt:^20: second\n    with two lines\n', f'{ids[2]} new.txt:1: third\n')) and '\u200b' not in r.stdout)
r = draft('--json'); true('draft json', [c['id'] for c in json.loads(r.stdout)['comments']] == ids); ok('not in it', draft('--rm', '1'), 1, err=f'has no comment 1. It has: {ids[0]}, '); ok('take one out', draft('--rm', str(ids[2])), out=f'Took out comment {ids[2]}\n'); ok('no such line', draft('-l', 'a.txt:12:x'), 1, err="doesn't show line 12"); ok('one or the other', draft('--discard', '-b', 'x'), 2, err='cannot be used with')
ok('sent as a comment', review('bob', 'comment'), out='Reviewed #1, with 2 comments on lines\n'); true('none left', not mine() and mine(s='COMMENT')[-1]['comments_count'] == 2)
draft('-b', 'What I think', '-l', 'a.txt:5:x'); draft('-l', 'a.txt:6:y'); true('its text stays', mine()[0]['body'] == 'What I think' and 'What I think\n' in draft().stdout); draft('-b', 'Better'); true('or changes', mine()[0]['body'] == 'Better' and mine()[0]['comments_count'] == 2)
draft('-l', 'a.txt:5:hers', u='ann'); true("drew, an administrator, hasn't one", 'no unsent review' in draft(u='drew').stderr); ok('approve sends it', review('bob', 'approve', '-l', 'a.txt:7:z'), out='Approved #1, with 3 comments on lines\n'); true('with its text', mine(s='APPROVED')[-1]['body'] == 'Better')
ok('hers is still there', draft(u='ann'), out=None); ok('changes need a text', review('ann', 'request-changes', '--body', ''), 1, err='nothing was sent'); ok('approve without a text', review('ann', 'approve'), out='Approved #1, with 1 comment on a line\n'); true('nothing invisible', mine('ann', 'APPROVED')[-1]['body'] == '')
draft('-b', 'x'); ok('discard', draft('--discard'), out='Threw away your unsent review of #1\n'); true('gone', not mine()); ok('editor for a draft', draft('--body', env={'EDITOR': "sh -c 'echo Edited > \"$0\"'"}), out='Not sent yet: your review of #1\n'); true('edited', mine()[0]['body'].strip() == 'Edited'); draft('--discard')
r = run('ann', 'pr', 'review', P, 'approve', env={'FJERB_HELP': 'fj'}); true('hidden from fj', r.returncode == 2)
print(f'reviews: {n - bad} of {n} right'); sys.exit(bool(bad))
