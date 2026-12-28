#!/usr/bin/env python3
"""issues.py OURS: what `fjerb issue` has and fj hasn't, on the test server at localhost:3118."""
from where import KEYS
import sys, os, pty, json, subprocess, tempfile, time, urllib.request
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; K = int(time.time()); D = f'drew/is{K}'; n = bad = 0
tokens = dict(l.split() for l in open('.out/tokens')); home = tempfile.mkdtemp(); os.makedirs(f'{home}/{KEYS}')
json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': tokens['drew']}}}, open(f'{home}/{KEYS}/keys.json', 'w'))
def run(*a, say=''): return subprocess.run([OURS, 'issue', *a], cwd=home, input=say, capture_output=True, text=True, timeout=40, env={'HOME': home, 'PATH': '/nothing', 'FJ_FALLBACK_HOST': H})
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
def issue(i=1): return api('GET', f'/repos/{D}/issues/{i}')
api('POST', '/user/repos', {'name': D[5:], 'auto_init': True, 'default_branch': 'main'})
for t in ('One', 'Two', 'Three'): api('POST', f'/repos/{D}/issues', {'title': f'{t} {K}'})
for l in ('bug', 'new'): api('POST', f'/repos/{D}/labels', {'name': l, 'color': '#ff0000'})
for c in ('first', 'second'): api('POST', f'/repos/{D}/issues/1/comments', {'body': c})
I = D + '#1'; comments = lambda: [c['body'] for c in api('GET', f'/repos/{D}/issues/1/comments')]

ok('pin', run('pin', I), out=f'Pinned {I}\n'); true('is pinned', issue()['pin_order'] == 1); ok('unpin', run('unpin', I), out=f"{I} isn't pinned any more\n"); true('is not pinned', issue()['pin_order'] == 0)
P = lambda *a: run('pinned', '-r', D, *a); ok('nothing pinned', P(), err='No pinned issues'); run('pin', I); ok('pin a second at the top', run('pin', D + '#2', '--position', '1'), out=f'Pinned {D}#2 at place 1\n'); ok('in order', P(), out=f'1. #2 Two {K}\n2. #1 One {K}\n')
ok('move', run('pin', D + '#2', '-p', '2'), out=f'Pinned {D}#2 at place 2\n'); true('moved', [x['number'] for x in json.loads(P('--json').stdout)] == [1, 2]); ok('behind the last', run('pin', D + '#2', '-p', '3'), 1, err='only places 1 to 2'); ok('no place 0', run('pin', D + '#3', '-p', '0'), 1, err='only places 1 to 3'); true('still two', P().stdout.count('\n') == 2)
run('unpin', I); run('unpin', D + '#2')
ok('lock', run('lock', I, 'Too heated'), out=f'Locked {I}\n'); true('is locked', issue()['is_locked']); ok('lock again', run('lock', I, 'x'), out=f'{I} was locked already\n'); ok('unlock', run('unlock', I), out=f'Unlocked {I}\n'); ok('unlock again', run('unlock', I), out=f"{I} wasn't locked\n"); ok('lock without a reason', run('lock', I), 2, err='<REASON>')

open(f'{home}/a.txt', 'w').write('hello'); open(f'{home}/b.txt', 'w').write('there')
r = run('attach', I, 'a.txt', f'{home}/b.txt'); true('attach', r.returncode == 0 and r.stdout.startswith('Attached a.txt: http') and [a['name'] for a in issue()['assets']] == ['a.txt', 'b.txt'], r)
true('what was sent', urllib.request.urlopen(urllib.request.Request(issue()['assets'][0]['browser_download_url'], headers={'Authorization': 'token ' + tokens['drew']})).read() == b'hello')
r = run('attach', I, 'a.txt', '--comment', '1'); true('to a comment', r.returncode == 0 and api('GET', f'/repos/{D}/issues/1/comments')[1]['assets'][0]['name'] == 'a.txt', r)
r = run('attach', I, 'a.txt', 'none.txt'); true('one is missing', r.returncode == 1 and r.stdout == '' and len(issue()['assets']) == 2, r); ok('no such comment', run('attach', I, 'a.txt', '-c', '9'), 1, err="comment 9 doesn't exist")

