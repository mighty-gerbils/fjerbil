#!/usr/bin/env python3
"""gambit-less.py LIB: changes Gambit's runtime in the folder LIB (gambit.sh does this) for programs that never evaluate, load or debug Scheme:
no interpreter, no REPL, no `read` of data from text (`read` of a port of connections or folders is another). A definition that nothing uses is left out later, by less.py; here is what would use them.
An error that no one catches is still written to standard error, and ends the program with 70."""
import re, sys

def forms(text):   # from a line that starts with ( or ; to the next one
    form = []
    for line in text.split('\n'):
        if line[:1] in ('(', ';'): yield form; form = []
        form.append(line)
    yield form

def change(module, without=(), instead={}):
    path = f'{sys.argv[1]}/{module}.scm'; out = []; found = set()
    for form in forms(open(path).read()):
        first = form[0] + '\n' if form else ''
        known = next((k for k in (*without, *instead) if first.startswith(k)), None)
        if known: found.add(known); out += [instead[known]] if known in instead else []
        # macros for the interpreter; the compiler has its own
        elif not first.startswith(('(define-runtime-syntax', '(define-runtime-macro')): out += form
    if len(found) < len(without) + len(instead): sys.exit(f'gambit-less.py: {module} has changed: {({*without, *instead} - found)}')
    open(path, 'w').write('\n'.join(out))

def nothing(*heads): return {h: h + ' #f)' for h in heads}

change('_module', without=['(##get-module-set!'])
change('_nonstd', without=['(##add-gc-interrupt-job! ##display-gc-report)'])
change('_eval', instead={
    '(define (##load\n': '(define-prim (##load path . rest) (error "this program cannot load code" path))',
    '(define (load path-or-settings)': '(define (load path) (##load path))'})
change('_repl', without=['(##current-stepper (macro-make-stepper', '(##startup-repl-server)', '(if (##fx= (macro-debug-settings-error (##set-debug-settings! 0 0))'], instead={
    '(define-prim (##repl-exception-handler-hook exc': '''(define-prim (##repl-exception-handler-hook exc other-handler)
  (##declare (not interrupts-enabled))
  (if (##eq? (macro-current-thread) (macro-primordial-thread))
      (##continuation-capture
       (lambda (cont)
         (##display-exception-in-context exc cont ##stderr-port)
         (##exit-with-exception exc)))
      (other-handler exc)))''',
    '(define-prim (##default-user-interrupt-handler)': '(define-prim (##default-user-interrupt-handler) (##exit-abruptly))',
    '(define ##default-hidden-continuation-parent?': '''(define ##default-hidden-continuation-parent?
  (lambda (parent)
    (or (##eq? parent ##dynamic-wind)
        (##eq? parent ##dynamic-env-bind)
        (##eq? parent ##kernel-handlers)
        (##eq? parent ##load-vm))))''',
    '(define-prim (##display-continuation-env cont port indent detail-level)': '(define-prim (##display-continuation-env cont port indent detail-level) #f)',
    '(define-prim (##highlight-source\n': '(define-prim (##highlight-source locat . rest) #f)',
    '(define (##default-thread-make-repl-channel thread)': '(define-prim (##default-thread-make-repl-channel thread) #f)',
    '(define-prim (##decomp $code)': '(define-prim (##decomp $code) $code)',
    # nothing is interpreted, and no source is there to show
    **nothing('(define-prim (##interp-procedure? x)', '(define-prim (##interp-continuation? cont)', '(define-prim (##interp-subproblem-continuation? cont)', '(define-prim (##interp-internal-continuation? cont)',
              '(define-prim (##step-handler-continuation? cont)', '(define-prim (##pinpoint-locat locat)', '(define-prim (##highlight-source-setup locat)')})
# What the readtable, which `write` needs too, names for `read`. `write` compares ##read-list with the others
change('_io', instead={
    '(define (##read-datum-or-eof re)': '(define (##read-datum-or-eof re) (error "this program cannot read Scheme"))',
    **nothing(*(f'(define (##read-{x} re c)' for x in 'dot escaped-string illegal list none number/keyword/symbol other quotation single-line-comment six vector-or-list whitespace sharp'.split()),
              *(f'(define (##read-sharp-{x} re next start-pos)' for x in 'ampersand bang char colon comment digit keyword/symbol other quotation semicolon vector'.split()), '(define-prim (##read-sharp-less re next start-pos)')})
# One generator of random numbers, seeded by the clock as Gerbil does with Gambit's, which are 24 KB. Not for secrets, as those weren't
change('gambit/random/random', instead={
    '(define random-integer\n': '''(define ##random-state #f)
(define-prim (random-integer range)
  (define (next!)
    (set! ##random-state (##modulo (##+ (##* (or ##random-state (##inexact->exact (##floor (##* 1e6 (##current-time-point))))) 6364136223846793005) 1442695040888963407) 18446744073709551616))
    (##quotient ##random-state 4294967296))
  (next!)
  (let loop ((n 0) (size 1))
    (if (##< size (##* range 4294967296))
        (loop (##+ (##* n 4294967296) (next!)) (##* size 4294967296))
        (##modulo n range))))''',
    '(define-prim (random-source-randomize! rs)': '(define-prim (random-source-randomize! rs) (##void))',
    '(define ##default-random-source ': '(define ##default-random-source #f)',
    **{f'(define {x}\n': f'(define {x} #f)' for x in ('random-real', 'random-u8vector', 'random-f64vector')}})
for m in '_thread _std _system _kernel _num'.split(): change(m)
