#!/usr/bin/env python3
"""less.py ARGUMENT…: stands in for gsc (GERBIL_GSC, set by compile.sh small) and leaves out of the program what it can't use.
It only does something when gxc gives gsc the whole program:
1. The program's Scheme. A top-level (bind-method! CLASS 'name PROCEDURE) keeps PROCEDURE and all that it uses, though nothing makes a CLASS
   or no one calls a method of that name. Such forms are taken out. So are definitions that nobody needs: gsc does that too, but it
   keeps the C of each c-lambda, and with it what that calls in OpenSSL. INSTEAD is a list of definitions that are replaced, because
   what they need is for cases that don't occur here.
2. Gambit's runtime (FJERBIL_GAMBIT, a folder made by gambit.sh). gsc compiles its modules again, each without the definitions
   that nothing in the program needs: first with what the program names, then with what those need, until nothing is added.
With FJERBIL_C, a folder, nothing is compiled by the C compiler: the C goes there, for other processors (compile.sh c)."""
import collections, concurrent.futures, os, re, shutil, subprocess, sys

GSC = os.environ.get('FJERBIL_GSC', 'gsc')
JOBS = int(os.environ.get('GERBIL_BUILD_CORES') or os.cpu_count())

def run(*command, **more):
    r = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, **more)
    if r.returncode: sys.exit(f'less.py: {" ".join(command)[:300]}\n{r.stdout[-5000:]}')
    return r.stdout

# ---- 1. The program's Scheme

TOKEN = re.compile(r'''\s+|;[^\n]*|(?P<open>\#?[ufs]?(?:8|16|32|64)?\()|(?P<close>\))|(?P<string>"(?:[^"\\]|\\.)*")|(?P<char>\#\\(?:x[0-9a-fA-F]+|[A-Za-z][A-Za-z0-9-]*|.))|(?P<quote>'|`|,@|,)|(?P<name>(?:[^\s()'"`,;|]|\|(?:[^|\\]|\\.)*\|)+)''', re.S)
BIND = {'bind-method!', 'bind-method!__%', 'bind-method!__0', '__bind-method!__%', '__bind-method!__0'}
CALLS = BIND | {'bind-specializer!', 'create-prototype', 'class-type-properties-put!'}

# Definitions that keep much for a case that doesn't occur. Each has to exist
def never(what): return f'(lambda _ (error "{what}, which this program was made without"))'
MD = 'std/text/markup/md/'
INSTEAD = {
    # a power of 2 by expt, the only one in the program: with it come logarithms, complex numbers and arc tangents
    'raw-table-size-hint->size': '(lambda (n) (if (and (fixnum? n) (fx> n 0)) (fx* (fxmax 2 (fxarithmetic-shift-left 1 (integer-length n))) 4) 16))',
    # Gerbil's additions to the readtable: nothing is read (gambit-less.py)
    '__read-sharp-template': '(lambda (re next start) #f)', '__read-sharp-bang': '(lambda (re next start) #f)',
    # faults in the source of a program, which nothing makes; the class stays, as other code names it
    'SyntaxError::display-exception': never('Syntax'),
    # to-string of any object, by way of all of std/format and std/serde. Only the network's addresses use to-string, and they have methods of their own
    'std/string/stringer#:t::std/string/stringer::Stringer::to-string': '(lambda (x) (let ((p (open-output-string))) (display x p) (get-output-string p)))',
    # bytes from a port of characters, or to a port: std/io reads memory, sockets and processes for us, and writes memory and sockets
    **{'std/io/bio/api#__open-' + x: never('This kind of port') for x in ('string-port-buffered-reader__%', 'output-port-buffered-writer__%')},
    # json.ss always gets tables with symbols for keys, and writes the JSON that is to be read by people itself
    **{'std/encoding/json/' + x: never('This form of JSON') for x in ('reader#__read-json-hash/string*', 'reader#__read-json-walist/string*', 'reader#__read-json-walist/symbol*', 'writer#__write-json-alist/pretty', 'writer#__write-json-vector/pretty', 'writer#__write-json-list/pretty')},
    # what Markdown has only in dialects that ui.ss doesn't ask for (commonmark strikethrough?: #t). Each is behind a test of the dialect
    **{MD + 'inline#' + x: "'#f" for x in ('MATH', 'WIKI-LINK', 'FOOTNOTE-REFERENCE')},
    **{MD + 'block#__' + x: never('A dialect of Markdown') for x in ('table', 'table-alignments', 'heading-attributes', 'container', 'container-open', 'container-close?', 'definition-list', 'term?', 'footnote', 'footnote-definition', 'front-matter')},
    **{x: never('A dialect of Markdown') for x in (MD + 'inline#__split-text', MD + 'inline#__wiki-link-at?', 'std/text/markup/base/document#__finalize-headings!', 'std/text/markup/base/document#__sectionize!')},
}

