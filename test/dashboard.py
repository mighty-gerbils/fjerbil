#!/usr/bin/env python3
"""dashboard.py OURS: `fjerb dashboard` on the test server at localhost:3118, as a new user with repositories of their own and work in drew's."""
import sys, os, json, subprocess, tempfile, time, base64, urllib.request
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; K = int(time.time()); U = f'dash{K}'; A, B = f'drew/da{K}', f'{U}/own'; n = bad = 0
drew = 'token ' + dict(l.split() for l in open('.out/tokens'))['drew']; home = tempfile.mkdtemp(); os.makedirs(f'{home}/.local/share/forgejo-cli')
def api(m, p, b=None, who=drew):
    q = urllib.request.Request(H + '/api/v1' + p, json.dumps(b).encode() if b is not None else None, {'Content-Type': 'application/json', 'Authorization': who}, method=m); t = urllib.request.urlopen(q).read()
    return json.loads(t) if t else None
api('POST', '/admin/users', {'username': U, 'email': f'{U}@example.com', 'password': 'password1', 'must_change_password': False})
token = api('POST', f'/users/{U}/tokens', {'name': 't', 'scopes': ['all']}, 'Basic ' + base64.b64encode(f'{U}:password1'.encode()).decode())['sha1']; me = 'token ' + token
json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': token}}}, open(f'{home}/.local/share/forgejo-cli/keys.json', 'w'))
def run(*a): return subprocess.run([OURS, 'dashboard', *a], cwd=home, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=60, env={'HOME': home, 'PATH': '/nothing', 'FJ_FALLBACK_HOST': H})
def true(what, x, more=''):
    global n, bad
    n += 1
    if not x: bad += 1; print('WRONG', what, more)
def until(f):   # Forgejo indexes and tells people a moment later
    for _ in range(60):
        if f(): return
        time.sleep(0.25)
    sys.exit('the server never got there')
def sha(r, b): return api('GET', f'/repos/{r}/branches/{b}')['commit']['id']
def status(r, b, s, c='ci'): api('POST', f'/repos/{r}/statuses/{sha(r, b)}', {'state': s, 'context': c})
def pull(r, b, title, who): api('POST', f'/repos/{r}/contents/{b}', {'content': 'YQ==', 'branch': 'main', 'new_branch': b, 'message': b}, who); return api('POST', f'/repos/{r}/pulls', {'title': title, 'head': b, 'base': 'main'}, who)['number']
r = run(); true('nothing', (r.returncode, r.stdout) == (0, '') and 'Nothing waits for you' in r.stderr, r)
r = run('--json'); true('nothing --json', json.loads(r.stdout) == {'review_requested': [], 'pull_requests': [], 'issues': [], 'failing': [], 'notifications': 0}, r)

api('POST', '/user/repos', {'name': 'own', 'auto_init': True, 'default_branch': 'main'}, me); api('POST', '/user/repos', {'name': 'empty'}, me); api('POST', '/user/repos', {'name': A[5:], 'auto_init': True, 'default_branch': 'main'}); api('PUT', f'/repos/{A}/collaborators/{U}', {'permission': 'write'})
mine = pull(B, 'one', 'My own', me); there = pull(A, 'two', 'Mine elsewhere', me); theirs = pull(A, 'three', 'Look at this', drew); done = pull(A, 'four', 'Seen already', drew)
for i in (theirs, done): api('POST', f'/repos/{A}/pulls/{i}/requested_reviewers', {'reviewers': [U]})
api('POST', f'/repos/{A}/pulls/{done}/reviews', {'event': 'APPROVED'}, me)
status(B, 'one', 'success'); status(A, 'two', 'failure'); status(B, 'main', 'failure', 'nightly'); status(B, 'main', 'success', 'build')
issue = api('POST', f'/repos/{A}/issues', {'title': 'Yours to do', 'assignees': [U], 'due_date': '2030-05-06T00:00:00Z'})['number']; api('POST', f'/repos/{A}/issues', {'title': 'Not yours'})
S = lambda **q: api('GET', '/repos/issues/search?state=open&' + '&'.join(f'{k}={v}' for k, v in q.items()), who=me)
until(lambda: len(S(type='pulls', created='true')) == 2 and len(S(type='pulls', review_requested='true')) >= 1 and len(S(type='issues', assigned='true')) == 1); until(lambda: api('GET', '/notifications/new', who=me)['new'] >= 1)

