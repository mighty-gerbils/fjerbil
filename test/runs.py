#!/usr/bin/env python3
"""runs.py OURS: `fjerb actions runs` and `artifacts` on the test server at localhost:3118, with a real runner (tools/runner.sh, started before)."""
from where import KEYS
import sys, os, json, base64, subprocess, tempfile, time, zipfile, re
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; home = tempfile.mkdtemp(); R = f'runs{int(time.time())}'; D = f'drew/{R}'
token = dict(l.split() for l in open('.out/tokens'))['drew']; os.makedirs(f'{home}/{KEYS}')
json.dump({'hosts': {'localhost:3118': {'type': 'Application', 'token': token}}}, open(f'{home}/{KEYS}/keys.json', 'w'))
ENV = {'HOME': home, 'PATH': os.environ['PATH'], 'FJ_FALLBACK_HOST': H}; n = bad = 0
def run(*a, cwd=home, env={}): return subprocess.run([OURS, *a], cwd=cwd, capture_output=True, text=True, timeout=60, env={**ENV, **env})
def runs(*a, **k): return run('actions', 'runs', *a, *([] if 'cwd' in k else ['-r', D]), **k)
def arts(*a): return run('actions', 'artifacts', *a, '-r', D)
def ok(what, x, r=None):
    global n, bad
    n += 1
    if not x: bad += 1; print('WRONG', what, r and (r.returncode, r.stdout[-900:], r.stderr[-500:]))
CI = """on: [push, workflow_dispatch]
jobs:
  good:
    runs-on: x
    steps:
      - name: Say hello
        run: |
          echo hello; echo "ünï"; echo "2026-01-01 is a date"
      - name: Artifact
        run: |
          a="Authorization: Bearer $ACTIONS_RUNTIME_TOKEN"; u="${ACTIONS_RUNTIME_URL%/}/_apis/pipelines/workflows/$GITHUB_RUN_ID/artifacts"
          c=$(curl -s -H "$a" -H 'Content-Type: application/json' -d '{"Type":"actions_storage","Name":"report"}' "$u?api-version=6.0-preview" | sed 's/.*"fileContainerResourceUrl":"\\([^"]*\\)".*/\\1/')
          curl -s -X PUT -H "$a" -H 'Content-Type: application/octet-stream' -H 'Content-Range: bytes 0-4/5' -H 'x-actions-results-md5: XUFAKrxLKna5cZ2REBfFkg==' --data-binary hello "$c?itemPath=report%2Fhello.txt"
          curl -s -X PATCH -H "$a" -H 'Content-Type: application/json' -d '{"Size":5}' "$u?api-version=6.0-preview&artifactName=report"
"""
BAD = """  bad:
    runs-on: x
    steps:
      - run: echo before; exit 3
"""
SLOW = """  slow:
    runs-on: x
    needs: good
    steps:
      - run: for i in $(seq 5); do echo "line $i"; sleep 1; done
"""
def git(*a): return subprocess.run(['git', *a], cwd=f'{home}/w', check=True, capture_output=True, text=True, env={'GIT_CONFIG_NOSYSTEM': '1', **ENV, 'GIT_AUTHOR_NAME': 'd', 'GIT_AUTHOR_EMAIL': 'd@example.com', 'GIT_COMMITTER_NAME': 'd', 'GIT_COMMITTER_EMAIL': 'd@example.com'}).stdout
def push(text, message, branch):
    os.makedirs(f'{home}/w/.forgejo/workflows', exist_ok=True); open(f'{home}/w/.forgejo/workflows/ci.yml', 'w').write(text); git('add', '.'); git('commit', '-qm', message); git('push', '-q', 'origin', f'HEAD:{branch}')
    for _ in range(50):   # until the server has made the run
        l = json.loads(runs('list', '--json').stdout)
        if l and l[0]['title'] == message: return
        time.sleep(0.1)
    sys.exit('no run came: is the runner there?')
