#!/usr/bin/env python3
"""manual-examples.py FJERB: gives every example of the manual and the README to the program with --help, which refuses commands, options and values that don't exist. Then lists our own commands that the manual's hand-written part doesn't name."""
import re, shlex, subprocess, sys
t=open('doc/fjerb.1.md').read(); hand,rest=t.split('<!-- commands:',1); after=rest[rest.index('## EXIT STATUS'):]
text=hand+after; bad=0; n=0
for src,s in (('manual',text),('README',open('README.md').read())):
  for m in re.finditer(r'^ {4,}(?:\w+=\$\()?(fjerb (?:.*\\\n)*.*)|`(fjerb [^`]*)`',s,re.M):
    c=(m[1] or m[2]).replace('\\\n',' ')
    if '[' in c.split('jq')[0] and 'topics' not in c or 'COMMAND' in c or '(fj ' in c: continue
    for part in re.split(r' && | \| |\)$| > ',c):
        if not part.startswith('fjerb'): continue
        try: a=shlex.split(part)[1:]
        except ValueError as e: print('SKIP',part); continue
        n+=1
        r=subprocess.run([sys.argv[1],*a,'--help'],capture_output=True,text=True,stdin=subprocess.DEVNULL)
        if r.returncode: bad+=1; print('BAD',src,part,r.stderr[:200])
print(n,'examples',bad,'bad')
own=re.findall(r'^### (.*)\n\n\*Not in fj',rest,re.M)
print('not named in the text:',', '.join(c for c in own if ' '.join(c.split()[-2:]) not in text and f'`{c.split()[-1]}' not in text)); sys.exit(bool(bad))