def forms(text):
    """Start, end and tokens of the top-level forms, those inside of (begin …) too"""
    at = depth = base = 0; start = None; tokens = []
    while at < len(text):
        m = TOKEN.match(text, at)
        if not m: sys.exit(f'less.py: what is {text[at:at + 60]!r}?')
        at = m.end(); kind = m.lastgroup
        if not kind: continue
        if start is None:
            if kind == 'close': depth -= 1; base -= 1; continue   # of a (begin
            start = m.start()
        tokens.append((kind, m[0])); depth += (kind == 'open') - (kind == 'close')
        if len(tokens) == 2 and tokens[0][0] == 'open' and tokens[1][1] == 'begin': base += 1; start = None; tokens = []
        elif depth == base and kind != 'quote': yield start, at, tokens; start = None; tokens = []
    if depth or base: sys.exit('less.py: a form without an end')

class Form:
    """names: all that it mentions. defines: its name. needs: what has to be in use for it to matter, or None when it always does"""
    def __init__(self, start, end, tokens, spaces):
        tokens = [(k, spaces.get(t, t)) for k, t in tokens]
        self.start, self.end = start, end
        self.names = {t for k, t in tokens if k == 'name'}; self.defines = None; self.needs = None; self.binds = None
        self.quoted = {tokens[i + 1][1] for i, t in enumerate(tokens[:-1]) if t[1] == "'"}
        words = [t for _, t in tokens]; kinds = [k for k, _ in tokens]
        head = words[1] if kinds[0] == 'open' and len(words) > 1 else ''
        if head in ('define', 'define-c-lambda'):
            self.defines = words[2] if kinds[2] == 'name' else words[3]; return
        calls = [i for i, w in enumerate(words) if w in CALLS]
        if head not in CALLS | {'##fast-call', 'let', 'let*'} or len(calls) != 1: return
        i = calls[0]; opens = i - 2 if words[i - 1] == '##fast-call' else i - 1; depth = 0
        for end in range(opens, len(words)):
            depth += (kinds[end] == 'open') - (kinds[end] == 'close')
            if not depth: break
        # the call is the last thing that the form does, and its class, procedure or interface is given by its name
        if kinds[opens] != 'open' or set(kinds[end + 1:]) - {'close'} or kinds[i + 1] != 'name': return
        if words[i] == 'bind-specializer!': self.needs = {''}   # the same method again, a little faster for one class: Gerbil does without
        elif words[i] in BIND:
            if words[i + 2] == "'": self.needs = {words[i + 1], words[i + 3]}; self.binds = words[i + 3:i + 5]
        elif words[i] == 'create-prototype': self.needs = set(words[i + 1:end])
        else: self.needs = {words[i + 1]}

def read(text):
    """The forms of a file. After (namespace ("a#" b)) b is a#b there"""
    spaces = {}; found = []
    for start, end, tokens in forms(text):
        words = [t for _, t in tokens]
        if words[1:3] == ['namespace', '(']: spaces.update((w, words[3].strip('"') + w) for w in words[4:-2])
        found.append(Form(start, end, tokens, spaces))
    return found