A = lambda *a: run('attachments', *a); ids = lambda: [a['id'] for a in issue()['assets']]; names = lambda: [a['name'] for a in issue()['assets']]
r = A('list', I); true('attachments', r.stdout.startswith(f'{ids()[0]} a.txt 5 B, http') and r.stdout.count('\n') == 2, r); ok('rename', A('rename', I, 'b.txt', 'c d.txt'), out='b.txt is called c d.txt now\n'); true('renamed', names() == ['a.txt', 'c d.txt'])
ok('no such file', A('delete', I, 'b.txt'), 1, err='No attached file is called b.txt'); run('attach', I, 'a.txt'); ok('two of that name', A('delete', I, 'a.txt'), 1, err=f'Take the id of one: {ids()[0]}, {ids()[2]}'); ok('by id', A('delete', I, str(ids()[2])), out='Deleted a.txt\n'); ok('delete', A('delete', I, 'c d.txt'), out='Deleted c d.txt\n'); true('one is left', names() == ['a.txt'])
r = A('list', I, '-c', '1'); true('of a comment', ' a.txt 5 B, ' in r.stdout and r.returncode == 0, r); ok('rename there', A('rename', I, 'a.txt', 'z.txt', '-c', '1'), out=None); ok('delete there', A('delete', I, 'z.txt', '-c', '1'), out='Deleted z.txt\n'); ok('none there', A('list', I, '-c', '1'), err='No files are attached')

ok('no reactions', run('react', I), out=f'No reactions to {I}\n'); ok('react', run('react', I, 'heart'), out='heart drew\n'); ok('twice', run('react', I, 'heart'), out='heart drew\n'); ok('an emoji', run('react', I, '👍'), out='heart drew\n+1 drew\n'); ok('unreact', run('react', I, 'heart', '--rm'), out='+1 drew\n')
ok('minus one', run('react', I, '--comment', '0', '--', '-1'), out='-1 drew\n'); ok('not allowed', run('react', I, 'zz'), 1, err='not an allowed reaction')

ok('no due date', run('due', I), out=f'{I} has no due date\n'); ok('due', run('due', I, '2030-05-06'), out=f'{I} is due May 6, 2030 now\n'); true('is due', issue()['due_date'].startswith('2030-05-06')); ok('show due', run('due', I), out=f'{I} is due May 6, 2030\n'); ok('unset due', run('due', I, '--unset'), out=f'{I} has no due date any more\n'); true('no due', issue()['due_date'] is None)
for x in ('tomorrow', '2030-13-01', '2030-5-6'): ok(x, run('due', I, x), 2, err="this isn't a day")

ok('labels', run('label', I, D + '#2', '--add', 'bug', '--add', 'new'), out=f'Changed the labels of {I}\nChanged the labels of {D}#2\n'); true('have them', all({l['name'] for l in issue(i)['labels']} == {'bug', 'new'} for i in (1, 2)))
ok('labels off', run('label', I, D + '#2', '--rm', 'new'), out=None); true('one is left', all([l['name'] for l in issue(i)['labels']] == ['bug'] for i in (1, 2)))

sub = lambda: api('GET', f'/repos/{D}/issues/1/subscriptions/check')['subscribed']
ok('unsubscribe', run('unsubscribe', I), out=f'You get no more notifications about {I}\n'); true('not subscribed', not sub()); ok('subscribe', run('subscribe', I), out=f'You get notifications about {I} now\n'); true('subscribed', sub())

ok('subscribers', run('subscribers', I), out='drew\n'); ok('somebody else', run('subscribe', I, '--user', 'ann'), out=f'ann gets notifications about {I} now\n'); true('two', sorted(run('subscribers', I).stdout.split()) == ['ann', 'drew']); ok('not any more', run('unsubscribe', I, '-u', 'ann'), out=f'ann gets no more notifications about {I}\n'); true('one again', run('subscribers', I).stdout == 'drew\n'); ok('nobody', run('subscribers', D + '#2'), out=f'Nobody subscribed to {D}#2\n'); ok('no such user', run('subscribe', I, '-u', 'nobody-here'), 1, err='not found')

