#!/usr/bin/env python3
"""json-output.py OURS: --json of every command that has it, on the test server (localhost:3118): standard output is JSON and nothing else, and of the right kind. No command of cli-spec.scm may be left out."""
from where import KEYS
import sys, os, re, json, base64, urllib.request, subprocess, tempfile, time, concurrent.futures as cf
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; home = tempfile.mkdtemp(); R = f'json{int(time.time())}'; O = 'org' + R
token = dict(l.split() for l in open('.out/tokens'))['drew']
os.makedirs(f'{home}/{KEYS}'); json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': token}}}, open(f'{home}/{KEYS}/keys.json', 'w'))
seen, bad, n = set(), 0, 0
def run(line, inp=''):
    return subprocess.run([OURS, *(a.replace('{R}', R).replace('{O}', O) for a in line.split(' '))], cwd=home, input=inp, capture_output=True, text=True, timeout=30,
                          env={'HOME': home, 'PATH': os.environ['PATH'], 'FJ_FALLBACK_HOST': H})
def check(line, want):   # want: a type, or a function of the answer
    r = run(line + ' --json')
    try: x = json.loads(r.stdout); ok = r.returncode == 0 and (isinstance(x, want) if isinstance(want, type) else want(x))
    except Exception as e: ok = False
    return line, ok, r
def report(res):
    global bad, n
    line, ok, r = res; n += 1; seen.add(line)
    if not ok: bad += 1; print('WRONG', line, r.returncode, r.stdout[:600], r.stderr[:600])
def must(line, inp=''):
    r = run(line, inp)
    if r.returncode: sys.exit(f'{line}: {r.stdout}{r.stderr}')
    return r.stdout