def dead(every):
    """Those of the forms that don't matter"""
    definitions = collections.defaultdict(list); waiting = []; todo = []; used = set()
    def use(form):
        for n in form.names - {form.defines}:
            if n not in used: used.add(n); todo.append(n)
    for form in sum(every, []):
        if form.defines: definitions[form.defines].append(form)
        elif form.needs: waiting.append(form)
        else: use(form)
    while True:
        while todo:
            for form in definitions.pop(todo.pop(), ()): use(form)   # what stays in definitions, nobody needs
        found = [f for f in waiting if f.needs <= used]
        if not found: return waiting + sum(definitions.values(), [])
        waiting = [f for f in waiting if not f.needs <= used]
        for form in found: use(form)

def shake_scheme(path):
    """The program at path, a list of (include "module"), as one file without the forms that don't matter"""
    parts = re.split(r'\(include "([^"]+)"\)', open(path, encoding='utf-8').read())   # even: Scheme, odd: a file
    texts = [open(p, encoding='utf-8').read() if i % 2 else p for i, p in enumerate(parts)]
    every = [read(t) for t in texts]
    def replace(values):   # definitions by others
        for i, fs in enumerate(every):
            for f in reversed(fs):
                if f.defines in values: texts[i] = f'{texts[i][:f.start]}(define {f.defines} {values.pop(f.defines)}){texts[i][f.end:]}'; fs = None
            if fs is None: every[i] = read(texts[i])
        if values: sys.exit(f'less.py: no {" ".join(values)}')
    replace(dict(INSTEAD))
    # A parser has all the methods of its interface, also those that no grammar here calls. A call says the name: (##unchecked-structure-ref parser '3 '#f 'many)
    out = set(map(id, dead(every))); live = [f for fs in every for f in fs if id(f) not in out]; called = set().union(*(f.quoted for f in live))
    replace({f.binds[1]: never('A parser') for f in live if f.binds and re.match('std/(text/parsec|monad)/interface::', f.binds[0]) and f.binds[0].split('::')[-1] not in called})
    out = set(map(id, dead(every))); result = []
    for text, fs in zip(texts, every):
        at = 0
        for f in fs:
            if id(f) in out: result.append(text[at:f.start]); at = f.end
        result.append(text[at:])
    # gxc lets gsc make the code 4.5 times as long by inlining. Without, fjerb is smaller, starts sooner and renders Markdown as fast
    result = ''.join(result).replace('(inlining-limit 350)', '(inlining-limit 0)')
    if '(inlining-limit 0)' not in result: sys.exit('less.py: gxc has another inlining-limit')
    with open(path, 'w', encoding='utf-8') as f: f.write(result)
    print(f'less.py: {len(out)} of {sum(map(len, every))} definitions and bindings left out')

# ---- 2. Gambit's runtime

MODULES = '_kernel _system _num _std _eval _module _io _nonstd _thread _repl'.split()   # in the order in which they start
def plain(name): return re.sub(r'_([0-9a-f]*)_', lambda m: chr(int(m[1], 16)) if m[1] else '_', name)   # ___G__23__23_car is ##car

def variables(c):
    """The global variables that gsc's C file defines, and the others that it names"""
    text = open(c, encoding='latin-1').read(); n = int(re.search(r'#define ___SUPCOUNT (\d+)', text)[1])
    names = [re.sub(r'\\(.)', r'\1', x) for x in re.findall(r'^___DEF_GLO\(\d+,"((?:[^"\\]|\\.)*)"\)', text, re.M)]
    return set(names[:n]), set(names[n:])

