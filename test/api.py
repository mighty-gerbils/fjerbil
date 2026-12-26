#!/usr/bin/env python3
"""api.py OURS: `fjerb api` against a made-up server: what is sent, what comes out, pages, errors, and that no token goes to another host."""
from where import KEYS, on_tty
import sys, os, json, threading, subprocess, tempfile, http.server
A, B = 'http://127.0.0.1:3137', 'http://127.0.0.1:3136'; got = []; OURS = os.path.abspath(sys.argv[1])
odd = b'{"b":1.50, "a":[1,2],\n "t":"\xc3\xa9"}'; RAW = bytes(range(256))
class S(http.server.BaseHTTPRequestHandler):
    def any(s):
        body = s.rfile.read(int(s.headers.get('Content-Length', 0))); got.append((s.server.server_port, s.command, s.path, body.decode(), s.headers))
        path, _, q = s.path.partition('?'); q = dict(x.split('=') for x in q.split('&') if '=' in x); page = int(q.get('page', 1)); p = path.replace('/api/v1', ''); st, h, b = 200, {}, odd
        if p == '/raw': b = RAW
        elif p == '/none': st, b = 204, b''
        elif p == '/missing': st, b = 404, b'{"message":"no such thing"}'
        elif p == '/broken': st, b = 500, b'<html>'
        elif p == '/away': st, h, b = 302, {'Location': f'{B}/api/v1/there'}, b''
        elif p == '/away307': st, h, b = 307, {'Location': f'{B}/api/v1/there'}, b''
        elif p == '/near': st, h, b = 307, {'Location': '/api/v1/here?x=1'}, b''
        elif p == '/round': st, h, b = 301, {'Location': 'round'}, b''
        elif p == '/list': b = json.dumps(list(range(120))[(page - 1) * 50:page * 50]).encode(); h = {'X-Total-Count': '120'}
        elif p == '/uncounted': b = json.dumps(list(range(120))[(page - 1) * 50:page * 50]).encode()
        elif p == '/same': b = b'[1,2]'
        elif p == '/object': b = json.dumps({'total_count': 70, 'workflow_runs': list(range(70))[(page - 1) * 50:page * 50] or None}).encode()
        elif p == '/nothing': b = b'{"total_count":0,"workflow_runs":null}'
        elif p == '/fails2': st, b = (200, b'[1]') if page == 1 else (500, b'{"message":"oh"}')
        if p.startswith('/cut'):   # the connection breaks off: all, or a part, of what was promised
            s.protocol_version = 'HTTP/1.1'; s.send_response(200); s.send_header(*(('Transfer-Encoding', 'chunked') if 'chunks' in p else ('Content-Length', '9000'))); s.end_headers()
            s.wfile.write({'/cut': b'[1]', '/cut-chunks': b'64\r\n[1]', '/cut-chunks-between': b'3\r\n[1]\r\n'}[p]); s.close_connection = True; return
        if p == '/chunks': s.protocol_version = 'HTTP/1.1'; s.send_response(200); s.send_header('Transfer-Encoding', 'chunked'); s.end_headers(); s.wfile.write(b'3\r\n[1,\r\n2\r\n2]\r\n0\r\n\r\n'); return
        s.send_response(st); [s.send_header(*x) for x in h.items()]; s.send_header('Content-Length', str(len(b))); s.end_headers()
        if s.command != 'HEAD': s.wfile.write(b)
    do_GET = do_POST = do_PUT = do_PATCH = do_DELETE = do_HEAD = any
    def log_message(s, *a): pass
for port in (3137, 3136): threading.Thread(target=http.server.ThreadingHTTPServer(('127.0.0.1', port), S).serve_forever, daemon=True).start()
home = tempfile.mkdtemp(); os.makedirs(f'{home}/{KEYS}'); json.dump({'hosts': {'127.0.0.1:3137': {'type': 'Application', 'token': 'SECRET'}}}, open(f'{home}/{KEYS}/keys.json', 'w'))
def run(*args, inp=b'', lang=None):
    got.clear(); return subprocess.run([OURS, 'api', *args], cwd=home, input=inp, capture_output=True, timeout=20, env={'HOME': home, 'PATH': os.environ['PATH'], 'FJ_FALLBACK_HOST': A, **({'LANG': lang} if lang else {})})
n = bad = 0
def ok(what, x, r=None):
    global n, bad
    n += 1
    if not x: bad += 1; print('WRONG', what, r, [g[:4] for g in got])