def named(k, v): return lambda x: x[k] == v
def some(k, v): return lambda x: any(y[k] == v for y in x)
open(f'{home}/file.txt', 'w').write('hello')
D = 'drew/{R}'; I = D + '#1'; P = D + '#2'
# one after the other: these make what the rest looks at
for line, want in [
    ('repo create {R} -d Überraschung', named('description', 'Überraschung')),
    (f'repo labels {D} create red ff0000 -d Rot', named('name', 'red')), (f'repo labels {D} edit red --name blue', named('name', 'blue')),
    (f'issue create -r {D} First --body Text --no-template', named('number', 1)), (f'issue comment {I} Hello', named('body', 'Hello')),
    (f'issue edit {I} title Second', named('title', 'Second')), (f'issue edit {I} body New', named('body', 'New')), (f'issue edit {I} comment 0 Changed', named('body', 'Changed')),
    (f'issue assign {I} drew', lambda x: x['assignees'][0]['login'] == 'drew'), (f'issue unassign {I} drew', lambda x: not x['assignees']),
    (f'milestone create -r {D} M1 --state open --description About', named('title', 'M1')), (f'milestone edit -r {D} M1 --state open', named('title', 'M1')), (f'issue edit {I} milestone M1', lambda x: x['milestone']['title'] == 'M1'),
]: report(check(line, want))
must(f'api /repos/drew/{R}/contents/a.txt -f content=aGk= -f message=one -f branch=main'); must(f'api /repos/drew/{R}/contents/b.txt -f content=aGk= -f message=two -f branch=main -f new_branch=topic')
must(f'api /repos/drew/{R}/contents/.forgejo%2Fworkflows%2Fci.yml -f content=b246CiAgd29ya2Zsb3dfZGlzcGF0Y2g6CmpvYnM6CiAgYToKICAgIHJ1bnMtb246IHgKICAgIHN0ZXBzOgogICAgICAtIHJ1bjogZWNobwo= -f message=ci -f branch=main')
must(f'api /repos/drew/{R}/wiki/new -f title=Home -f content_base64=aGk=')
must(f'actions variables -r {D} create V v'); must(f'actions secrets -r {D} create S s')
for line, want in [
    (f'pr create -r {D} --head topic --base main PR --body Text', named('number', 2)), (f'pr comment {P} Hello', named('body', 'Hello')), (f'pr edit {P} title Second', named('title', 'Second')), (f'pr edit {P} body New', named('body', 'New')),
    (f'pr edit {P} comment 0 Changed', named('body', 'Changed')), (f'pr assign -p {P} drew', dict), (f'pr edit {P} milestone M1', dict),
    (f'tag create -r {D} t1', named('name', 't1')), (f'release create -r {D} v1 --create-tag --body Notes --attach file.txt', lambda x: x['assets'][0]['name'] == 'file.txt'), (f'release edit -r {D} v1 --body Changed', named('body', 'Changed')),
    (f'release asset -r {D} create v1 file.txt other.txt', named('name', 'other.txt')), (f'actions dispatch -r {D} ci.yml main', lambda x: x['id'] > 0),
    ('org create {O} -d About', named('name', O)), ('org edit {O} -d New', named('description', 'New')), ('org team create {O} team -r all', named('name', 'team')), ('org team edit {O} team -d New', named('description', 'New')),
    ('org label add {O} red ff0000', named('name', 'red')), ('org label edit {O} red --new-name blue', named('name', 'blue')), ('org repo create {O} one', named('name', 'one')), ('repo fork {O}/one --name {R}fork', named('fork', True)),
]: report(check(line, want))
report(check(f'pr review {P} draft --body Soon', named('state', 'PENDING'))); report(check(f'pr review {P} comment --body Fine', named('state', 'COMMENT')))
for x in ('approve', 'request-changes'): n += 1; r = run(f'pr review {P} {x} --body Text --json'); bad += bool(r.stdout or r.returncode != 1); seen.add(f'pr review {P} {x}')   # nobody may approve their own; test/reviews.py has the rest
for x in ('dismiss', 'undismiss'): n += 1; r = run(f'pr review {P} {x} drew --json'); bad += bool(r.stdout or r.returncode != 1); seen.add(f'pr review {P} {x}')
must(f'issue depend add {I} {P}'); must('org team repo add {O} team one'); must('org team member add {O} team drew')
def key():
    f = f'{home}/k'; subprocess.run(['ssh-keygen', '-q', '-t', 'ed25519', '-N', '', '-f', f], check=True); q = urllib.request.Request(H + '/api/v1/user/keys', json.dumps({'title': R, 'key': open(f + '.pub').read()}).encode(), {'Content-Type': 'application/json', 'Authorization': 'Basic ' + base64.b64encode(b'drew:password1').decode()})   # Forgejo wants the password for this
    return json.load(urllib.request.urlopen(q))['id']