run('repo', 'create', R); r = runs('list'); ok('none', r.stdout == '' and r.stderr == 'No runs\n' and r.returncode == 0, r)
r = runs('view'); ok('nothing to view', r.returncode == 1 and 'No runs' in r.stderr, r)
os.mkdir(f'{home}/w'); git('init', '-q', '-b', 'main'); git('remote', 'add', 'origin', H.replace('//', f'//drew:{token}@') + f'/{D}')
push(CI + SLOW, 'First run', 'main')
r = runs('logs', '1', '--job', 'slow'); ok('no log yet', r.returncode == 0 and 'slow has no log yet' in r.stderr and not r.stdout, r)
t = time.time(); r = runs('logs', '1', '-f'); ok('follow', r.returncode == 0 and r.stdout.count('== ') == 2 and [l for l in r.stdout.split('\n') if re.match(r'line \d$', l)] == [f'line {i}' for i in range(1, 6)] and 'ünï\n' in r.stdout and '2026-01-01 is a date\n' in r.stdout and not re.search(r'^\d{4}-\d\d-\d\dT', r.stdout, re.M), r)
whole = runs('logs', '1'); ok('followed the same as whole', whole.stdout == r.stdout, whole)
r = runs('logs', '1', '--job', 'good', '--time'); ok('time', '== ' not in r.stdout and re.search(r'^\d{4}-\d\d-\d\dT[\d:.]+Z hello$', r.stdout, re.M), r)
r = runs('view', '1'); ok('view', re.match(r'#1 success First run( \d+s)?\nci\.yml, push, main [0-9a-f]{10}, by drew\nStarted on .*\n\nsuccess good\nsuccess slow\n$', r.stdout), r)
r = runs('view', '1', '--steps'); ok('steps', '    success Say hello' in r.stdout, r)
r = runs('view', '1', '--json'); j = json.loads(r.stdout); ok('view json', j['index_in_repo'] == 1 and [x['name'] for x in j['jobs']] == ['good', 'slow'] and j['jobs'][0]['steps'][1]['name'] == 'Say hello', r)
git('checkout', '-qb', 'here'); push(CI + BAD, 'Goes wrong', 'there'); git('config', 'branch.here.remote', 'origin'); git('config', 'branch.here.merge', 'refs/heads/there')
r = runs('view', '--wait', cwd=f'{home}/w'); ok('wait, of the branch here', r.returncode == 1 and r.stdout.startswith('#2 failure Goes wrong') and re.search(r'^failure bad\n    success Set up job.*\n    failure echo before; exit 3', r.stdout, re.M) and 'Say hello' not in r.stdout, r)
r = runs('view', '2', '--wait', '--json'); ok('wait json', r.returncode == 1 and json.loads(r.stdout)['status'] == 'failure', r)
r = runs('logs', '2', '--failed'); ok('failed', 'before\n' in r.stdout and 'hello' not in r.stdout, r)
r = runs('logs', '1', '--failed'); ok('none failed', 'No job failed' in r.stderr and r.returncode == 0, r)
r = runs('logs', '2', '-f'); ok('follow what failed', r.returncode == 1 and 'before\n' in r.stdout, r)
r = runs('list'); ok('list', re.match(r'#2 failure Goes wrong \(ci\.yml, push, there [0-9a-f]{10}\).*\n#1 success First run \(ci\.yml, push, main ', r.stdout) and r.stderr == 'Page 1 of 1\n', r)
sha = git('rev-parse', 'HEAD').strip()
for a, want in ((['--status', 'success'], [1]), (['-b', 'there'], [2]), (['-w', 'ci.yml'], [2, 1]), (['-w', 'x.yml'], []), (['-e', 'push'], [2, 1]), (['-e', 'schedule'], []), (['-c', sha], [2]), (['-p', '2'], [])):
    r = runs('list', *a, '--json'); ok(f'list {a}', [x['index_in_repo'] for x in json.loads(r.stdout)] == want, r)
