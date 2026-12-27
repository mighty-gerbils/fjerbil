#!/usr/bin/env python3
"""prs.py OURS: what `fjerb pr` has and fj hasn't: create --push and --update, checkout --track, update, reopen, merge --auto and --head-commit, overview; on the test server at localhost:3118. git makes the commits, ours has none in its PATH."""
from where import KEYS
import sys, os, json, subprocess, tempfile, time, base64, urllib.request, pty, select
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; R = f'prs{int(time.time())}'; D = f'drew/{R}'; n = bad = 0
tokens = dict(l.split() for l in open('.out/tokens')); home = tempfile.mkdtemp(); os.makedirs(f'{home}/{KEYS}')
json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': tokens['drew']}}}, open(f'{home}/{KEYS}/keys.json', 'w'))
ENV = {'HOME': home, 'PATH': '/nothing', 'FJ_FALLBACK_HOST': H}; auth = lambda u: H.replace('//', f'//{u}:{tokens[u]}@')
def run(*a, cwd='p'): return subprocess.run([OURS, *a], cwd=f'{home}/{cwd}', stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=40, env=ENV)
def git(*a, cwd='p'): return subprocess.run(['git', '-c', 'user.name=d', '-c', 'user.email=d@example.com', *a], cwd=f'{home}/{cwd}', check=True, capture_output=True, text=True, env={'GIT_CONFIG_NOSYSTEM': '1', **ENV, 'PATH': os.environ['PATH']}).stdout.strip()
def ok(what, r, status=0, out='', err=''):   # out: all of it, err: a part; None: whatever
    global n, bad
    n += 1
    if r.returncode != status or (out is not None and r.stdout != out) or err not in r.stderr: bad += 1; print('WRONG', what, r.returncode, repr(r.stdout[-700:]), r.stderr[-700:])
def true(what, x, more=''):
    global n, bad
    n += 1
    if not x: bad += 1; print('WRONG', what, more)
def api(m, p, b=None, u='drew'):
    q = urllib.request.Request(H + '/api/v1' + p, json.dumps(b).encode() if b is not None else None, {'Content-Type': 'application/json', 'Authorization': 'token ' + tokens[u]}, method=m); t = urllib.request.urlopen(q).read()
    return json.loads(t) if t else None
def soon(f):   # the server does some things a moment later
    end = time.time() + 15
    while not (x := f()) and time.time() < end: time.sleep(0.2)
    return x
def pr(i): return api('GET', f'/repos/{D}/pulls/{i}')
def commit(f, text, m, cwd='p'): open(f'{home}/{cwd}/{f}', 'a').write(text + '\n'); git('add', '.', cwd=cwd); git('commit', '-qm', m, cwd=cwd)
def tip(b): return api('GET', f'/repos/{D}/branches/{b}')['commit']['id']
api('POST', '/user/repos', {'name': R, 'auto_init': True, 'default_branch': 'main'}); git('clone', '-q', f'{auth("drew")}/{D}', 'p', cwd='.')