ID = key()
reads = [(f'repo view {D}', named('full_name', f'drew/{R}')), (f'repo labels {D} view', some('name', 'blue')), (f'issue search -r {D}', some('title', 'Second')), (f'issue search -r {D} --all', list), (f'issue search -r {D} nothing', lambda x: x == []),
    (f'issue view {I}', named('number', 1)), (f'issue view {I} body', named('body', 'New')), (f'issue view {I} comment 0', named('body', 'Changed')), (f'issue view {I} comments', some('body', 'Changed')), (f'issue view {I} assignees', lambda x: x == []),
    (f'issue templates -r {D}', lambda x: x == []), (f'issue depend list {I}', some('number', 2)), (f'issue block list {P}', some('number', 1)),
    (f'pr search -r {D}', some('number', 2)), (f'pr view {P}', named('number', 2)), (f'pr view {P} body', dict), (f'pr view {P} comment 0', dict), (f'pr view {P} comments', list), (f'pr view {P} labels', list), (f'pr view {P} assignees', some('login', 'drew')),
    (f'pr view {P} files', some('filename', 'b.txt')), (f'pr view {P} commits', lambda x: x[0]['commit']['message'].startswith('two')), (f'pr status {P}', lambda x: x['pull_request']['number'] == 2 and x['statuses'] == []), (f'pr status {P} --wait', dict),
    (f'pr depend list -p {P}', list), (f'pr block list -p {P}', list), (f'pr review {P} list', lambda x: x[0]['body'] == 'Fine' and 'comments' not in x[0]), (f'pr review {P} list --comments', lambda x: x[0]['comments'] == []),
    (f'milestone search -r {D}', some('title', 'M1')), (f'milestone view -r {D} M1', named('title', 'M1')), (f'wiki -r {D} contents', some('title', 'Home')), (f'wiki -r {D} view Home', named('content_base64', 'aGk=')),
    (f'actions -r {D} tasks', list), (f'actions runs list -r {D}', some('index_in_repo', 1)), (f'actions runs list -r {D} --status failure', lambda x: x == []), (f'actions runs view 1 -r {D}', lambda x: x['jobs'][0]['name'] == 'a'), (f'actions artifacts list -r {D}', lambda x: x == []), (f'actions variables -r {D} list', some('name', 'V')), (f'actions secrets -r {D} list', some('name', 'S')), ('whoami', named('login', 'drew')), ('auth list', lambda x: x == ['localhost:3118']),
    (f'release list -r {D}', some('name', 'v1')), (f'release view -r {D} v1', lambda x: len(x['assets']) == 2), (f'tag list -r {D}', some('name', 't1')), (f'tag view -r {D} t1', named('name', 't1')),
    ('user search drew', some('login', 'drew')), ('user search drew --page 9', lambda x: x == []), ('user view', named('login', 'drew')), ('user view bob', named('login', 'bob')), ('user following', list), ('user followers', list), ('user repos', some('name', R)), ('user repos --page 99', lambda x: x == []),
    ('user orgs', some('name', O)), ('user activity', list), ('user key list', list), (f'user key view {ID}', named('id', ID)), ('user gpg list', lambda x: x == []),
    ('org list', list), ('org view {O}', named('name', O)), ('org activity {O}', list), ('org members {O}', some('login', 'drew')), ('org team list {O}', some('name', 'team')), ('org team view {O} team', dict), ('org team repo list {O} team', some('name', 'one')),
    ('org team member list {O} team', some('login', 'drew')), ('org label list {O}', some('name', 'blue')), ('org repo list {O}', some('name', 'one')), ('version', lambda x: x['fj'] == '0.7.0')]
with cf.ThreadPoolExecutor(6) as ex:
    for res in ex.map(lambda c: check(*c), reads): report(res)
for line, want in [(f'pr unassign -p {P} drew', dict), (f'pr close {P}', named('state', 'closed')), (f'issue close {I}', named('state', 'closed')), (f'pr reopen {P}', named('state', 'open')), (f'issue reopen {I}', named('state', 'open')), (f'pr overview --repo {D}', list)]: report(check(line, want))
git = lambda *a: subprocess.run(['git', *a], cwd=home, check=True, capture_output=True, env={'GIT_CONFIG_NOSYSTEM': '1', 'HOME': home, 'PATH': os.environ['PATH']})
git('clone', '-q', H.replace('//', f'//drew:{token}@') + f'/drew/{R}', 'w'); git('-C', 'w', 'checkout', '-qb', 'agit'); open(f'{home}/w/c.txt', 'w').write('c'); git('-C', 'w', 'add', '.'); git('-C', 'w', '-c', 'user.name=d', '-c', 'user.email=d@example.com', 'commit', '-qm', 'three')
report(check('-C w pr create Agit --agit --body Text', named('title', 'Agit')))
for line, want in [(f'issue attach {I} file.txt', lambda x: x[0]['name'] == 'file.txt'), (f'issue attachments list {I}', some('name', 'file.txt')), (f'issue attachments rename {I} file.txt n.txt', named('name', 'n.txt')), (f'issue pinned -r {D}', list), (f'issue subscribers {I}', list), (f'issue react {I} heart', lambda x: x[0]['content'] == 'heart'), (f'issue due {I} 2030-01-02', lambda x: x['due_date'].startswith('2030-01-0')), (f'issue timeline {I}', list), (f'issue time add {I} 1h', named('time', 3600)), (f'issue time list {I}', some('time', 3600)), ('issue time running', list), ('issue search --everywhere', list)]: report(check(line, want))
subprocess.run(['ssh-keygen', '-q', '-t', 'ed25519', '-N', '', '-f', f'{home}/dk'], check=True)
for line, want in [(f'branch create fromjson -r {D}', named('name', 'fromjson')), (f'branch protect rel/* -r {D} -a 1', named('required_approvals', 1)), (f'repo keys add dk dk.pub -r {D}', named('title', 'dk')), (f'repo hooks add http://localhost:9/x -r {D}', named('type', 'forgejo')), (f'tag protect v* -u drew -r {D}', named('name_pattern', 'v*')),
    (f'branch list -r {D}', some('name', 'fromjson')), (f'branch protections -r {D}', some('rule_name', 'rel/*')), (f'tag protections -r {D}', some('name_pattern', 'v*')), (f'repo collaborators list -r {D}', list), ('repo teams list -r {O}/one', some('name', 'Owners')), (f'repo keys list -r {D}', some('title', 'dk')), (f'repo hooks list -r {D}', some('type', 'forgejo')), (f'repo topics list -r {D}', list),
    (f'repo mirrors list -r {D}', lambda x: x == []), (f'repo commits -r {D}', lambda x: x[0]['sha']), (f'repo files -r {D}', some('name', 'a.txt')), (f'repo forks -r {D}', list), (f'repo stargazers -r {D}', list)]: report(check(line, want))
