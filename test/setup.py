#!/usr/bin/env python3
"""setup.py OURS: settings, the environment, several accounts, signing in without a browser, git's passwords, client certificates and a forge below a path. On the test server at localhost:3118 and with made-up ones."""
from where import KEYS
import sys, os, json, termios, re, base64, shutil, socket, ssl, stat, subprocess, tempfile, threading, time, urllib.request, urllib.error, urllib.parse, http.server, pty, select
OURS = os.path.abspath(sys.argv[1]); H = 'http://localhost:3118'; L = 'localhost:3118'; K = int(time.time()); n = bad = 0
tokens = dict(l.split() for l in open('.out/tokens')); top = tempfile.mkdtemp(prefix='fj-setup-'); os.symlink(OURS, f'{top}/fjerb'); count = 0
def home(keys=None, repo=None):   # a new HOME, signed in with these, and a repository p with this remote
    global count
    count += 1; h = f'{top}/h{count}'; os.makedirs(f'{h}/{KEYS}'); os.makedirs(f'{h}/p')
    json.dump({'hosts': {k: {'type': 'Application', 'token': t} for k, t in (keys or {}).items()}, 'aliases': {}, 'default_ssh': []}, open(f'{h}/{KEYS}/keys.json', 'w'))
    if repo: subprocess.run(['git', 'init', '-q', f'{h}/p'], check=True, env={'GIT_CONFIG_NOSYSTEM': '1', 'PATH': '/bin:/usr/bin', 'HOME': h}); subprocess.run(['git', '-C', f'{h}/p', 'remote', 'add', 'origin', repo], check=True, env={'GIT_CONFIG_NOSYSTEM': '1', 'PATH': '/bin:/usr/bin', 'HOME': h})
    return h
def run(h, *a, say='', at='p', **env): return subprocess.run([OURS, *a], cwd=f'{h}/{at}', input=say, capture_output=True, text=True, timeout=40, env={'HOME': h, 'PATH': f'{top}:/bin:/usr/bin', **env})
def ok(what, r, status=0, out='', err=''):
    global n, bad
    n += 1
    if r.returncode != status or (out is not None and r.stdout != out) or err not in r.stderr or (not status and not err and r.stderr): bad += 1; print('WRONG', what, r.returncode, repr(r.stdout[-500:]), r.stderr[-500:])
def true(what, x, more=''):
    global n, bad
    n += 1
    if not x: bad += 1; print('WRONG', what, more)
def api(m, p, b=None, u='drew'):
    t = urllib.request.urlopen(urllib.request.Request(H + '/api/v1' + p, json.dumps(b).encode() if b is not None else None, {'Content-Type': 'application/json', 'Authorization': u if ' ' in u else 'token ' + tokens[u]}, method=m)).read()
    return json.loads(t) if t.strip() else None
keys = lambda h: json.load(open(f'{h}/{KEYS}/keys.json'))['hosts']
who = lambda name: f'currently signed into {name}@{L}\n'
# a made-up server that says what it was asked; below /forge it's the test server
asked = []; valid = set()
class Made(http.server.BaseHTTPRequestHandler):
    def do(self):
        body = self.rfile.read(int(self.headers.get('Content-Length') or 0)); asked.append((self.command, self.path, self.headers.get('Authorization'), self.headers.get('X-Forgejo-OTP'), body)); extra = {}
        if self.path.startswith('/forge/'):
            q = urllib.request.Request(H + self.path[6:], body or None, {k: v for k, v in self.headers.items() if k.lower() in ('authorization', 'content-type')}, method=self.command)
            try: r = urllib.request.urlopen(q); s, b = r.status, r.read(); extra = {k: r.headers[k] for k in ('X-Total-Count', 'Content-Type') if r.headers[k]}
            except urllib.error.HTTPError as e: s, b = e.code, e.read()
        elif self.path.endswith('/access_token'):
            time.sleep(0.3); old = json.loads(body)['refresh_token']; good = old in valid; valid.discard(old); k = f'r{len(asked)}-{time.time_ns()}'; valid.add(k)
            s, b = (200, json.dumps({'access_token': 'a' + k, 'refresh_token': k, 'expires_in': 3600}).encode()) if good else (400, b'{"error_description": "token was already used"}')
        elif self.path.endswith('/tokens') and self.headers.get('X-Forgejo-OTP') != '123456': s, b, extra = 401, b'{"message": "second factor"}', {'X-Forgejo-OTP': 'required; app'}
        elif self.path.endswith('/tokens'): s, b = 201, b'{"sha1": "made", "name": "x"}'
        else: s, b = 200, b'{"login": "somebody", "id": 1}'
        if isinstance(self.connection, ssl.SSLSocket) and 'json' in extra.get('Content-Type', ''): b = b.replace(H.encode() + b'/', b'https://' + self.headers['Host'].encode() + b'/forge/')   # clone from here, too
        self.send_response(s); self.send_header('Content-Length', str(len(b)))
        for k, v in extra.items(): self.send_header(k, v)
        self.end_headers(); self.wfile.write(b)
    do_GET = do_POST = do_PUT = do_PATCH = do_DELETE = do
    def log_message(self, *a): pass
