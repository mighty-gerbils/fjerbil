#!/usr/bin/env python3
"""tasks.py OURS: `fj actions tasks` of the real fj and ours on made-up answers (a server here plays the forge), in English, German and Chinese, with and without a terminal."""
import sys, os, json, threading, subprocess, tempfile, http.server, datetime as D
now = D.datetime.now(D.timezone.utc).replace(microsecond=0)
def at(**k): return (now - D.timedelta(**k)).isoformat().replace('+00:00', 'Z')
def task(i, status, created, started, updated, **k):
    return {'id': i, 'name': k.get('name', 'build'), 'head_branch': 'main', 'head_sha': 'a1b2c3d4e5f60718293a4b5c6d7e8f9001122334', 'run_number': i, 'event': 'push', 'display_title': k.get('title', f'Commit {i}'), 'status': status, 'workflow_id': 'ci.yml', 'url': 'http://localhost/x/y/actions/runs/1', 'created_at': created, 'run_started_at': started, 'updated_at': updated}
tasks = [task(i, s, at(days=9 * i, hours=i), at(days=9 * i, hours=i, seconds=-3), at(days=9 * i, hours=i, seconds=-3 - 47 * i ** 4)) for i, s in enumerate(['success', 'failure', 'running', 'waiting', 'cancelled', 'skipped', 'blocked', 'unknown'], 1)]
tasks += [task(20, 'running', at(seconds=50), at(seconds=45), at(seconds=2)), task(21, 'success', at(hours=3), at(hours=3), at(hours=1, minutes=30), name='A job with a long name that goes on', title='Ünï *title* that is rather long and may have to be wrapped or cut somewhere'), task(22, 'waiting', at(minutes=1), '1970-01-01T00:00:00Z', at(minutes=1))]
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        b = json.dumps({'workflow_runs': [] if '/empty/' in s.path else tasks, 'total_count': 0 if '/empty/' in s.path else 45}).encode()
        s.send_response(200); s.send_header('Content-Type', 'application/json'); s.send_header('X-Total-Count', '45'); s.send_header('Content-Length', str(len(b))); s.end_headers(); s.wfile.write(b)
    def log_message(s, *a): pass
srv = http.server.ThreadingHTTPServer(('127.0.0.1', 3137), H); threading.Thread(target=srv.serve_forever, daemon=True).start()
def run(fj, args, lang, tty, tz):
    env = {'HOME': tempfile.gettempdir(), 'PATH': os.environ['PATH'], 'LANG': lang, 'TERM': 'xterm-256color', 'FJ_FALLBACK_HOST': 'http://127.0.0.1:3137', 'TZ': tz}
    cmd = [fj, *args]
    if tty: cmd = ['script', '-qec', ' '.join(cmd), '/dev/null']
    r = subprocess.run(cmd, env=env, cwd=tempfile.gettempdir(), stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=20); return r.stdout + r.stderr + f'[{r.returncode}]'
bad = n = 0
for args in (['actions', 'tasks', '-r', 'x/y'], ['actions', 'tasks', '-r', 'x/y', '--page', '2'], ['actions', 'tasks', '-r', 'x/empty']):
    for lang, tty, tz in (('C', 0, 'UTC'), ('C', 1, 'UTC'), ('de', 1, 'UTC'), ('zh', 1, 'UTC'), ('C', 1, 'America/Vancouver')):
        a, b = run('fj', args, lang, tty, tz), run(sys.argv[1], args, lang, tty, tz); n += 1
        if a != b: bad += 1; print('DIFFERENT', args, lang, tty, tz); print(a[:2500]); print('--- ours'); print(b[:2500])
        elif '-v' in sys.argv: print(a)
print(f'{n - bad} of {n} the same')