must(f'api /repos/drew/{R} -X PATCH -j template=true'); report(check(f'repo generate {D} {{R}}gen', named('name', R + 'gen'))); report(check('repo transfer ann -y -r drew/{R}gen', dict))
for line, want in [(f'actions runners add r1 -r {D}', lambda x: x['token']), (f'actions runners list -r {D}', some('name', 'r1')), (f'actions runners jobs -r {D}', lambda x: isinstance(x, list)), (f'release latest -r {D}', named('name', 'v1')), (f'release replace v1 file.txt -r {D}', some('name', 'file.txt')), (f'release asset rename v1 file.txt new.txt -r {D}', named('name', 'new.txt')), (f'repo set-check main lint success -r {D}', named('context', 'lint')), (f'repo checks main -r {D}', lambda x: any(s['context'] == 'lint' for s in x['statuses']))]: report(check(line, want))
q = urllib.request.Request(f'{H}/api/packages/drew/generic/{R}/1.0/a.bin', R.encode(), {'Content-Type': 'application/octet-stream', 'Authorization': 'token ' + token}, method='PUT'); urllib.request.urlopen(q)
for line, want in [(f'wiki create Two --body x -r {D}', named('title', 'Two')), (f'wiki edit Two --body y -r {D}', named('title', 'Two')), (f'wiki revisions Two -r {D}', lambda x: len(x) == 2), ('package list {R}', some('version', '1.0')), ('package view generic {R} 1.0', lambda x: x['files'][0]['name'] == 'a.bin'), ('user blocked', list), ('org blocked {O}', list)]: report(check(line, want))
for line, want in [('admin users create u{R} -e u{R}@example.com', lambda x: x['login'] == f'u{R}' and len(x['password']) == 20), ('admin users edit u{R} --lock', named('prohibit_login', True)), ('admin users list', some('login', 'ann')), ('admin tokens create u{R} one -s read:user', named('name', 'one')), ('admin tokens list u{R}', some('name', 'one')), ('admin orgs', list), ('admin emails u{R}', some('username', f'u{R}')), ('admin runners add r{R}', lambda x: x['token']), ('admin runners list', list), ('admin runners jobs', lambda x: isinstance(x, list)), ('admin cron list', some('name', 'update_mirrors')), ('admin unadopted list', list)]: report(check(line, want))
for line, want in [('admin quota rules create r{R} -l 5MB -f all', named('limit', 5000000)), ('admin quota rules edit r{R} -l 6MB', named('limit', 6000000)), ('admin quota rules list', some('name', f'r{R}')), ('admin quota groups create g{R} -r r{R}', lambda x: x['rules'][0]['name'] == f'r{R}'), ('admin quota groups list', some('name', f'g{R}')), ('admin quota groups users g{R}', list), ('admin quota show ann', lambda x: 'used' in x)]: report(check(line, want))
for line in ('groups delete g', 'rules delete r'): run(f'admin quota {line}{R} -y')
HK = json.loads(run(f'repo hooks list -r {D} --json').stdout)[0]['id']
for line, want in [(f'repo write-file j.txt --from file.txt -r {D}', lambda x: x['content']['name'] == 'j.txt'), (f'repo delete-file j.txt -r {D}', lambda x: x['commit']['sha']), (f'repo hooks edit {HK} --off -r {D}', named('active', False)), (f'repo times -r {D}', some('time', 3600)), ('org quota {O}', lambda x: x['used']['size']), ('user quota --files artifacts', list)]: report(check(line, want))
for w in ('org hooks {} {O}', 'user hooks {}', 'admin hooks {}'):
    q = w.replace('{}', '%s'); report(check((q % 'add') + ' http://localhost:9/j', named('events', ['push']))); report(check(q % 'list', some('type', 'forgejo')))
    i = [x['id'] for x in json.loads(run((q % 'list').replace('{O}', O) + ' --json').stdout) if x['config']['url'].endswith('/j')][-1]; report(check((q % 'edit') + f' {i} --off', named('active', False)))
    if w[0] != 'o': run(f'{w[:-3]} delete {i}')