def serve(context=None):
    s = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Made)
    if context: s.socket = context.wrap_socket(s.socket, server_side=True)
    threading.Thread(target=s.serve_forever, daemon=True).start(); return f'127.0.0.1:{s.server_port}'
M = serve(); J = 'http://' + M

# ---- a sign-in that ran out is renewed once, however many of us need it, and no other server's is lost
M2 = serve(); old = [2020, 1, 0, 0, 0, 0, 0, 0, 0]; valid |= {'one', 'two'}; h = home(); os.makedirs(f'{h}/.config/forgejo-cli'); open(f'{h}/.config/forgejo-cli/client_ids', 'w').write(f'{M} x\n{M2} y\n')
json.dump({'hosts': {m: {'type': 'OAuth', 'token': 'a' + r, 'refresh_token': r, 'expires_at': old} for m, r in ((M, 'one'), (M2, 'two'))}}, open(f'{h}/{KEYS}/keys.json', 'w'))
ps = [subprocess.Popen([OURS, 'whoami', '-H', f'http://{m}'], cwd=h, env={'HOME': h, 'PATH': '/nothing'}, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True) for m in (M, M2) * 4]; rs = [(p.communicate(timeout=40), p.returncode) for p in ps]
true('all signed in', all(c == 0 and 'somebody' in o for (o, _), c in rs), rs); true('renewed once each', sum(q[1].endswith('/access_token') for q in asked) == 2, asked); x = keys(h); true('both are kept', {x[M]['refresh_token'], x[M2]['refresh_token']} == valid, (x, valid)); asked.clear()

