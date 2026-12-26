#!/usr/bin/env python3
"""notifications.py OURS: `fjerb notifications` on the test server at localhost:3118, as a new user whom drew's repositories tell things."""
from where import KEYS
import sys, os, json, subprocess, tempfile, time, base64, urllib.request
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; K = int(time.time()); U = f'note{K}'; A, B = f'drew/na{K}', f'drew/nb{K}'; n = bad = 0
drew = 'token ' + dict(l.split() for l in open('.out/tokens'))['drew']; home = tempfile.mkdtemp(); os.makedirs(f'{home}/{KEYS}')
def api(m, p, b=None, who=drew):
    q = urllib.request.Request(H + '/api/v1' + p, json.dumps(b).encode() if b is not None else None, {'Content-Type': 'application/json', 'Authorization': who}, method=m); t = urllib.request.urlopen(q).read()
    return json.loads(t) if t else None
api('POST', '/admin/users', {'username': U, 'email': f'{U}@example.com', 'password': 'password1', 'must_change_password': False})
token = api('POST', f'/users/{U}/tokens', {'name': 't', 'scopes': ['all']}, 'Basic ' + base64.b64encode(f'{U}:password1'.encode()).decode())['sha1']; me = 'token ' + token
json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': token}}}, open(f'{home}/{KEYS}/keys.json', 'w'))
os.mkdir(f'{home}/bin'); open(f'{home}/bin/xdg-open', 'w').write(f'#!/bin/sh\necho "$1" > {home}/opened\n'); os.chmod(f'{home}/bin/xdg-open', 0o755); os.link(f'{home}/bin/xdg-open', f'{home}/bin/open')   # open: on a Mac
def run(*a): return subprocess.run([OURS, 'notifications', *a], cwd=home, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=40, env={'HOME': home, 'PATH': f'{home}/bin:/bin:/usr/bin', 'FJ_FALLBACK_HOST': H})
def ok(what, r, status=0, out='', err=''):   # out: all of it, err: a part; None: whatever
    global n, bad
    n += 1
    if r.returncode != status or (out is not None and r.stdout != out) or err not in r.stderr: bad += 1; print('WRONG', what, r.returncode, repr(r.stdout[-700:]), r.stderr[-700:])
def true(what, x, more=''):
    global n, bad
    n += 1
    if not x: bad += 1; print('WRONG', what, more)
def ids(*a): return [x['id'] for x in json.loads(run('list', *a, '--json').stdout)]
def soon(count):   # Forgejo tells people a moment later
    for _ in range(40):
        if api('GET', '/notifications/new', who=me)['new'] == count: return
        time.sleep(0.25)
    sys.exit(f'no {count} notifications came')
ok('none', run('list'), err='No new notifications'); ok('none at all', run('list', '--all'), err='No notifications'); ok('count 0', run('count'), out='0\n'); ok('nothing to read', run('read', '--all'), out='Nothing was new\n')
for r in (A, B): api('POST', '/user/repos', {'name': r[5:], 'auto_init': True, 'default_branch': 'main'})
api('POST', f'/repos/{A}/issues', {'title': 'Broken', 'body': f'Look, @{U}'}); soon(1)
api('POST', f'/repos/{B}/issues', {'title': 'Other', 'body': f'@{U}'}); soon(2)
api('POST', f'/repos/{A}/contents/a.txt', {'content': 'YQ==', 'branch': 'main', 'new_branch': 'topic', 'message': 'a'}); api('POST', f'/repos/{A}/pulls', {'title': 'Fix', 'body': f'@{U}', 'head': 'topic', 'base': 'main'}); soon(3)
by = {x['subject']['title']: str(x['id']) for x in api('GET', '/notifications', who=me)}; broken, other, fix = by['Broken'], by['Other'], by['Fix']

r = run('list'); l = r.stdout.split('\n'); true('list', r.returncode == 0 and len(l) == 7 and l[l.index(f'{broken} Broken') + 1].startswith(f'    {A}#1, issue, open, ') and l[l.index(f'{fix} Fix') + 1].startswith(f'    {A}#2, pull request, open, '), r)
ok('count', run('count'), out='3\n'); ok('count of one', run('count', '-r', B), out='1\n'); r = run('count', '-r', A, '--json'); true('count --json', json.loads(r.stdout) == {'new': 2}, r)
true('one repository', ids('-r', B) == [int(other)]); true('type', ids('--type', 'pull') == [int(fix)]); true('type and repository', ids('-t', 'issue', '-r', A) == [int(broken)]); ok('page', run('list', '--page', '2'), err='No new')
ok('bad type', run('list', '--type', 'x'), 2, err='invalid value')

r = run('view', broken); true('view the issue', r.returncode == 0 and 'Look, ' in r.stdout and A + '#1' in r.stdout, r)
api('POST', f'/repos/{A}/issues/1/comments', {'body': 'It is **worse** now'}); time.sleep(1); r = run('view', broken); true('view the comment', r.returncode == 0 and 'worse' in r.stdout and 'drew' in r.stdout and 'Look, ' not in r.stdout, r)
r = run('view', broken, '--json'); true('view --json', json.loads(r.stdout)['comment']['body'] == 'It is **worse** now', r); r = run('view', fix); true('view the pull request', r.returncode == 0 and 'Fix' in r.stdout and A + '#2' in r.stdout, r)
true('still new', len(ids()) == 3); ok('no such', run('view', '99999999'), 1, err='does not exist')
def opened(*a):
    r = run('browse', *a); time.sleep(0.5); return r.returncode == 0 and open(f'{home}/opened').read().strip()
x = opened(broken); true('browse', '/issues/1#issuecomment-' in x, x); x = opened(fix); true('browse without a comment', x == f'{H}/{A}/pulls/2', x); x = opened(); true('browse all', x == f'{H}/notifications', x)

ok('which', run('read'), 1, err='Which ones?'); ok('which --repo', run('read', '-r', A), 1, err='Which ones?'); ok('ids and all', run('read', broken, '--all'), 2, err='cannot be used with'); ok('unread needs one', run('unread'), 2, err='required')
ok('pin', run('pin', fix), out=f'Pinned {fix}: Fix\n'); r = run('list'); true('says pinned', 'pull request, open, pinned' in r.stdout, r)
ok('read two', run('read', broken, other), out=f'Marked {broken} as read: Broken\nMarked {other} as read: Other\n'); true('only the pin', ids() == [int(fix)]); true('all of them', len(ids('--all')) == 3); r = run('list', '--all'); true('says read', 'issue, open, read' in r.stdout, r)
ok('unread', run('unread', broken), out=f'Marked {broken} as new: Broken\n'); r = run('unread', other, '--json'); true('unread --json', json.loads(r.stdout)[0]['unread'] is True, r)
ok('all of one', run('read', '--all', '-r', A), out='Marked 1 notification as read\n'); true('the rest', sorted(ids()) == sorted([int(other), int(fix)])); ok('all', run('read', '-a'), out='Marked 1 notification as read\n'); true('the pin stays', ids() == [int(fix)])
ok('read the pin', run('read', fix), out=None); ok('all read', run('list'), err='No new')
# the ones of others
theirs = api('GET', '/notifications?all=true')
if theirs: r = run('read', str(theirs[0]['id'])); ok("somebody else's", r, 1, out='')
print(f'notifications: {n - bad} of {n} right'); sys.exit(bool(bad))
