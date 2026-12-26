#!/usr/bin/env python3
"""play.py FJ PORT [--pty] [--lang L] SCENARIO…: runs the lines of each scenario with that fj against localhost:PORT and prints all it says.
A line is a command for fj, or:  $ shell   @ user (who is signed in; - for nobody)   < what the next fj reads   E what the editor makes of the file (from here on)   # nothing
{B} is the server's address, {P} its port. The folder, HOME and dates are the same for everyone."""
import faulthandler, sys, os, re, shlex, subprocess, json, tempfile, shutil, pty, select, time, concurrent.futures as cf, fcntl, termios, struct
faulthandler.dump_traceback_later(400, exit=True)   # says where it hangs
a = sys.argv[1:]; tty = '--pty' in a; lang = a[a.index('--lang') + 1] if '--lang' in a else 'en_US'
a = [x for i, x in enumerate(a) if x not in ('--pty', '--lang') and (i == 0 or a[i - 1] != '--lang')]
FJ, PORT, files = a[0], a[1], a[2:]
from where import KEYS
tokens = dict(l.split() for l in open('.out/tokens'))
# ours may not need git: it isn't there for it, only for the lines with $. The real fj asks `git credential` for passwords
nogit = tempfile.mkdtemp(prefix='fj-path-')
for d in reversed(os.environ['PATH'].split(':')):
    for n in os.listdir(d) if os.path.isdir(d) else []:
        if not n.startswith('git'):
            if os.path.lexists(f'{nogit}/{n}'): os.remove(f'{nogit}/{n}')
            os.symlink(f'{d}/{n}', f'{nogit}/{n}')
def clean(s, home):
    s = s.replace(home, 'HOME').replace(PORT, 'PORT').replace(str(int(PORT) + 10), 'SSHPORT').replace(FJ, 'fj')
    s = re.sub(r'\n+Location:\n    [^\n]*', '', s)
    s = re.sub(r'\b(?=[0-9a-f]*\d)[0-9a-f]{40}\b', 'SHA', s)
    s = re.sub(r'\b[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\b', 'UUID', s)
    s = re.sub(r'(x86_64|aarch64)-\w+-(linux-\w+|darwin|freebsd|openbsd|netbsd)', 'TARGET', s)
    s = re.sub(r'\d\d?:\d\d(:\d\d)?(\.\d+)?', 'TIME', s)
    return s
def on_pty(cmd, env, cwd, inp):
    pid, fd = pty.fork()
    if pid == 0:
        time.sleep(0.02)   # until the parent has set up the terminal
        fcntl.ioctl(0, termios.TIOCSWINSZ, struct.pack('HHHH', 40, 72, 0, 0))
        os.chdir(cwd); os.execvpe(cmd[0], cmd, env)
    m = termios.tcgetattr(fd); m[3] &= ~termios.ECHO; termios.tcsetattr(fd, termios.TCSANOW, m)
    os.write(fd, inp.encode() + b'\x04')   # and then the end of the input
    out = b''; end = time.time() + 15; code = None
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.05)
        if r:
            try: d = os.read(fd, 65536)
            except OSError: d = b''
            out += d
            if d: continue
        if code is None:
            p, st = os.waitpid(pid, os.WNOHANG)
            if p: code = st >> 8; continue   # once more, for what is left to read
        else: break
    if code is None: os.kill(pid, 9); os.waitpid(pid, 0); code = 'TIMEOUT'
    os.close(fd); return code, out.decode('utf8', 'replace').replace('\r\n', '\n')
def run(cmd, input=b'', **a):   # as subprocess.run, but after 60 seconds it stops what cmd started, too
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE, start_new_session=True, **a)
    try: out, err = p.communicate(input, 60)
    except subprocess.TimeoutExpired: os.killpg(p.pid, 9); p.communicate(); raise
    return p.returncode, out.decode('utf8', 'replace'), err.decode('utf8', 'replace')