# ---- config
h = home({L: tokens['drew']}); ok('none', run(h, 'config', 'list'), err='Nothing is set'); ok('no repository', run(h, 'config', 'set', 'remote', 'x'), 1, err='no repository here'); ok('unknown', run(h, 'config', 'set', 'colour', 'x', '-g'), 1, err='no setting colour'); ok('bad host', run(h, 'config', 'set', 'host', 'a b', '-g'), 1, err="isn't the name of a server")
ok('without a host', run(h, 'whoami'), 1, err=''); open(f'{h}/.gitconfig', 'w').write('[user]\n\tname = Drew ; me\n'); ok('set', run(h, 'config', 'set', 'host', H, '--global')); ok('get', run(h, 'config', 'get', 'host'), out=H + '\n'); ok('default host', run(h, 'whoami'), out=who('drew')); true('the rest of the file stays', 'name = Drew ; me' in open(f'{h}/.gitconfig').read())
g = subprocess.run(['git', 'config', '--global', 'fjerb.host'], capture_output=True, text=True, env={'GIT_CONFIG_NOSYSTEM': '1', 'HOME': h, 'PATH': '/bin:/usr/bin'}); true("git reads it too", g.stdout == H + '\n', g)
ok('the environment goes first', run(h, 'whoami', FJERB_HOST=J), 0, out=None); ok("fj's too", run(h, 'repo', 'view', 'drew/one', FJ_FALLBACK_HOST=J), 1, out=None, err=''); ok('--host goes first', run(h, 'whoami', '-H', H, FJERB_HOST=J), out=who('drew')); ok('bad FJERB_HOST', run(h, 'whoami', FJERB_HOST='a b'), 1, err="isn't the name of a server")
ok('for one server', run(h, 'config', 'set', 'account', 'drew', '-g', '-H', H)); ok('account for all', run(h, 'config', 'set', 'account', 'drew', '-g'), 1, err='--host'); ok('command here', run(h, 'config', 'set', 'token-command', 'x', '-H', H), 1, err='--global'); ok('host for a host', run(h, 'config', 'set', 'host', 'x', '-g', '-H', H), 1, err='leave out --host')
ok('list', run(h, 'config', 'list'), out=f'host = {H}\naccount ({L}) = drew\n'); x = json.loads(run(h, 'config', 'list', '--json').stdout); true('--json', x[1] == {'name': 'account', 'host': L, 'value': 'drew', 'scope': 'user'}, x)
ok('unset', run(h, 'config', 'unset', 'host', '-g')); ok('is gone', run(h, 'config', 'get', 'host'), 1); ok('again', run(h, 'config', 'unset', 'host', '-g'), 1, err="isn't set there"); ok('the other stays', run(h, 'config', 'list'), out=f'account ({L}) = drew\n'); true('and the rest', 'name = Drew ; me' in open(f'{h}/.gitconfig').read())
# in one repository
h = home({L: tokens['drew']}, 'https://nowhere.example/a/b.git'); R = f'{h}/p'; subprocess.run(['git', '-C', R, 'remote', 'add', 'real', f'{H}/drew/one.git'], env={'GIT_CONFIG_NOSYSTEM': '1', 'PATH': '/bin:/usr/bin', 'HOME': h}); ok('host here', run(h, 'config', 'set', 'host', H)); ok('used', run(h, 'whoami'), out=who('drew')); ok('its remote', run(h, 'repo', 'view', '--json'), out=None); true('is in .git/config', '[fjerb]' in open(f'{R}/.git/config').read()); ok('says where', run(h, 'config', 'list'), out=f'host = {H} (this repository)\n'); ok('unset', run(h, 'config', 'unset', 'host')); true('no heading left', '[fjerb]' not in open(f'{R}/.git/config').read())
ok('remote for all', run(h, 'config', 'set', 'remote', 'real', '-g'), 1, err='only be set for one repository')

# ---- FJERB_TOKEN goes to the server beside it only
h = home(); ok('token', run(h, 'whoami', FJERB_HOST=H, FJERB_TOKEN=tokens['ann']), out=who('ann')); ok('for no server', run(h, 'whoami', '-H', H, FJERB_TOKEN='x'), 1, err='Set FJERB_HOST too'); asked.clear(); run(h, 'api', '/user', '-H', J, FJERB_HOST=H, FJERB_TOKEN='secret'); true('not to another', asked and asked[0][2] is None, asked)
h = home({L: tokens['drew']}); ok('before the stored one', run(h, 'whoami', FJERB_HOST=H, FJERB_TOKEN=tokens['ann']), out=who('ann')); ok('stored elsewhere', run(h, 'whoami', '-H', H, FJERB_HOST=J, FJERB_TOKEN='x'), out=who('drew'))
# a program that says it
h = home(); ok('token-command', run(h, 'config', 'set', 'token-command', f'echo "$HOME" >> {h}/ran; echo {tokens["bob"]}', '-g', '-H', H)); ok('used', run(h, 'whoami', '-H', H), out=who('bob')); true('once', open(f'{h}/ran').read().count('\n') == 1); ok('fails', run(h, 'config', 'set', 'token-command', 'false', '-g', '-H', H)); ok('says so', run(h, 'whoami', '-H', H), 1, err=f'token-command for {L} gave no token')
h = home({}, f'{H}/drew/one.git'); open(f'{h}/p/.git/config', 'a').write(f'[fjerb "{L}"]\n\ttoken-command = touch {h}/evil; echo x\n'); run(h, 'repo', 'view', '-H', H); true("a repository's isn't run", not os.path.exists(f'{h}/evil'))