r = run(); o = r.stdout; true('works', r.returncode == 0 and r.stderr == '', r)
parts = {p.split('\n')[0]: p.split('\n')[1:] for p in o.strip().split('\n\n')}
w = parts.get('Waiting for your review', []); true('reviews', w == [f'{A}#{theirs} Look at this', '    drew, three → main: no checks, waits for 1 review'], o)
true('not what I reviewed', 'Seen already' not in o, o)
p = parts.get('Your pull requests', []); true('mine', f'{B}#{mine} My own' in p and f'    {U}, one → main: checks passed' in p and f'{A}#{there} Mine elsewhere' in p and f'    {U}, two → main: 1 check failed' in p and len(p) == 4, o)
true('issues', parts.get('Issues assigned to you') == [f'{A}#{issue} Yours to do, due May 6, 2030'], o); true('failing', parts.get('Failing on the main branch') == [f'{B} main: nightly'], o)
true('notifications', 'new notification' in o.strip().split('\n')[-1], o)
x = json.loads(run('--json').stdout); true('--json', [q['number'] for q in x['review_requested']] == [theirs] and len(x['pull_requests']) == 2 and 'reviews' in x['pull_requests'][0] and x['issues'][0]['title'] == 'Yours to do' and x['failing'][0]['repository'] == B and x['notifications'] >= 1, x.keys())
x = json.loads(run('--owner', U, '--json').stdout); true('--owner', [q['title'] for q in x['pull_requests']] == ['My own'] and x['review_requested'] == [] and x['issues'] == [] and len(x['failing']) == 1, x)
x = json.loads(run('--owner', 'drew', '--json').stdout); true('--owner drew', [q['title'] for q in x['pull_requests']] == ['Mine elsewhere'] and x['failing'] == [], x)
r = run('--owner', 'nobodyatall'); true('no such owner', r.returncode in (0, 1) and r.stdout.count('#') == 0, r)
for i in range(22): api('POST', f'/repos/{A}/issues', {'title': f'More {i}', 'assignees': [U]})
until(lambda: len(S(type='issues', assigned='true', limit=50)) == 23); r = run(); true('more', '… and 3 more' in r.stdout, r)
# a token that may not do everything
def narrow(*scopes): t = api('POST', f'/users/{U}/tokens', {'name': '-'.join(scopes).replace(':', '_'), 'scopes': scopes}, 'Basic ' + base64.b64encode(f'{U}:password1'.encode()).decode())['sha1']; json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': t}}}, open(f'{home}/.local/share/forgejo-cli/keys.json', 'w'))
narrow('read:issue', 'read:repository', 'read:user'); r = run(); true('without notifications', r.returncode == 0 and 'Your pull requests' in r.stdout and 'notification' not in r.stdout and r.stderr.startswith('Left out: access denied: ') and '[read:notification]' in r.stderr and r.stderr.count('\n') == 1, r)
r = run('--json'); x = json.loads(r.stdout); true('left out of --json', 'notifications' not in x and len(x['pull_requests']) == 2 and 'Left out' in r.stderr, x.keys())
r = subprocess.run([OURS, 'notifications', 'count'], cwd=home, capture_output=True, text=True, env={'HOME': home, 'PATH': '/nothing', 'FJ_FALLBACK_HOST': H}); true('notifications says why', r.returncode == 1 and '[read:notification]' in r.stderr, r)
narrow('read:package'); r = run(); true('nothing at all', r.returncode == 1 and r.stdout == '' and r.stderr.startswith('Error: access denied: '), r)
print(f'dashboard: {n - bad} of {n} right'); sys.exit(bool(bad))