# create: a branch that was never pushed
commit('m.txt', 'm', 'on main'); ok('from the base', run('pr', 'create', '--push', 'X', '--body', ''), 1, err='main is the branch that the pull request would go into'); true('main not pushed', tip('main') != git('rev-parse', 'HEAD')); git('reset', '-q', '--hard', 'origin/main')
git('checkout', '-qb', 'one'); commit('a.txt', 'a', 'Add a')
ok('no title', run('pr', 'create', '--body', 'x'), 1, err='title is required')
ok('create', run('pr', 'create', 'First', '--body', 'Its text'), out=None); true('there', pr(1)['title'] == 'First' and pr(1)['head']['sha'] == git('rev-parse', 'HEAD'))
true('follows', git('config', 'branch.one.remote') == 'origin' and git('config', 'branch.one.merge') == 'refs/heads/one' and 'origin/one' in git('branch', '-avv'))
ok('exists', run('pr', 'create', 'Other', '--body', ''), 1, err='from this branch already: #1. With --update'); true('unchanged', pr(1)['title'] == 'First')
commit('a.txt', 'b', 'More'); ok('ahead', run('pr', 'create', 'Other', '--body', ''), 1, err="1 commit here isn't pushed: use --push")
ok('update', run('pr', 'create', 'Better', '--push', '--update'), out='Updated #1: "Better"\n', err='Pushed one to origin'); x = pr(1); true('updated', (x['title'], x['body'], x['head']['sha']) == ('Better', 'Its text', git('rev-parse', 'HEAD')))
r = run('pr', 'create', '--update', '--body', 'New text', '--json'); true('update --json', r.returncode == 0 and json.loads(r.stdout)['body'] == 'New text' and pr(1)['title'] == 'Better', r)
ok('both', run('pr', 'create', '--push', '--head', 'one', 'X'), 2, err='cannot be used with')
git('checkout', '-q', 'main'); git('checkout', '-qb', 'two'); commit('two.txt', '2', 'Second one')
def on_terminal(*a, say):   # what it writes, with a terminal for its input
    m, s = pty.openpty(); p = subprocess.Popen([OURS, *a], cwd=f'{home}/p', stdin=s, stdout=s, stderr=s, env={**ENV, 'TERM': 'dumb'}); os.close(s); text = b''; said = False; end = time.time() + 30
    while time.time() < end:
        if select.select([m], [], [], 0.2)[0]:
            try: text += os.read(m, 4096)
            except OSError: break
        if not said and b']: ' in text: os.write(m, say.encode()); said = True
    return p.wait(5), text.decode().replace('\u2068', '').replace('\u2069', '')
c, t = on_terminal('pr', 'create', '--body', 'x', say='\n'); true('asks for the title', c == 0 and 'Title [Second one]: ' in t and pr(2)['title'] == 'Second one', t)

# reopen
ok('close', run('pr', 'close', '1'), out=None); ok('reopen', run('pr', 'reopen', '1', '-w', 'Once more'), out='Opened #1 again: "Better"\n'); true('open', pr(1)['state'] == 'open' and api('GET', f'/repos/{D}/issues/1/comments')[-1]['body'] == 'Once more')
api('POST', f'/repos/{D}/issues', {'title': 'I'}); run('issue', 'close', '3'); r = run('issue', 'reopen', '3', '--json'); true('issue reopen', r.returncode == 0 and json.loads(r.stdout)['state'] == 'open', r)

# update from the base
api('POST', f'/repos/{D}/contents/base.txt', {'content': 'eA==', 'branch': 'main', 'message': 'on main'}); before = tip('one')
ok('update merge', run('pr', 'update', '1'), out='one has everything of main now\n'); true('merged in', soon(lambda: tip('one') != before)); time.sleep(3); ok('update again', run('pr', 'update', '1'), out='one had everything of main already\n')
ok('update rebase', run('pr', 'update', '--rebase', '2'), out='two has everything of main now\n'); true('rebased', soon(lambda: len(api('GET', f'/repos/{D}/pulls/2/commits')) == 1 and tip('two') != git('rev-parse', 'two')))

# checkout --track
ok('diverged', run('pr', 'checkout', '2', '--track'), 1, err='Your branch two has commits'); true('still there', git('log', '-1', '--format=%s', 'two') == 'Second one')
ok('track', run('pr', 'checkout', '1', '--track'), out=None); true('on it', git('branch', '--show-current') == 'one' and git('rev-parse', 'HEAD') == tip('one') and git('status', '-sb').split('\n')[0] == '## one...origin/one')
commit('a.txt', 'c', 'After'); git('push', '-q'); true('git push goes there', tip('one') == git('rev-parse', 'HEAD'))
ok('other name', run('pr', 'checkout', '2', '--track', '--branch-name', 'mine'), out=None); true('its upstream', git('config', 'branch.mine.merge') == 'refs/heads/two' and git('rev-parse', 'mine') == tip('two'))
F = f'{R}f'; api('POST', f'/repos/{D}/forks', {'name': F}, 'ann'); time.sleep(3); git('clone', '-q', f'{auth("ann")}/ann/{F}', 'f', cwd='.'); git('checkout', '-qb', 'forked', cwd='f'); commit('f.txt', 'f', 'Forked', 'f'); git('push', '-q', 'origin', 'forked', cwd='f')
i = api('POST', f'/repos/{D}/pulls', {'title': 'From a fork', 'head': 'ann:forked', 'base': 'main'}, 'ann')['number']
ok('fork', run('pr', 'checkout', str(i), '--track'), out=None); true('its remote', git('config', 'branch.forked.remote') == f'{H}/ann/{F}.git' and git('log', '-1', '--format=%s') == 'Forked')