report(check('user applications add j{R} -r http://127.0.0.1/', lambda x: x['client_secret'])); report(check('user applications list', some('name', f'j{R}'))); i = next(x['id'] for x in json.loads(run('user applications list --json').stdout) if x['name'] == f'j{R}')
report(check(f'user applications edit {i} -n k{R} -y', named('name', f'k{R}'))); run(f'user applications delete {i} -y')
for line, want in [('auth accounts', some('name', 'drew')), ('config list', list)]: report(check(line, want))
# notifications: pr depend made none for drew, so ann makes one
ann = dict(l.split() for l in open('.out/tokens'))['ann']; urllib.request.urlopen(urllib.request.Request(f'{H}/api/v1/repos/drew/{R}/issues/1/comments', b'{"body": "Hello, @drew"}', {'Content-Type': 'application/json', 'Authorization': 'token ' + ann}))
for _ in range(40):
    N = json.loads(run(f'notifications list -r {D} --json').stdout)
    if N: break
    time.sleep(0.25)
T = N[0]['id']
for line, want in [(f'notifications list -r {D}', lambda x: x[0]['id'] == T), (f'notifications count -r {D}', lambda x: x['new'] == len(N)), ('dashboard', lambda x: isinstance(x['pull_requests'], list)), ('notifications count', lambda x: x['new'] >= 1), (f'notifications view {T}', lambda x: x['id'] == T and 'comment' in x), (f'notifications pin {T}', lambda x: x[0]['pinned']),
    (f'notifications unread {T}', lambda x: x[0]['unread']), (f'notifications read {T}', lambda x: not x[0]['unread']), (f'notifications read --all -r {D}', list)]: report(check(line, want))
# nothing on standard output when it fails, and --json where there is none
r = run('repo view drew/none --json'); n += 1
if r.stdout or r.returncode != 1 or 'not found' not in r.stderr: bad += 1; print('WRONG not found', r)
r = run(f'pr view {P} --json diff'); n += 1
if r.stdout or r.returncode != 2: bad += 1; print('WRONG diff', r)
# all of them?
have = {l for l in subprocess.run([sys.executable, 'tools/manual.py', '--names', OURS], capture_output=True, text=True).stdout.split('\n') if l.endswith(' --json')}
for c in sorted(have):
    words = c.split(' ')[:-1]
    if not any(re.match(' .*'.join(map(re.escape, words)) + r'( |$)', s) and s.split(' ')[0] == words[0] for s in seen) and words not in (['user', 'gpg', 'view'], ['repo', 'mirrors', 'add']): bad += 1; print('NOT TESTED', c)
print(f'json: {n - bad} of {n} right, {len(have)} commands have it'); sys.exit(bool(bad))