ok('no time', run('time', 'list', I), out=f'No time spent on {I} yet\n'); ok('add time', run('time', 'add', I, '1h30m'), out=f'Added 1h30m to {I}\n'); run('time', 'add', I, '45s'); r = run('time', 'list', I); l = r.stdout.split('\n'); true('times', len(l) == 4 and ' drew 1h30m, ' in l[0] and l[2] == '1h30m45s in all', r)
ok('delete time', run('time', 'delete', I, l[0].split(' ')[0]), out=None); true('one left', '45s in all' in run('time', 'list', I).stdout and '1h30m' not in run('time', 'list', I).stdout)
for x in ('90', 'h', '1x', '', '0h'): ok(f'bad time {x}', run('time', 'add', I, x), 1, err="isn't a length of time")
ok('start', run('time', 'start', I), out=f'The stopwatch of {I} is running\n'); ok('start again', run('time', 'start', I), 1, err='already exists'); r = run('time', 'running'); true('running', f'{I} One {K}' in r.stdout, r); ok('cancel', run('time', 'cancel', I), out=None); ok('none to stop', run('time', 'stop', I), 1, err='non existent')
run('time', 'start', I); time.sleep(1.2); ok('stop', run('time', 'stop', I), out=f'Stopped the stopwatch and added the time to {I}\n')

api('PATCH', f'/repos/{D}/issues/1', {'title': f'New {K}'}); api('PATCH', f'/repos/{D}/issues/1', {'assignees': ['ann']}); api('PATCH', f'/repos/{D}/issues/1', {'state': 'closed'}); api('PATCH', f'/repos/{D}/issues/1', {'state': 'open'}); api('POST', f'/repos/{D}/issues', {'title': f'Four {K}', 'body': 'see #1'}); time.sleep(0.5)
r = run('timeline', I); o = r.stdout
for x in ('drew commented: first', 'drew pinned it', 'drew locked it', 'drew set the due date', 'drew removed the due date', 'drew added the label bug', 'drew removed the label new', 'drew added time: 1 hour 30 minutes', f'changed the title from "One {K}" to "New {K}"', 'drew assigned ann', 'drew closed it', 'drew opened it again', f'drew mentioned it in {D}#4 Four {K}'): true(f'timeline: {x}', x in o, o)

for _ in range(40):
    if sum(x['repository']['full_name'] == D for x in api('GET', f'/repos/issues/search?q={K}&type=issues')) == 4: break   # it's fuzzy: it finds other runs' issues too
    time.sleep(0.25)
r = run('search', '--everywhere', str(K)); true('everywhere', r.returncode == 0 and r.stdout.count(D + '#') == 4 and f'{D}#2 Two {K} (drew)' in r.stdout, r); r = run('search', '-e', '-u', str(K)); true('nobody assigned', r.stdout.count(D + '#') == 3 and D + '#1 ' not in r.stdout, r)
r = run('search', '-r', D, '--unassigned', '--json'); true('unassigned in one', sorted(x['number'] for x in json.loads(r.stdout)) == [2, 3, 4], r); ok('everywhere and one', run('search', '-e', '-r', D), 2, err='cannot be used with'); ok('nothing found', run('search', '-e', 'nosuchthing' + str(K)), err='No issues')