# The real fj may start the editor before its text is in the file (main.rs: write_all and drop, without flush), so its editor waits a moment for that
WAIT = 'i=0; while [ ! -s "$1" ] && [ $i -lt 6 ]; do sleep 0.05; i=$((i+1)); done\n' if FJ == 'fj' else ''
def play(f):
    home = tempfile.mkdtemp(prefix='fj-'); work = home + '/w'; os.makedirs(work); os.makedirs(home + '/bin'); os.makedirs(home + f'/{KEYS}')
    open(home + '/bin/xdg-open', 'w').write('#!/bin/sh\necho "opened: $1" >> $HOME/opened\n'); os.chmod(home + '/bin/xdg-open', 0o755); shutil.copy(home + '/bin/xdg-open', home + '/bin/open')   # open: on a Mac
    open(home + '/bin/ed', 'w').write('#!/bin/sh\n' + WAIT + '(echo "editor saw .${1##*.}:"; cat "$1"; echo "<end>") >> $HOME/opened\nif [ -f $HOME/ed-sed ]; then sed -f $HOME/ed-sed "$1" > $HOME/ed-new; cat $HOME/ed-new > "$1"; rm $HOME/ed-sed $HOME/ed-new; elif [ -f $HOME/ed-text ]; then cat $HOME/ed-text > "$1"; fi\n'); os.chmod(home + '/bin/ed', 0o755)
    open(home + '/.gitconfig', 'w').write('[user]\nname=Drew\nemail=drew@example.com\n[init]\ndefaultBranch=main\n[advice]\ndetachedHead=false\n[credential]\nhelper=store\n')
    open(home + '/.git-credentials', 'w').write(''.join(f'http://{u}:{t}@localhost%3a{PORT}\n' for u, t in tokens.items()))
    env = {'HOME': home, 'PATH': home + '/bin:' + os.environ['PATH'], 'LANG': lang, 'TERM': 'xterm-256color', 'FJERB_HELP': 'fj', 'EDITOR': home + '/bin/ed', 'FJ_FALLBACK_HOST': f'http://localhost:{PORT}/', 'GIT_AUTHOR_DATE': '2025-03-04T05:06:07Z', 'GIT_COMMITTER_DATE': '2025-03-04T05:06:07Z', 'GIT_TERMINAL_PROMPT': '0', 'GIT_CONFIG_NOSYSTEM': '1', 'GIT_SSH_COMMAND': f'ssh -i {home}/.ssh/id_ed25519 -o UserKnownHostsFile={home}/.ssh/known_hosts'}
    fj_env = dict(env, PATH=home + '/bin:' + (os.environ['PATH'] if FJ == 'fj' else nogit))
    def sign(u): open(home + f'/{KEYS}/keys.json', 'w').write(json.dumps({'hosts': {f'localhost:{PORT}': {'type': 'Application', 'token': tokens[u]}} if u != '-' else {}, 'aliases': {}, 'default_ssh': []}))
    sign('drew'); out = []; inp = ''
    for line in open(f).read().split('\n'):
        if not line.strip() or line.startswith('#'): continue
        line = line.replace('{B}', f'http://localhost:{PORT}').replace('{P}', PORT).replace('{S}', str(int(PORT) + 10)).replace('{T}', os.path.abspath('test')); out.append('» ' + line)
        if line.startswith('$ '):
            try: code, o, e = run(['sh', '-c', line[2:].replace('sleep 1', 'sleep 4') if 'JOBS' in os.environ else line[2:]], cwd=work, env=env)
            except subprocess.TimeoutExpired: out.append('TIMEOUT'); print(f'stopped: {os.path.basename(f)}: {line}', file=sys.stderr); continue
            out.append(o + e + (f'[{code}]\n' if code else ''))
        elif line.startswith('@ '): sign(line[2:].strip())
        elif line.startswith('< '): inp = line[2:].replace('\\n', '\n') + '\n'
        elif line[:2].strip() == 'S': open(home + '/ed-sed', 'w').write(line[2:] + '\n')
        elif line.startswith('E '): open(home + '/ed-text', 'w').write(line[2:].replace('\\n', '\n'))
        else:
            if 'JOBS' in os.environ and ' activity' in line: time.sleep(4)   # feeds are late there
            cmd = [FJ] + shlex.split(line); t = time.time()
            if tty: code, text = on_pty(cmd, fj_env, work, inp); out.append(text)
            else:
                try: code, o, e = run(cmd, inp.encode(), cwd=work, env=fj_env)
                except subprocess.TimeoutExpired: out.append('TIMEOUT'); print(f'stopped: {os.path.basename(f)}: {line}', file=sys.stderr); continue
                out.append(o + (('--- err\n' + e) if e else ''))
            if time.time() - t > 3: print(f'slow: {time.time() - t:.1f} s: {line}', file=sys.stderr)
            if code: out.append(f'[{code}]')
            inp = ''
            if 'browse' in line or '--web' in line:   # the browser starts by itself, sometimes seconds later. On a Mac the real fj starts the system's own, and none of this comes
                end = time.time() + (5 if code == 0 and not (FJ == 'fj' and sys.platform == 'darwin') else 0.15)
                while time.time() < end and not (os.path.exists(home + '/opened') and 'opened: ' in open(home + '/opened').read()): time.sleep(0.02)
            if os.path.exists(home + '/opened'): out.append(open(home + '/opened').read()); os.remove(home + '/opened')
    r = clean('\n'.join(out) + '\n', home); shutil.rmtree(home, ignore_errors=True); return r
with cf.ThreadPoolExecutor(int(os.environ.get('JOBS', 8))) as ex:   # JOBS=1 for a slow machine: at the same time, a list may show what another scenario has made, or not yet, and the server is later with feeds and pushed branches
    for f, r in zip(files, ex.map(play, files)): print(f'===== {os.path.basename(f)}\n{r}', end='')
shutil.rmtree(nogit)