# merge, when the checks are done
S = lambda b, s: api('POST', f'/repos/{D}/statuses/{tip(b)}', {'state': s, 'context': 'ci'}); S('one', 'pending')
ok('wrong commit', run('pr', 'merge', '1', '--head-commit', '0' * 40), 1, err='head out of date'); ok('nothing scheduled', run('pr', 'merge', '1', '--cancel-auto'), 1, err="#1 wasn't going to be merged")
# protected first: Forgejo merges into a branch that requires no checks as soon as anything happens there
api('POST', f'/repos/{D}/branches', {'new_branch_name': 'loose', 'old_branch_name': 'main'}); api('POST', f'/repos/{D}/contents/l.txt', {'content': 'bA==', 'branch': 'loose', 'new_branch': 'three', 'message': 'l'}); l = api('POST', f'/repos/{D}/pulls', {'title': 'Loose', 'head': 'three', 'base': 'loose'})['number']; S('three', 'pending')
ok('warns', run('pr', 'merge', str(l), '--auto'), out=None, err="loose doesn't require any checks"); run('pr', 'close', str(l))
api('POST', f'/repos/{D}/branch_protections', {'rule_name': 'main', 'enable_status_check': True, 'status_check_contexts': ['ci']})
ok('auto', run('pr', 'merge', '1', '--auto'), out='#1 will be merged when its checks have passed\n'); ok('cancel', run('pr', 'merge', '1', '--cancel-auto'), out="#1 won't be merged by itself any more\n")
r = run('pr', 'merge', '1', '--auto', '--head-commit', tip('one')); true('no warning', r.stderr == '', r); ok('auto again', r, out='#1 will be merged when its checks have passed\n')

# overview
api('PUT', f'/repos/{D}/collaborators/ann', {'permission': 'write'}); api('POST', f'/repos/{D}/pulls/2/reviews', {'event': 'REQUEST_CHANGES', 'body': 'no'}, 'ann'); api('POST', f'/repos/{D}/pulls/2/reviews', {'event': 'APPROVED'}, 'ann'); S('two', 'failure')
api('POST', f'/repos/{D}/pulls/1/requested_reviewers', {'reviewers': ['ann']}); api('PATCH', f'/repos/{D}/pulls/{i}', {'title': 'WIP: From a fork'}); r = run('pr', 'overview'); l = r.stdout.split('\n')
true('overview', r.returncode == 0 and l[:2] == [f'#{i} WIP: From a fork', '    ann, forked → main: draft, no checks'] and '#2 Second one' in l and '    drew, two → main: 1 check failed, 1 approved' in l and '    drew, one → main: 1 check running, waits for 1 review' in l, r)
r = run('pr', 'overview', '--creator', 'ann', '--json'); true('overview --json', [(x['number'], x['reviews'], x['combined_status']['total_count']) for x in json.loads(r.stdout)] == [(i, [], 0)], r); ok('overview none', run('pr', 'overview', '--base', 'two'), err='No open pull requests')
S('one', 'success')
for _ in range(20):
    if pr(1)['merged']: break
    time.sleep(0.5)
