#!/usr/bin/env python3
"""headers.py OURS: what a server gets from us: our name, once, and no header twice."""
from where import KEYS
import sys, subprocess, threading, http.server, tempfile, os
got = []
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s): got.append(s.headers.items()); s.send_response(404); s.send_header('Content-Length', '0'); s.end_headers()
    def log_message(s, *a): pass
srv = http.server.ThreadingHTTPServer(('127.0.0.1', 3137), H); threading.Thread(target=srv.serve_forever, daemon=True).start()
env = {'HOME': tempfile.mkdtemp(), 'PATH': os.environ['PATH']}
subprocess.run([sys.argv[1], 'repo', 'view', 'x/y', '-H', 'http://127.0.0.1:3137'], env=env, capture_output=True, timeout=20)
version = subprocess.run([sys.argv[1], 'version', '-v'], env=env, capture_output=True, text=True).stdout
names = [k.lower() for k, _ in got[0]]; agent = dict(got[0]).get('User-Agent', '')
ok = len(names) == len(set(names)) and agent.startswith('fjerb/') and f'user agent: {agent}\n' in version
print('headers: right' if ok else f'headers: WRONG {got[0]}\n{version}'); sys.exit(not ok)