def shake_runtime(program, folder):
    """Compiles the runtime in folder for the C file program"""
    lib = folder + '/lib'
    make = open(lib + '/makefile.small').read()
    prelude = re.search(r'^PRELUDE_OPT = -prelude "(.*)"$', make, re.M)[1].replace('\\#', '#').replace('\\"', '"').replace('$(srcdirpfx)', '').replace('|enable-sharp-dot|', '|disable-sharp-dot|')
    defines = {m: set(open(f'{lib}/{m}.names').read().split('\n')) for m in MODULES} if os.path.exists(lib + '/_kernel.names') else {}
    def compile(m, keep=None):
        more = ''
        if keep is not None:
            with open(f'{lib}/{m}.keep', 'w') as f:
                f.write('(##declare (optimize-dead-definitions))\n')
                if keep: f.write('(##declare (not optimize-dead-definitions %s))\n' % ' '.join('|%s|' % re.sub(r'([\\|])', r'\\\1', k) for k in sorted(keep)))
            more = f'(##include "{m}.keep")'
        run(GSC, '-:~~bin=../bin,~~lib=.,~~include=../include', '-f', '-c', '-no-c-entries', '-o', m + '.c', '-prelude', prelude + more, m + '.scm', cwd=lib)
        return variables(f'{lib}/{m}.c')
    with concurrent.futures.ThreadPoolExecutor(JOBS) as pool:
        if not defines:   # gambit.sh, once
            for m, (d, _) in zip(MODULES, pool.map(compile, MODULES)): open(f'{lib}/{m}.names', 'w').write('\n'.join(sorted(d)))
            return
        # what is written in C names some, too
        everything = set().union(*defines.values()); unknown = variables(program)[1] - everything
        if unknown: sys.exit(f'less.py: the program uses {" ".join(sorted(unknown))}, which nothing defines')
        needed = {'##kernel-handlers', '##dynamic-env-bind'} | variables(program)[1]
        for m in MODULES: needed |= {plain(x) for x in re.findall(r'___(?:G|GLO|PRM)_(\w+)', open(f'{lib}/{m}.scm', encoding='latin-1').read())}
        done = {}
        while True:
            now = {m: needed & defines[m] for m in MODULES if done.get(m) != needed & defines[m]}
            if not now: break
            done.update(now)
            for _, names in pool.map(lambda m: compile(m, now[m]), now): needed |= names
    print('less.py: definitions kept of the runtime:', ', '.join(f'{m} {len(variables(f"{lib}/{m}.c")[0])} of {len(defines[m])}' for m in MODULES))
    run('make', '-f', 'makefile.small', f'-j{JOBS}', 'RC=:', *(x for m in MODULES for x in ('-o', m + '.c')), '_gambit.c' if os.environ.get('FJERBIL_C') else 'libgambit.a', cwd=lib)

def main(arguments):
    program = next((a for a in arguments if a.endswith('__exe.scm')), None)
    if '-link' not in arguments or not program: os.execvp(GSC, [GSC] + arguments)
    shake_scheme(program)
    c = program[:-4] + '.c'; linker = arguments[arguments.index('-o') + 1]
    options = [a for i, a in enumerate(arguments) if a not in ('-link', '-o', program) and arguments[i - 1] != '-o']
    run(GSC, '-c', '-o', c, *options, program)
    runtime = os.environ.get('FJERBIL_GAMBIT'); base = []
    if runtime:
        folder = os.path.dirname(os.path.dirname(os.path.abspath(program))) + '/gambit'; shutil.rmtree(folder, ignore_errors=True); shutil.copytree(runtime, folder)
        shake_runtime(c, folder); base = ['-l', folder + '/lib/_gambit']
        if os.environ.get('FJERBIL_C'): shutil.copytree(folder, os.environ['FJERBIL_C'] + '/gambit', ignore=shutil.ignore_patterns('gsc-boot', '*.keep', '*.names'))
        else: shutil.copyfile(folder + '/lib/libgambit.a', os.environ['FJERBIL_LIBGAMBIT'])
    run(GSC, '-link', '-o', linker, *base, c)

if __name__ == '__main__': main(sys.argv[1:])
