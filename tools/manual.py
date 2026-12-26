#!/usr/bin/env python3
"""manual.py [--check] FJERB: writes the command reference in doc/fjerb.1.md from the help of the program FJERB, and the man page doc/fjerb.1 from all of that file (with pandoc).
Commands and options that aren't in tools/fj-0.7.0.txt, those of fj, are marked as not in fj. It's an error when one of those is gone, or when something has no help.
--check: writes nothing, and fails when the manual isn't up to date. manual.py --names FJERB: prints the commands and options, one a line."""
import os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
os.chdir(os.path.dirname(os.path.abspath(__file__)) + '/..')
GLOBAL = {'--host', '--cwd', '--help'}   # described once, under OPTIONS
OWN = '*Not in fj.*'

def parse(text):
    """A help page: about, usage, and the entries of each section: (name, description)."""
    head, *rest = re.split(r'^(Usage: .*|\w[\w ]*:)\n', text, flags=re.M)
    page = {'about': ' '.join(head.split()), 'usage': '', 'Arguments': [], 'Options': [], 'Commands': []}
    for title, body in zip(rest[::2], rest[1::2]):
        if title.startswith('Usage: '): page['usage'] = title[7:].replace('\n', ' '); continue
        entries = page[title[:-1]]
        for line in body.split('\n'):
            m = re.match(r'^ {2,6}(?! )(\S.*)$', line)
            if m: name, _, about = m.group(1).partition('  '); entries.append([name.strip(), [about.strip()]])
            elif entries: entries[-1][1].append(line.strip())
    for k in ('Arguments', 'Options', 'Commands'): page[k] = [(n, '\n'.join(d).strip()) for n, d in page[k]]
    return page

def pages(fj):
    def one(path): return path, parse(subprocess.run([fj, *path, '--help'], capture_output=True, text=True, check=True, env={'PATH': os.environ['PATH'], 'HOME': '/'}).stdout)
    out, todo = {}, [()]
    with ThreadPoolExecutor(8) as ex:
        while todo:
            got = list(ex.map(one, todo)); out.update(got)
            todo = [(*p, c) for p, page in got for c, _ in page['Commands'] if c != 'help']
    return dict(sorted(out.items(), key=lambda x: order(out, x[0])))
def order(out, path): return [[c for c, _ in out[path[:i]]['Commands']].index(path[i]) for i in range(len(path))]
def key(name): return (re.search(r'--[\w-]+', name) or re.search(r'.*', name)).group()
def names(ps):
    for p, page in ps.items():
        yield ' '.join(p)
        for n, _ in page['Options'] + page['Arguments']: yield ' '.join([*p, key(n)])

def text(d):   # plain text of the help as Markdown: paragraphs and lists stay, the rest is as written
    out = []
    for line in d.split('\n'):
        item = line.startswith('- ')
        line = ''.join(x if x.startswith('`') else re.sub(r'([\\*<>]|\[(?=[^\]]*\][\[(])|\b_|_\b(?<!\w_(?=\w)))', r'\\\1', x) for x in re.split(r'(`[^`]*`)', line))
        if item and out and out[-1] and not out[-1].startswith('- '): out.append('')
        if not line: out.append('')
        elif out and out[-1] and not item: out[-1] += ' ' + line
        else: out.append(line)
    return '\n'.join(out).strip()
def definition(term, d): return f'`{term}`\n:   ' + text(d).replace('\n', '\n    ').replace('\n    \n', '\n\n')

COMMON = {'--remote': 'The local git remote that points to the repo to operate on', '--repo': 'The repo to operate on'}
def reference(ps, fj):
    out, blank = [], []
    for p, page in ps.items():
        if not p: continue
        name = ' '.join(p); new = name not in fj; out.append(f'{"##" if len(p) == 1 else "###"} {name}')
        if not page['about']: blank.append(name)
        about = text(page['about'])
        out.append((f'{OWN} ' if new else '') + about + ('' if about.endswith(('.', '!')) else '.'))
        out.append(f'`{page["usage"]}`')
        if page['Commands'] and len(p) > 1 or page['Commands'] and page['Arguments']: out.append('Commands: ' + ', '.join(f'`{c}`' for c, _ in page['Commands']) + '.')
        also, json = [], False
        for n, d in page['Arguments'] + page['Options']:
            k = key(n)
            if k in GLOBAL: continue
            if not d or d.startswith('help-'): blank.append(f'{name} {k}')
            if k == '--json': json = True; continue
            if d == COMMON.get(k): also.append(f'`{n}`'); continue
            out.append(definition(n, (d + ('' if new or f'{name} {k}' in fj else '\n\nNot in fj.'))))
        if also: out.append(f'Also {" and ".join(also)}: see [Which repository](#which-repository).')
        if json: out.append('Also `--json`, not in fj: see [Scripts and JSON](#scripts-and-json).')
    return '\n\n'.join(out), blank

PAGE, MAN = 'doc/fjerb.1.md', 'doc/fjerb.1'
def main(args):
    check = '--check' in args; ps = pages(args[-1])
    if '--names' in args: print('\n'.join(sorted(names(ps))).strip()); return
    fj = set(open('tools/fj-0.7.0.txt').read().split('\n')); have = set(names(ps))
    gone = sorted(x for x in fj if x and x not in have); body, blank = reference(ps, fj)
    if gone: sys.exit('fj has these, and we no longer do:\n' + '\n'.join(gone))
    if blank: sys.exit('no help for:\n' + '\n'.join(blank))
    old = open(PAGE).read()
    new = re.sub(r'(<!-- commands[^\n]*-->\n).*?(<!-- end -->)', lambda m: f'{m[1]}\n{body}\n\n{m[2]}', old, flags=re.S)
    if '--check-page' in args: sys.exit(0 if new == old else f'{PAGE} is out of date: run tools/manual.py {args[-1]}')   # without pandoc
    version = subprocess.run([args[-1], 'version'], capture_output=True, text=True, check=True).stdout.strip()
    man = subprocess.run(['pandoc', '-f', 'markdown-smart', '-t', 'man', '-s', '--shift-heading-level-by=-1', '-M', 'title=FJERB', '-M', 'section=1', '-M', 'header=Forgejo from the command line', '-M', f'footer={version}'], input=re.sub(r'^# fjerb\n', '', new), capture_output=True, text=True, check=True).stdout
    man = re.sub(r'^\.\\" Automatically generated.*\n', '.\\\\" Made from fjerb.1.md by tools/manual.py\n', man, flags=re.M)
    man = re.sub(r'^\.RS\n(?=[^.])', '.RS\n.PP\n', man, flags=re.M)   # an empty line between the paragraphs of an option
    if check: sys.exit(0 if new == old and man == open(MAN).read() else f'{PAGE} or {MAN} is out of date: run tools/manual.py {args[-1]}')
    open(PAGE, 'w').write(new); open(MAN, 'w').write(man); print(f'{len(ps) - 1} commands')
if __name__ == '__main__': main(sys.argv[1:])