r = runs('list', '--status', 'odd'); ok('odd status', r.returncode == 2, r)
r = runs('view', '99'); ok('no run', r.returncode == 1 and 'There is no run number 99' in r.stderr, r)
r = runs('logs', '1', '-j', 'odd'); ok('no job', r.returncode == 1 and 'no job odd. It has: good, slow' in r.stderr, r)
r = arts('list'); ok('artifacts', r.stdout == '- report 5 B\n' * 2 or 'report' in r.stdout, r)
r = arts('list', '2', '--json'); ok('artifacts of a run', len(json.loads(r.stdout)) == 1 and json.loads(r.stdout)[0]['name'] == 'report', r)
r = arts('download', 'report'); ok('download', r.returncode == 0 and zipfile.ZipFile(f'{home}/report.zip').read('hello.txt') == b'hello', r)
r = arts('download', 'report'); ok('not over a file', r.returncode == 1 and 'exists already' in r.stderr, r)
r = arts('download', 'report', '-o', 'x.zip', '--run', '1'); ok('download elsewhere', r.returncode == 0 and zipfile.is_zipfile(f'{home}/x.zip'), r)
r = arts('delete', 'report', '--run', '1'); ok('delete an artifact', r.returncode == 0 and arts('list', '1').stdout == '' and 'report' in arts('list', '2').stdout, r)
r = arts('download', 'odd'); ok('no artifact', r.returncode == 1 and 'There is no artifact odd' in r.stderr, r)
r = runs('cancel', '2'); ok('finished already', 'finished already' in r.stdout and r.returncode == 0, r)
r = runs('rerun', '2', '--job', 'bad'); ok('rerun a job', r.stdout == 'Job bad of run 2 started again\n', r)
r = runs('view', '2', '--wait'); ok('and wait', r.returncode == 1, r)
r = runs('rerun', '2', '--failed'); ok('rerun what failed: one', r.stdout == 'Job bad of run 2 started again\n', r)
r = runs('rerun', '1', '--failed'); ok('nothing failed', r.returncode == 0 and r.stdout == '' and r.stderr == 'No job failed or was cancelled\n', r)
r = runs('rerun', '2', '--failed', '--job', 'bad'); ok('failed or a job', r.returncode == 2, r)
r = runs('rerun', '1'); ok('rerun', r.stdout == 'Run 1 started again\n', r); time.sleep(1)
r = runs('rerun', '1'); ok('rerun what runs', r.returncode == 1 and 'version 17' not in r.stderr, r)
r = runs('delete', '1'); ok('delete what runs', r.returncode == 1, r)
r = runs('cancel', '1'); ok('cancel', r.stdout == 'Run 1 cancelled\n', r)
r = runs('view', '1', '--wait'); ok('cancelled', r.returncode == 1 and r.stdout.startswith('#1 cancelled'), r)
d = lambda *a: run('actions', 'dispatch', *a, '-r', D); r = d('ci.yml', 'main', '--wait'); ok('dispatch and wait', r.returncode == 0 and r.stdout.startswith('#3 success ') and 'success good' in r.stdout, r)
r = d('ci.yml', 'there', '-w', '--json'); ok('a failed one, json', r.returncode == 1 and json.loads(r.stdout)['status'] == 'failure', r); r = d('none.yml', 'main', '-w'); ok('no such workflow', r.returncode == 1 and r.stdout == '', r)
# several that failed, and the first of them need the others: each runs again once, what they need first
MANY = """on: push
jobs:
  last: {runs-on: x, needs: [middle], if: always(), steps: [{run: exit 4}]}
  middle: {runs-on: x, needs: [one], steps: [{run: echo hi}]}
  good: {runs-on: x, steps: [{run: echo hi}]}
  one: {runs-on: x, steps: [{run: exit 3}]}
  two: {runs-on: x, steps: [{run: exit 3}]}
"""
push(MANY, 'Many go wrong', 'many'); many = lambda: {j['name']: (j['status'], j['attempt']) for j in json.loads(runs('view', *K, '--wait', '--json').stdout)['jobs']}; K = [str(json.loads(runs('list', '--json').stdout)[0]['index_in_repo'])]
was = many(); ok('they failed', was == {'last': ('failure', 1), 'middle': ('skipped', 1), 'good': ('success', 1), 'one': ('failure', 1), 'two': ('failure', 1)})
r = runs('rerun', *K, '--failed'); ok('rerun what failed', sorted(r.stdout.split('\n')[:-1]) == [f'Job {j} of run {K[0]} started again' for j in ('last', 'one', 'two')] and r.returncode == 0, r)
now = many(); ok('each once', now == {'last': ('failure', 2), 'middle': ('skipped', 2), 'good': ('success', 1), 'one': ('failure', 2), 'two': ('failure', 2)}); print(was, now) if bad else None
r = runs('delete', '1'); ok('delete', r.stdout == 'Run 1 deleted\n' and 'no run number 1' in runs('view', '1').stderr, r)
print(f'runs: {n - bad} of {n} right'); sys.exit(bool(bad))
