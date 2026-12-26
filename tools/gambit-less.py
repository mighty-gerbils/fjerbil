#!/usr/bin/env python3
"""gambit-less.py LIB: changes Gambit's runtime in the folder LIB (gambit.sh does this) for programs that never evaluate, load or debug Scheme:
no interpreter, no REPL. A definition that nothing uses is left out later, by less.py; here is what would use them.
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
for m in '_thread _io _std _system _kernel _num'.split(): change(m)