B = lambda *a: sorted(x['number'] for x in json.loads(run('search', '-b', '--json', *a).stdout) if x['repository']['full_name'] == D); dep = lambda i, on: api('POST', f'/repos/{D}/issues/{i}/dependencies', {'owner': 'drew', 'repo': D[5:], 'index': on})
dep(1, 2); dep(2, 3); true('unblocked', B('-r', D) == [3, 4], B('-r', D)); api('PATCH', f'/repos/{D}/issues/3', {'state': 'closed'}); true('a closed one blocks nothing', B('-r', D) == [2, 4], B('-r', D)); soon = lambda: sorted(x['number'] for x in api('GET', f'/repos/issues/search?q={K}&type=issues') if x['repository']['full_name'] == D) == [1, 2, 4] or time.sleep(0.25); any(soon() for _ in range(40)); true('unblocked everywhere', B('-e', str(K)) == [2, 4], B('-e', str(K))); true('and unassigned', B('-r', D, '-u') == [2, 4])
api('PATCH', f'/repos/{D}/issues/3', {'state': 'open'}); api('PATCH', f'/repos/{D}', {'has_issues': True, 'internal_tracker': {'enable_time_tracker': True, 'allow_only_contributors_to_track_time': True, 'enable_issue_dependencies': False}}); true('dependencies turned off', B('-r', D) == [1, 2, 3, 4], B('-r', D)); ok('not a page of it', run('search', '-b', '-r', D, '-p', '2'), 2, err='cannot be used with')
[run('pin', f'{D}#{i}') for i in (1, 2, 3)]; ok('too many', run('pin', D + '#4'), 1, err='max number of pinned')
ok('not deleted', run('delete', D + '#3', say='n\n'), 1, out=None, err='Not deleted'); ok('nobody to ask', run('delete', D + '#3'), 1, out=None, err='Not deleted'); true('still there', issue(3)['number'] == 3)
ok('delete a comment', run('delete', I, '--comment', '0', '--yes'), out=f'Deleted comment 0 of {I}\n'); true('the other is left', comments() == ['second']); r = run('delete', D + '#3', say='y\n'); true('delete', r.returncode == 0 and r.stdout.endswith(f'Deleted {D}#3\n'), r)
r = run('timeline', D + '#3'); true('is gone', r.returncode == 1 and 'not found' in r.stderr, r)
# with fj the milestone is forgotten when there is no template
api('POST', f'/repos/{D}/milestones', {'title': 'Soon'}); r = run('create', 'With a milestone', '--body', 'x', '--milestone', 'Soon', '-r', D); x = api('GET', f'/repos/{D}/issues?limit=1')[0]; true('milestone', r.returncode == 0 and x['title'] == 'With a milestone' and x['milestone']['title'] == 'Soon', (r, x)); r = run('create', 'With none', '--body', 'x', '--milestone', 'Never', '-r', D); true('no such milestone', r.returncode == 1 and api('GET', f'/repos/{D}/issues?limit=1')[0]['title'] == 'With a milestone', r)
# more words and lines than a procedure of Gambit's takes arguments
long = 'A *few* words `and` more\n' * 9000 + '\nThe end'
api('POST', f'/repos/{D}/issues', {'title': 'Long', 'body': long}); x = api('GET', f'/repos/{D}/issues?limit=1&type=issues')[0]
r = run('view', f"{D}#{x['number']}"); true('a long one', r.returncode == 0 and 'The end' in r.stdout and r.stdout.count('few') == 9000, (r.returncode, r.stdout[-300:], r.stderr[-300:]))
def on_a_terminal(*a):
    ours, its = pty.openpty(); p = subprocess.Popen([OURS, 'issue', *a], cwd=home, stdin=its, stdout=its, stderr=its, env={'HOME': home, 'PATH': '/nothing', 'FJ_FALLBACK_HOST': H, 'TERM': 'xterm'}); os.close(its); seen = b''
    while True:
        try: part = os.read(ours, 65536)
        except OSError: break   # Linux says so when the program has ended
        if not part: break
        seen += part
    os.close(ours); return p.wait(60), seen
c, seen = on_a_terminal('view', f"{D}#{x['number']}")   # it's Markdown there
true('a long one on a terminal', c == 0 and b'The end' in seen and seen.count(b'few') == 9000, (c, seen[-300:]))
# what others wrote doesn't command the terminal; elsewhere it's as it was written
api('POST', f'/repos/{D}/issues', {'title': 'Bad \x1b]0;owned\x07title', 'body': 'A\tb\r\nc\x1b[2Jd\x9b2Je\rf\x7fg'}); x = api('GET', f'/repos/{D}/issues?limit=1&type=issues')[0]; i = f"{D}#{x['number']}"
c, seen = on_a_terminal('view', i); true('no commands to the terminal', c == 0 and b'owned' in seen and b'\x1b]' not in seen and b'\x07' not in seen and b'\x1b[2J' not in seen and b'\x9b' not in seen and b'\x7f' not in seen and b'e\rf' not in seen, (c, seen))
r = run('view', i, '--json'); true('as written elsewhere', json.loads(r.stdout)['title'] == x['title'] and json.loads(r.stdout)['body'] == x['body'], r.stdout[:300])
print(f'issues: {n - bad} of {n} right'); sys.exit(bool(bad))
