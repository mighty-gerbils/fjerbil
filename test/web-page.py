#!/usr/bin/env python3
"""web-page.py OURS: `fj release asset download` when the server (a made-up one) sends the file, or a page instead of it. What is saved and said is the real fj's, and ours warns when it should."""
import sys, os, json, threading, subprocess, tempfile, http.server
P = b'<!doctype html><title>Making sure you are not a bot!</title>'; HTML = 'text/html; charset=utf-8'
# name: size and type that the API gives, what is sent and as what, whether to warn
files = {'prog': (4000, 'attachment', P, HTML, True), 'fine': (4, 'attachment', b'fine', 'application/octet-stream', False),
         'page.html': (len(P), 'attachment', P, HTML, False), 'bad.html': (9, 'attachment', P, HTML, True), 'notes.txt': (9, 'attachment', b'cut', 'text/plain', False),
         'away': (0, 'external', P, HTML, True), 'away.html': (0, 'external', P, HTML, False), 'away.zip': (0, 'external', b'PK', 'application/zip', False)}
B = 'http://127.0.0.1:3137'; names = list(files)
def asset(i): n = names[i]; return {'id': i + 1, 'name': n, 'size': files[n][0], 'type': files[n][1], 'uuid': f'00000000-0000-4000-8000-00000000000{i}', 'download_count': 0, 'created_at': '2026-01-01T00:00:00Z', 'browser_download_url': f'{B}/x/y/releases/download/v1/{n}'}
user = {'id': 1, 'login': 'x'}
release = {'id': 1, 'name': 'v1', 'tag_name': 'v1', 'target_commitish': 'main', 'body': '', 'draft': False, 'prerelease': False, 'created_at': '2026-01-01T00:00:00Z', 'published_at': '2026-01-01T00:00:00Z', 'author': user, 'assets': [asset(i) for i in range(len(names))]}
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        p = s.path.split('?')[0]; t = 'application/json'
        if p.startswith('/attachments/'): f = files[names[int(p[-1])]]; b, t = f[2], f[3]
        elif '/assets/' in p: b = json.dumps(asset(int(p.split('/')[-1]) - 1)).encode()
        else: b = json.dumps([release]).encode()
        s.send_response(200); s.send_header('Content-Type', t); s.send_header('X-Total-Count', '1'); s.send_header('Content-Length', str(len(b))); s.end_headers(); s.wfile.write(b)
    def log_message(s, *a): pass
srv = http.server.ThreadingHTTPServer(('127.0.0.1', 3137), H); threading.Thread(target=srv.serve_forever, daemon=True).start()
def run(fj, name, lang, tty):   # its status, what it saved, said, and warned (a terminal has both together)
    d = tempfile.mkdtemp(); cmd = [fj, 'release', 'asset', 'download', 'v1', name, '-r', 'x/y']
    if tty: cmd = ['script', '-qec', ' '.join(cmd), '/dev/null']
    r = subprocess.run(cmd, cwd=d, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=20,
                       env={'HOME': d, 'PATH': os.environ['PATH'], 'LANG': lang, 'TERM': 'xterm-256color', 'FJ_FALLBACK_HOST': B})
    try: saved = open(f'{d}/{name}', 'rb').read()
    except OSError: saved = None
    return (r.returncode, saved), r.stdout, r.stderr
n = bad = 0
for lang, tty, word in (('C', 0, 'Warning: '), ('C', 1, 'Warning: '), ('de', 1, 'Warnung: '), ('zh', 1, '警告')):   # other languages only on a terminal
    for name, (_, _, sent, _, warn) in files.items():
        (a, out, _), (b, ours, err) = run('fj', name, lang, tty), run(sys.argv[1], name, lang, tty); n += 1
        if tty: ours, err = ours[:len(out)], ours[len(out):]
        right = err.startswith(word) and name in err and err.split()[-1] == f'{B}/x/y/releases/download/v1/{name}' if warn else err == ''
        if a != b or out != ours or b[1] != sent or not right: bad += 1; print('WRONG', lang, tty, name, a, b, repr(out), repr(ours), repr(err))
        elif '-v' in sys.argv and warn: print(err, end='')
print(f'{n - bad} of {n} right')