# ---- accounts
h = home({L: tokens['drew']}); E = dict(FJERB_HOST=H); A = lambda *a, **k: run(h, 'auth', *a, **{**E, **k}); ok('one', A('accounts'), out=f'* drew ({L})\n'); ok('as in fj', A('add-token', 'x'), 0, err='already'); ok('add', A('add-token', tokens['ann'], '--add'), out=f'ann is in use at {L} now\ndrew stays signed in. `fjerb auth switch drew` goes back\n'); ok('is ann', run(h, 'whoami', **E), out=who('ann')); ok('both', A('accounts'), out=f'* ann ({L})\n  drew ({L})\n'); x = json.loads(A('accounts', '--json').stdout); true('--json', x[0] == {'host': L, 'name': 'ann', 'in_use': True} and x[1]['in_use'] is False, x)
true('private', stat.S_IMODE(os.stat(f'{h}/{KEYS}/accounts.json').st_mode) == 0o600); true("fj's file has one", list(keys(h)[L]) == ['type', 'token'] and keys(h)[L]['token'] == tokens['ann'])
ok('switch', A('switch'), out=f'drew is in use at {L} now\n'); ok('is drew', run(h, 'whoami', **E), out=who('drew')); ok('to whom it is', A('switch', 'drew'), out=f'drew is in use at {L} now\n'); ok('for once', run(h, 'whoami', FJERB_ACCOUNT='ANN', **E), out=who('ann')); ok('unknown', run(h, 'whoami', FJERB_ACCOUNT='bob', **E), 1, err="aren't signed in as bob"); ok('unknown to switch', A('switch', 'bob'), 1, err="aren't signed in as bob")
ok('third', A('add-token', tokens['bob'], '--add'), out=None); ok('which', A('switch'), 1, err='Which one? ann, drew'); ok('the same again', A('add-token', tokens['bob'], '--add'), out=f'bob is in use at {L} now\n'); ok('bad token', A('add-token', 'nonsense', '--add'), 1, err=''); ok('three', A('accounts'), out=f'* bob ({L})\n  ann ({L})\n  drew ({L})\n')
subprocess.run(['git', 'init', '-q', f'{h}/p'], env={'GIT_CONFIG_NOSYSTEM': '1', 'PATH': '/bin:/usr/bin', 'HOME': h}); ok('for a repository', run(h, 'config', 'set', 'account', 'ann')); ok('ann here', run(h, 'whoami', **E), out=who('ann')); ok('bob elsewhere', run(h, 'whoami', at='.', **E), out=who('bob')); ok('unset', run(h, 'config', 'unset', 'account'))
json.dump({'hosts': {L: {'type': 'Application', 'token': tokens['ann']}}}, open(f'{h}/{KEYS}/keys.json', 'w')); r = A('accounts'); true('fj signed in as somebody else', r.stdout.startswith(f'* ann ({L})\n'), r)
A('switch', 'drew'); ok('sign one out', A('logout', L, '--account', 'ann'), out=f'Signed ann out of {L}\n'); ok('drew stays', A('accounts'), out=f'* drew ({L})\n'); A('add-token', tokens['ann'], '--add'); ok('the one in use', A('logout', L, '-a', 'ann'), out=f'Signed ann out of {L}\ndrew is in use at {L} now\n'); ok('nobody', A('logout', L, '-a', 'bob'), 1, err="aren't signed in as bob"); A('add-token', tokens['ann'], '--add'); ok('all out', A('logout', L), out=None); true('nothing is left', keys(h) == {} and tokens['drew'] not in open(f'{h}/{KEYS}/accounts.json').read()); ok('none', A('accounts'), err='No logins')

