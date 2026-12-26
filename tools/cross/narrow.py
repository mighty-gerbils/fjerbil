#!/usr/bin/env python3
# narrow.py FILE.c: what in the C of the whole program would go wrong on a processor of 32 bits. It was made on one of 64, where Gerbil takes a number below 2^61
# for a fixnum. On 32 bits it is an object, and an operation for fixnums would work with its address, without an error. Where the C asks first (FIXNUMSP) it's right.
import re, sys
bad, proc, asked = [], '?', {}
for n, l in enumerate(open(sys.argv[1], encoding='latin-1'), 1):
    if m := re.match(r'#define ___PH_PROC ___H_(\S+)', l): proc, asked = m[1], {}
    # a shift by the width of a word or more
    if re.search(r'___U?FIXA?SH[LR]\w*\(.*,___FIX\((29|[3-9]\d)L\)\)', l): bad.append((n, proc, l))
    for x in re.findall(r'___BIGFIX\(\d+,(-?\d+)LL\)', l):
        if -2**29 <= int(x) < 2**29: continue
        if 'FIXNUMSP' in l: asked[x] = n
        elif re.search(r'___U?FIX[A-Z]', l) and n - asked.get(x, -99) > 12: bad.append((n, proc, l))
for n, p, l in bad: print(n, re.sub('_([0-9a-f]{2})_', lambda m: chr(int(m[1], 16)), p), l.strip()[:160])
sys.exit(bool(bad))