def sent(i=0): return got[i][1:4]
r = run('/x'); ok('as it came', r.stdout == odd and not r.stderr and r.returncode == 0 and sent() == ('GET', '/api/v1/x', '') and got[0][4]['Authorization'] == 'token SECRET', r)
r = run('/chunks'); ok('chunks', r.stdout.split() == [b'[1,2]'] and r.returncode == 0, r)
for p in ('/cut', '/cut-chunks', '/cut-chunks-between'): r = run(p); ok(p, r.returncode == 1 and not r.stdout and b'error decoding response body' in r.stderr, r)
r = run('/raw'); ok('bytes', r.stdout == RAW, r)
for p in ('x', '/api/v1/x', f'{A}/api/v1/x', '/x#part'): r = run(p); ok(p, sent()[1] == '/api/v1/x', r)
for l in (None, 'C', 'en_US', 'en_US.UTF-8', 'de_DE.utf8'): r = run('/x?q=a b&z=é%20', lang=l); ok(f'encoded {l}', sent()[1] == '/api/v1/x?q=a%20b&z=%C3%A9%20', r)
r = run('/repos/{owner}/{repo}/x', '-r', 'me/it'); ok('names', sent()[1] == '/api/v1/repos/me/it/x', r)
r = run('/repos/{owner}/{repo}/x'); ok('no names', r.returncode == 1 and not got, r)
r = run('/x', '-f', 'a=1', '-f', 'b=x=y é', '-j', 'n=1', '-j', 'l=[1,"2"]', '-j', 'z=null', '-j', 'no=false'); ok('fields', sent()[:2] == ('POST', '/api/v1/x') and json.loads(sent()[2]) == {'a': '1', 'b': 'x=y é', 'n': 1, 'l': [1, '2'], 'z': None, 'no': False} and got[0][4]['Content-Type'] == 'application/json', r)
r = run('/x?c=3', '-X', 'get', '-f', 'a=1 2', '-j', 'n=1'); ok('query', sent() == ('GET', '/api/v1/x?c=3&a=1+2&n=1', ''), r)
r = run('/x', '-j', 'n=oops'); ok('bad json', r.returncode == 1 and not got, r)
r = run('/x', '--input', '-', inp=b'{"a": 1}'); ok('stdin', sent() == ('POST', '/api/v1/x', '{"a": 1}'), r)
open(f'{home}/é.json', 'w').write('{}'); r = run('/x', '--input', 'é.json'); ok('a file with a name', sent()[2] == '{}', r)
r = run('/none', '-X', 'DELETE'); ok('delete', sent()[0] == 'DELETE' and r.stdout == b'' and r.returncode == 0, r)
r = run('/x', '-X', 'PUT'); ok('empty put', sent() == ('PUT', '/api/v1/x', '') and got[0][4]['Content-Length'] == '0', r)
r = run('/x', '-X', 'HEAD', '-i'); ok('head', r.returncode == 0 and r.stdout.startswith(b'HTTP/1.1 200 OK\n') and r.stdout.endswith(b'\n\n'), r)
r = run('/x', '-i'); ok('headers', r.stdout.startswith(b'HTTP/1.1 200 OK\n') and r.stdout.endswith(b'\n\n' + odd), r)
r = run('/missing'); ok('404', r.returncode == 1 and r.stdout == b'{"message":"no such thing"}' and r.stderr == b'Error: 404 Not Found: no such thing\n', r)
r = run('/broken'); ok('500', r.returncode == 1 and r.stderr == b'Error: 500 Internal Server Error\n', r)
r = run('/away'); ok('no token for others', got[1][0] == 3136 and got[1][4]['Authorization'] is None and got[1][4]['User-Agent'].startswith('fjerb/') and r.stdout == odd, r)
r = run('/away307', '-f', 'a=1'); ok('nor with a body', got[1][:4] == (3136, 'POST', '/api/v1/there', '{"a": "1"}'.replace(' ', '')) and got[1][4]['Authorization'] is None, r)
r = run('/near', '-f', 'a=1'); ok('the same host', got[1][:4] == (3137, 'POST', '/api/v1/here?x=1', '{"a":"1"}') and got[1][4]['Authorization'] == 'token SECRET', r)
r = run('/away', '-f', 'a=1'); ok('302 of a POST', got[1][1:4] == ('GET', '/api/v1/there', '') and got[1][4]['Content-Type'] is None, r)
r = run('/round'); ok('round and round', r.returncode == 1 and b'too many redirects' in r.stderr and len(got) == 11, r)
r = run('/list', '--all'); ok('pages', json.loads(r.stdout) == list(range(120)) and len(got) == 3 and sent()[1] == '/api/v1/list?limit=50&page=1', r)
r = run('/uncounted?limit=50', '-a'); ok('no count', json.loads(r.stdout) == list(range(120)) and len(got) == 4, r)
r = run('/same', '-a'); ok('no pages', json.loads(r.stdout) == [1, 2] and len(got) == 2, r)
r = run('/object', '-a'); ok('in an object', json.loads(r.stdout) == {'total_count': 70, 'workflow_runs': list(range(70))}, r)
r = run('/nothing', '-a'); ok('nothing', r.returncode == 0 and json.loads(r.stdout)['total_count'] == 0, r)
r = run('/fails2', '-a'); ok('half', r.returncode == 1 and not r.stdout and b'500' in r.stderr, r)
r = run('/x', '-a', '-f', 'a=1', '-X', 'POST'); ok('all is for get', r.returncode == 1 and not got, r)
r = run(f'{B}/api/v1/x', '-H', A); ok('another host', r.returncode == 1 and not got, r)
r = run(f'{B}/api/v1/x'); ok('whole address', got[0][0] == 3136 and got[0][4]['Authorization'] is None, r)
r = run(f'{A}/user/settings'); ok('not the api', r.returncode == 1 and not got, r)
r = subprocess.run(on_tty([OURS, 'api', '/x']), cwd=home, capture_output=True, text=True, env={'HOME': home, 'PATH': os.environ['PATH'], 'FJ_FALLBACK_HOST': A, 'TERM': 'xterm'}); ok('terminal', '\n  "a": [' in r.stdout, r)
print(f'api: {n - bad} of {n} right'); sys.exit(bool(bad))