true('merged by itself', pr(1)['merged'])
r = subprocess.run([OURS, 'pr', 'merge', '2', '--auto'], cwd=f'{home}/p', capture_output=True, text=True, env={**ENV, 'FJERB_HELP': 'fj'}); true('hidden from fj', r.returncode == 2)
# one after another: Forgejo looks at the others again after each merge, and refuses until then
Q = f'drew/{R}q'; api('POST', '/user/repos', {'name': f'{R}q', 'auto_init': True, 'default_branch': 'main'})
for k in range(1, 5): api('POST', f'/repos/{Q}/contents/f{k}', {'content': 'eA==', 'message': 'm', 'branch': 'main', 'new_branch': f'b{k}'}); api('POST', f'/repos/{Q}/pulls', {'title': f'P{k}', 'head': f'b{k}', 'base': 'main'})
for k in range(1, 5): ok(f'merge {k} at once', subprocess.run([OURS, 'pr', 'merge', f'{Q}#{k}', '--method', 'squash'], cwd=home, capture_output=True, text=True, env=ENV), out=None)
t = time.time(); subprocess.run([OURS, 'pr', 'view', f'{Q}#1'], cwd=home, capture_output=True, env=ENV); one = time.time() - t   # in an emulator that alone takes seconds; trying again takes 5.6 and more
t = time.time(); r = subprocess.run([OURS, 'pr', 'merge', f'{Q}#1'], cwd=home, capture_output=True, text=True, env=ENV); true('merged already: says so at once', r.returncode == 1 and time.time() - t < 3 + 2 * one, r)
# right after a push the server may not know the branch yet, and says 404: a server between that and us says so twice
import http.server, threading, urllib.error
late = {'left': 2, 'asked': 0}
class Late(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        b = self.rfile.read(int(self.headers.get('Content-Length') or 0)) or None; made = self.command == 'POST' and self.path.endswith('/pulls'); late['asked'] += made
        if made and late['left'] > 0: late['left'] -= 1; code, h, t = 404, 'application/json', b'{"message":"The target couldn\'t be found."}'
        else:
            q = urllib.request.Request(H + self.path, b, {k: v for k, v in self.headers.items() if k.lower() not in ('host', 'connection', 'accept-encoding', 'content-length')}, method=self.command)
            try: r = urllib.request.urlopen(q)
            except urllib.error.HTTPError as e: r = e
            code, h, t = r.status, r.headers.get('Content-Type', ''), r.read()
            if 'json' in h: t = t.replace(b'localhost:3118', b'localhost:%d' % PORT)
        self.send_response(code); self.send_header('Content-Type', h); self.send_header('Content-Length', str(len(t))); self.end_headers(); self.wfile.write(t)
    do_POST = do_PATCH = do_GET
between = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Late); PORT = between.server_port; threading.Thread(target=between.serve_forever, daemon=True).start()
k = json.load(open(f'{home}/{KEYS}/keys.json')); k['hosts'][f'localhost:{PORT}'] = {'type': 'Application', 'token': tokens['drew']}; json.dump(k, open(f'{home}/{KEYS}/keys.json', 'w'))
git('clone', '-q', f'{auth("drew")}/{D}', 'late', cwd='.'); git('checkout', '-qb', 'late', cwd='late'); commit('late.txt', 'l', 'Late', cwd='late'); git('push', '-qu', 'origin', 'late', cwd='late')
git('remote', 'set-url', 'origin', f'http://localhost:{PORT}/{D}', cwd='late'); r = run('pr', 'create', 'Late', '--body', 'b', cwd='late')
ok('a branch that the server does not know yet', r, out=None); true('asked again', late['asked'] == 3 and 'Late' in r.stdout, str(late))
late.update(left=99, asked=0); t = time.time(); ok('one that is nowhere', run('pr', 'create', 'No', '--body', 'b', '--head', 'nowhere', cwd='late'), 1, err='not found'); true('at once', late['asked'] <= 1 and time.time() - t < 4 + 2 * one, str(late))

print(f'prs: {n - bad} of {n} right'); sys.exit(bool(bad))