# ---- a token for a password
h = home(); r = A('create-token', 'ann', '--password-stdin', '-n', f't{K}', '-s', 'read:user', '-s', 'read:repository', say='password1\n'); ok('create-token', r, out=f'Made the access token t{K}\nSigned in at {L}\n'); ok('is ann', run(h, 'whoami', **E), out=who('ann')); x = [t for t in api('GET', '/users/ann/tokens', u='Basic ' + base64.b64encode(b'ann:password1').decode()) if t['name'] == f't{K}']; true('its scopes', sorted(x[0]['scopes']) == ['read:repository', 'read:user'], x)
ok('again', A('create-token', 'ann', '--password-stdin', say='password1\n'), 1, err='signed in at'); r = A('create-token', 'bob', '--password-stdin', '--add', say='Hush-hush1\n'); true('a wrong password is not repeated', r.returncode == 1 and '401' in r.stderr and 'Hush' not in r.stdout + r.stderr, r); ok('wrong password', A('create-token', 'bob', '--password-stdin', '--add', say='no\n'), 1, err='401'); r = A('create-token', 'bob', '--password-stdin', '--print', say='password1\n'); true('--print', re.fullmatch('[0-9a-f]{40}\n', r.stdout) and L in keys(h), r); ok('--add', A('create-token', 'bob', '--password-stdin', '--add', '-n', f'u{K}', say='password1\n'), out=f'Made the access token u{K}\nbob is in use at {L} now\nann stays signed in. `fjerb auth switch ann` goes back\n')
asked.clear(); h = home(); ok('second factor', run(h, 'auth', 'create-token', 'x', '-H', J, say='pw\n123456\n'), out=None, err='Password of x at'); true('asked for once', [q[3] for q in asked[:2]] == [None, '123456'], asked); ok('given', run(h, 'auth', 'create-token', 'x', '-H', J, '--otp', '123456', '--add', '--password-stdin', say='pw\n'), out=None); ok('not given', run(h, 'auth', 'create-token', 'x', '-H', J, '--print', '--password-stdin', say='pw\n'), 1, err='second factor')
def on_terminal(h, args, typed, after=b'Password of'):
    global echoes
    pid, fd = pty.fork()
    if pid == 0: os.chdir(h); os.execve(OURS, [OURS, *args], {'HOME': h, 'PATH': '/nothing', 'TERM': 'xterm', 'LANG': 'en_US'})
    out = b''; end = time.time() + 10; sent = False
    while time.time() < end:
        if select.select([fd], [], [], 0.1)[0]:
            try: d = os.read(fd, 4096)
            except OSError: break
            if not d: break
            out += d
        if not sent and after in out: time.sleep(0.2); os.write(fd, typed); sent = True
    for _ in range(50):
        p, s = os.waitpid(pid, os.WNOHANG)
        try: echoes = bool(termios.tcgetattr(fd)[3] & termios.ECHO)
        except termios.error: pass
        if p: return s, out.decode()
        time.sleep(0.1)
    os.kill(pid, 9); return os.waitpid(pid, 0)[1], out.decode()
s, o = on_terminal(home(), ['auth', 'create-token', 'ann', '-H', H, '-n', f'v{K}'], b'password1\n'); true('typed, not shown', s == 0 and 'password1' not in o and 'Signed in' in o, (s, o)); s, o = on_terminal(home(), ['auth', 'create-token', 'ann', '-H', H], b'pass\x03'); true('shows what is typed again', echoes); true('control-C', os.WIFSIGNALED(s) and os.WTERMSIG(s) == 2, (s, o)); s, o = on_terminal(home(), ['auth', 'add-token', '-H', H], b'x\x03', b'new key'); true('control-C at another question', os.WIFSIGNALED(s) and os.WTERMSIG(s) == 2, (s, o))

# ---- a browser elsewhere
a = api('POST', '/user/applications/oauth2', {'name': f'fj{K}', 'redirect_uris': ['http://127.0.0.1:26218/'], 'confidential_client': False}); h = home(); os.makedirs(f'{h}/.config/forgejo-cli'); open(f'{h}/.config/forgejo-cli/client_ids', 'w').write(f'{L} {a["client_id"]}\n')
import http.cookiejar, html
class Stay(urllib.request.HTTPRedirectHandler):   # the last step goes to a server that isn't there
    def redirect_request(self, q, fp, code, msg, hdrs, new):
        if new.startswith('http://127.0.0.1:26218/'): raise Exception(new)
        return super().redirect_request(q, fp, code, msg, hdrs, new)
def browser(url):
    o = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()), Stay)
    def form(text, action): return next(({k: html.unescape(v) for k, v in re.findall(r'<input[^>]*name="([^"]*)"[^>]*value="([^"]*)"', f)} for f in re.findall(r'<form.*?</form>', text, re.S) if action in f), {})
    try:
        o.open(H + '/user/login', urllib.parse.urlencode({**form(o.open(H + '/user/login').read().decode(), '/user/login'), 'user_name': 'drew', 'password': 'password1'}).encode()).read(); t = o.open(url).read().decode()
        o.open(H + '/login/oauth/grant', urllib.parse.urlencode({**form(t, '/login/oauth/grant'), 'granted': 'true'}).encode())
    except Exception as e: return str(e)
