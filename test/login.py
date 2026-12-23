#!/usr/bin/env python3
"""login.py FJ PORT: `fj auth login` against a private server, in a container of its own network name: registers fj as an application, then plays the browser: signs in, allows, comes back."""
import sys, os, json, subprocess, tempfile, urllib.request, base64, shutil, re
fj, port = sys.argv[1:3]; base = f'http://localhost:{port}'
home = tempfile.mkdtemp(prefix='fj-login-'); os.makedirs(home + '/bin'); os.makedirs(home + '/.config/forgejo-cli'); os.makedirs(home + '/.local/share')
def api(method, path, data=None, auth='Basic ' + base64.b64encode(b'drew:password1').decode()):
    r = urllib.request.Request(base + '/api/v1/' + path, json.dumps(data).encode() if data else None, {'Authorization': auth, 'Content-Type': 'application/json'}, method=method)
    return json.load(urllib.request.urlopen(r))
app = api('POST', 'user/applications/oauth2', {'name': 'fj', 'redirect_uris': ['http://127.0.0.1:26218/'], 'confidential_client': False})
open(home + '/.config/forgejo-cli/client_ids', 'w').write(f'localhost:{port} {app["client_id"]}\n')
open(home + '/browser.py', 'w').write(r'''
import sys, re, urllib.request, urllib.parse, http.cookiejar, html
url = sys.argv[1]; base = re.match(r'http://[^/]*', url).group(0)
o = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))
def form(text, action):
    for f in re.findall(r'<form.*?</form>', text, re.S):
        if action in f: return {n: html.unescape(v) for n, v in re.findall(r'<input[^>]*name="([^"]*)"[^>]*value="([^"]*)"', f)}
    return {}
page = o.open(base + '/user/login').read().decode()
o.open(base + '/user/login', urllib.parse.urlencode({**form(page, '/user/login'), 'user_name': 'drew', 'password': 'password1'}).encode()).read()
r = o.open(url); text = r.read().decode()
if '/login/oauth/grant' in text: r = o.open(base + '/login/oauth/grant', urllib.parse.urlencode({**form(text, '/login/oauth/grant'), 'granted': 'true'}).encode()); text = r.read().decode()
q = urllib.parse.parse_qs(urllib.parse.urlparse(url).query)
print('asked for:', sorted(q), q.get('scope'), q.get('response_type'), q.get('code_challenge_method'))
print('came back to', re.sub(r'(code|state)=[^&]*', r'\1=…', r.url), r.status, r.headers.get('Content-Type')); print(text)
''')
open(home + '/bin/xdg-open', 'w').write(f'#!/bin/sh\necho "$1" > {home}/url\nsleep 0.3; python3 {home}/browser.py "$1" > {home}/browser.out 2>&1 &\n'); os.chmod(home + '/bin/xdg-open', 0o755)
env = {'HOME': home, 'PATH': home + '/bin:' + os.environ['PATH'], 'LANG': 'C', 'FJ_FALLBACK_HOST': base}
def show(s): print(s.replace(home, 'HOME').replace(port, 'PORT'))
def run(*a):
    print('»', *a)
    try: r = subprocess.run([fj, *a], env=env, cwd=home, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=20); show(r.stdout + r.stderr + f'[{r.returncode}]')
    except subprocess.TimeoutExpired as e: show(f'TIMEOUT {e.stdout} {e.stderr}')
def keys():
    f = home + '/.local/share/forgejo-cli/keys.json'
    return json.load(open(f)) if os.path.exists(f) else None
run('auth', 'login'); 
if os.path.exists(home + '/browser.out'): show(open(home + '/browser.out').read())
k = keys(); show(re.sub(r'"(token|refresh_token|expires_at)": ("[^"]*"|\[[^\]]*\])', lambda m: f'"{m[1]}": {m[2][:1]}…', json.dumps(k, indent=1)))
run('auth', 'list'); run('whoami')
h = next(iter((k or {}).get('hosts', {}).values()), None)
if h and 'refresh_token' in h:   # a token that ran out is renewed
    import time; time.sleep(1.1); e = h['expires_at']; h['expires_at'] = [2020] + e[1:] if isinstance(e, list) else re.sub(r'^\D?\d{4}', '2020', e); json.dump(k, open(home + '/.local/share/forgejo-cli/keys.json', 'w'))
    print('expires', re.sub(r'\d+', 'N', json.dumps(e)))
    run('user', 'view'); x = next(iter(keys()['hosts'].values())); print('renewed:', x['refresh_token'] != h['refresh_token'], x['expires_at'][0] > 2020 if isinstance(x['expires_at'], list) else x['expires_at'][:4])
shutil.rmtree(home, ignore_errors=True)