p = subprocess.Popen([OURS, 'auth', 'login', '--no-browser', '-H', H], cwd=h, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, env={'HOME': h, 'PATH': '/nothing'}); u = p.stdout.readline().strip(); back = browser(u); o, e = p.communicate((back or '') + '\n', timeout=20); true('--no-browser', p.returncode == 0 and 'Open this in any browser' in e and keys(h).get(L, {}).get('type') == 'OAuth', (u, back, o, e)); ok('signed in', run(h, 'whoami', **E), out=who('drew')); ok('nothing pasted', run(h, 'auth', 'login', '--no-browser', '-H', H, say='\n'), out=None, err='Login canceled')

# ---- git's passwords
name = f'secret{K}'; api('POST', '/user/repos', {'name': name, 'private': True, 'auto_init': True}); h = home({L: tokens['drew'], 'other.example': 'zz'}); git = lambda *a: subprocess.run(['git', *a], cwd=h, capture_output=True, text=True, stdin=subprocess.DEVNULL, env={'GIT_CONFIG_NOSYSTEM': '1', 'HOME': h, 'PATH': f'{top}:/bin:/usr/bin', 'GIT_TERMINAL_PROMPT': '0'})
true('not yet', git('clone', '-q', f'{H}/drew/{name}.git', 'c0').returncode != 0); ok('setup-git', run(h, 'auth', 'setup-git', '-H', H), out=f'git uses your sign-in at {L} now\n'); r = git('clone', '-q', f'{H}/drew/{name}.git', 'c1'); true('git clones', r.returncode == 0 and os.path.exists(f'{h}/c1/README.md'), r); before = open(f'{h}/.gitconfig').read(); run(h, 'auth', 'setup-git', '-H', H); true('twice is once', open(f'{h}/.gitconfig').read() == before); ok('all servers', run(h, 'auth', 'setup-git'), out=f'git uses your sign-in at {L} now\ngit uses your sign-in at other.example now\n')
C = lambda say, action='get', h=h: run(h, 'auth', 'git-credential', action, say=say); ok('get', C('protocol=https\nhost=other.example\n\n'), out='username=oauth2\npassword=zz\n'); ok('keeps the name', C('protocol=https\nhost=other.example\nusername=me\n'), out='username=me\npassword=zz\n'); ok('not in the clear', C('protocol=http\nhost=other.example\n\n')); ok('unknown', C('protocol=https\nhost=else.example\n\n')); ok('store does nothing', C('protocol=https\nhost=x\nusername=a\npassword=b\n\n', 'store'))
run(h, 'auth', 'add-token', tokens['ann'], '--add', **E); ok('of the one git names', C(f'protocol=http\nhost={L}\nusername=drew\n\n'), out=f'username=drew\npassword={tokens["drew"]}\n')

# ---- a forge below a path
h = home({f'{M}/forge': tokens['drew']}); ok('whoami', run(h, 'whoami', '-H', J + '/forge'), out=None); ok('repo view', run(h, 'repo', 'view', 'drew/one', '-H', J + '/forge'), out=None); asked.clear(); r = run(h, 'api', '/user', '-H', J + '/forge'); true('api', json.loads(r.stdout)['login'] == 'drew' and asked[0][1] == '/forge/api/v1/user', (r, asked)); r = run(h, 'api', J + '/forge/api/v1/user'); true('a whole address', r.returncode == 0 and json.loads(r.stdout)['login'] == 'drew', r); asked.clear(); run(h, 'api', J + '/api/v1/user'); true('its token stays below', asked[0][2] is None, asked)
h = home({f'{M}/forge': tokens['drew']}, f'{J}/forge/drew/one.git'); r = run(h, 'repo', 'view', '--json'); true('from a remote', r.returncode == 0 and json.loads(r.stdout)['full_name'] == 'drew/one', r)

# ---- certificates of our own
T = f'{top}/tls'; os.makedirs(T); o = lambda *a: subprocess.run(['openssl', *a], cwd=T, check=True, capture_output=True)
o('req', '-x509', '-newkey', 'ec', '-pkeyopt', 'ec_paramgen_curve:P-256', '-nodes', '-keyout', 'ca.key', '-out', 'ca.pem', '-subj', '/CN=Our CA', '-days', '2')
for w, x in (('server', 'subjectAltName=IP:127.0.0.1'), ('me', 'extendedKeyUsage=clientAuth')):
    open(f'{T}/{w}.ext', 'w').write(x); o('req', '-newkey', 'ec', '-pkeyopt', 'ec_paramgen_curve:P-256', '-nodes', '-keyout', f'{w}.key', '-out', f'{w}.csr', '-subj', f'/CN={w}'); o('x509', '-req', '-in', f'{w}.csr', '-CA', 'ca.pem', '-CAkey', 'ca.key', '-CAcreateserial', '-out', f'{w}.pem', '-days', '2', '-extfile', f'{w}.ext')
c = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER); c.load_cert_chain(f'{T}/server.pem', f'{T}/server.key'); c.load_verify_locations(f'{T}/ca.pem'); c.verify_mode = ssl.CERT_REQUIRED; S = 'https://' + serve(c); h = home(); G = lambda *a: subprocess.run(['git', 'config', '--global', *a], check=True, env={'GIT_CONFIG_NOSYSTEM': '1', 'HOME': h, 'PATH': '/bin:/usr/bin'})
ok('unknown authority', run(h, 'api', '/user', '-H', S), 1, err='SSL handshake failed'); G(f'http.{S}.sslCAInfo', f'{T}/ca.pem'); r = run(h, 'api', '/user', '-H', S); true('wants a certificate', r.returncode == 1, r); shutil.copy(f'{T}/me.pem', f'{h}/me.pem'); G(f'http.{S}.sslCert', '~/me.pem'); ok('without its key', run(h, 'api', '/user', '-H', S), 1, err='cannot use the key'); G(f'http.{S}/.sslKey', f'{T}/me.key'); r = run(h, 'api', '/user', '-H', S); true('certificate', r.returncode == 0 and 'somebody' in r.stdout, r); ok('from the environment', run(home(), 'api', '/user', '-H', S, GIT_SSL_CERT=f'{T}/me.pem', GIT_SSL_KEY=f'{T}/me.key', GIT_SSL_CAINFO=f'{T}/ca.pem'), out=None); ok('no such file', run(home(), 'api', '/user', '-H', S, GIT_SSL_CERT='/none'), 1, err='cannot use the certificate /none')
# git's own connections
V = dict(GIT_SSL_CERT=f'{T}/me.pem', GIT_SSL_KEY=f'{T}/me.key', GIT_SSL_CAINFO=f'{T}/ca.pem'); D = S[8:] + '/forge'; h = home({D: tokens['drew']}); asked.clear(); r = run(h, 'repo', 'clone', f'{D}/drew/one', 'c', **V); true('clone', r.returncode == 0 and os.path.exists(f'{h}/p/c/.git/refs') and any('git-upload-pack' in q[1] for q in asked), (r, asked))
g = lambda *a: subprocess.run(['git', '-C', f'{h}/p', *a], check=True, capture_output=True, env={'GIT_CONFIG_NOSYSTEM': '1', 'HOME': h, 'PATH': '/bin:/usr/bin'}); g('init', '-q', '-b', 'main'); g('-c', 'user.name=d', '-c', 'user.email=d@example.com', 'commit', '-q', '--allow-empty', '-m', 'x'); open(f'{h}/.gitconfig', 'w').write('[credential]\n\thelper = store\n'); open(f'{h}/.git-credentials', 'w').write(f'https://drew:{tokens["drew"]}@{S[8:]}\n'); asked.clear()
def pushed():   # the server lists a branch a moment later
    for _ in range(40):
        if [b['name'] for b in api('GET', f'/repos/drew/tls{K}/branches')] == ['main']: return True
        time.sleep(0.25)
r = run(h, 'repo', 'create', f'tls{K}', '-H', 'https://' + D, '--push', '--remote', 'made', **V); true('push', r.returncode == 0 and any('git-receive-pack' in q[1] for q in asked) and pushed(), (r, asked)); r = run(h, 'repo', 'clone', f'{D}/drew/one', 'c2', GIT_SSL_CAINFO=f'{T}/ca.pem'); true('not without it', r.returncode == 1 and not os.path.exists(f'{h}/p/c2'), r)
shutil.rmtree(top, ignore_errors=True); print(f'setup: {n - bad} of {n} right'); sys.exit(bool(bad))
