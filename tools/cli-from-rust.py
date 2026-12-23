#!/usr/bin/env python3
"""cli-from-rust.py <forgejo-cli checkout> > src/cli-spec.scm

Reads clap's derive attributes and writes the commands as one S-expression. Used once, to start src/cli-spec.scm;
from then on that file is the source and is edited by hand.
  (cmd "name" key: value … args: (arg …) subs: (cmd …))
"""
import re,sys,glob,os
root=sys.argv[1]
mods={}
for f in glob.glob(root+'/src/**/*.rs',recursive=True):
    m=os.path.relpath(f,root+'/src')[:-3].replace('/','::')
    t=open(f).read().split('#[cfg(test)]\nmod tests')[0]
    mods[m]=t
def kebab(s): return re.sub(r'(?<=[a-z0-9])(?=[A-Z])','-',s).lower().replace('_','-')
def snake(s): return kebab(s).replace('-','_')
def balanced(t,i,o='{',c='}'):
    d=0; j=i; q=False
    while True:
        ch=t[j]
        if q:
            if ch=='\\': j+=1
            elif ch=='"': q=False
        elif ch=='"': q=True
        elif ch==o: d+=1
        elif ch==c:
            d-=1
            if d==0: return j
        j+=1
types={}   # name -> (module, kind, derives, body)
for m,t in mods.items():
    for x in re.finditer(r'((?:^\s*(?:#\[[^\n]*\]|///[^\n]*)\n)+)\s*(?:pub )?(enum|struct) (\w+)(?:<[^>]*>)? \{',t,re.M):
        if 'derive' not in x.group(1): continue
        e=balanced(t,x.end()-1); types.setdefault(x.group(3),[]).append((m,x.group(2),x.group(1),t[x.end():e]))
def find(name,mod):
    name=name.split('::'); n=name[-1]; c=types.get(n,[])
    if len(name)>1:
        q=[z for z in c if z[0].split('::')[-1]==name[-2]]; c=q or c
    q=[z for z in c if z[0]==mod]
    return (q or c or [None])[0]
def items(body):
    """splits a struct's or enum's body into (attributes, docs, text)"""
    out=[]; i=0; at=[]; doc=[]
    while i<len(body):
        if body[i].isspace() or body[i]==',': i+=1; continue
        if body.startswith('///',i): e=body.index('\n',i); doc.append(body[i+3:e].strip()); i=e; continue
        if body.startswith('//',i): i=body.index('\n',i); continue
        if body.startswith('#[',i): e=balanced(body,i+1,'[',']'); at.append(body[i+2:e]); i=e+1; continue
        j=i; d=0
        while j<len(body) and not (body[j]==',' and d==0):
            if body[j] in '{(<': d+=1
            elif body[j] in '})>': d-=1
            j+=1
        out.append((at,doc,body[i:j].strip())); at=[];doc=[]; i=j+1
    return out
def attrs(at):
    """clap(...) lists as pairs"""
    r=[]
    for a in at:
        if a.startswith('cfg('): r.append(('cfg',a)); continue
        m=re.match(r'(clap|command|group|arg)\((.*)\)$',a,re.S)
        if not m: continue
        if m.group(1)=='group': r.append(('cmdgroup',m.group(2))); continue
        s=m.group(2); d=0; cur=''; q=False
        for ch in s+',':
            if ch=='"': q=not q
            if not q and ch in '([': d+=1
            if not q and ch in ')]': d-=1
            if ch==',' and d==0 and not q:
                p=cur.strip(); cur=''
                k=re.match(r'(\w+)\s*=\s*(.*)$',p,re.S) or re.match(r'(\w+)\((.*)\)$',p,re.S)
                if k: r.append((k.group(1),k.group(2).strip()))
                elif p: r.append((p,True))
            else: cur+=ch
    return r
def off(a): return any(k=='cfg' and 'feature' in v for k,v in a)
def s(x): return '"'+x.replace('\\','\\\\').replace('"','\\"')+'"'
def txt(v):
    m=re.match(r'(h|lh)!\("(.*)"\)$',v)
    return s('help-'+m.group(2)+('-long' if m.group(1)=='lh' else '')) if m else s(v.strip('"'))
def arg(at,name,ty,mod,ind):
    a=attrs(at)
    if off(a): return []
    if any(k=='flatten' for k,_ in a): return args(find(ty,mod),ind)
    D={}
    for k,v in a:
        if k in('group','conflicts_with'): D.setdefault(k,[]).append(v.strip('"'))
        else: D[k]=v
    name=name.replace('r#',''); o=[s(D['id'].strip('"') if 'id' in D else name)]
    if 'long' in D: o.append('long: '+(s(D['long'].strip('"')) if D['long'] is not True else s(kebab(name))))
    if 'short' in D: o.append('short: #\\'+(name[0] if D['short'] is True else D['short'].strip("'")))
    kind='one'; t=ty; req=True
    if m:=re.match(r'Option<Option<(.*)>>$',t): kind,t,req='maybe',m.group(1),False
    elif m:=re.match(r'Option<Vec<(.*)>>$',t): kind,t,req='many',m.group(1),False
    elif m:=re.match(r'Option<(.*)>$',t): t,req=m.group(1),False
    elif m:=re.match(r'Vec<(.*)>$',t): kind,t,req='many',m.group(1),False
    elif t=='bool' : kind,req='flag',False
    default=None
    if 'default_value' in D: default=D['default_value'].strip('"')
    if 'default_value_t' in D: default={'1':'1','NonZeroU32::MIN':'1',True:'open'}[D['default_value_t']]
    if default is not None: o.append('default: '+s(default)); req=False
    if D.get('required')=='true': req=True
    if kind!='one': o.append('kind: '+kind)
    if req: o.append('required: #t')
    if kind!='flag':
        base=t.split('::')[-1]
        e=find(t,mod)
        if 'value_parser' in D: base={'parse_non_zero_u32':'page','parse_dispatch_kvs':'pair'}[D['value_parser'].split('::')[-1]]
        elif e and 'ValueEnum' in e[2]:
            v=[]
            for ea,ed,et in items(e[3]):
                v.append('('+s(kebab(re.match(r'\w+',et).group(0)))+(' '+s(re.sub(r'(?<!\.)\.$','',' '.join(ed))) if ed else '')+')')
            base='('+' '.join(v)+')'
        base={'String':'string','PathBuf':'path','Url':'url','RepoArg':'repo','IssueId':'issue','PrNumber':'pr-number','MigrateInclude':'include'}.get(base,base)
        if base!='string': o.append('type: '+base)
    if D.get('global')=='true': o.append('global: #t')
    if 'alias' in D: o.append('alias: '+D['alias'])
    for k in('group','conflicts_with'):
        if k in D: o.append({'group':'groups','conflicts_with':'conflicts'}[k]+': ('+' '.join(map(s,D[k]))+')')
    if 'help' in D: o.append('help: '+txt(D['help']))
    if 'long_help' in D: o.append('long-help: '+txt(D['long_help']))
    return ['('+' '.join(o)+')']
def args(t,ind):
    r=[]
    for at,doc,x in items(t[3]):
        m=re.match(r'(?:pub )?(r#\w+|\w+):\s*(.*)$',x,re.S)
        if any(k=='subcommand' for k,_ in attrs(at)): continue
        r+=arg(at,m.group(1),re.sub(r'std::path::','',m.group(2)),t[0],ind)
    return r
def cmd(name,at,argl,subs,opt,ind):
    a=dict((k,v) for k,v in attrs(at) if k not in('cmdgroup',)); g=[v for k,v in attrs(at) if k=='cmdgroup']
    pad='\n'+' '*(ind+1); o='('+s(a['name'].strip('"') if 'name' in a else name)
    if 'about' in a: o+=' about: '+txt(a['about'])
    if 'long_about' in a: o+=' long-about: '+txt(a['long_about'])
    if 'alias' in a: o+=' alias: '+a['alias']
    if g: o+=' group: '+('any' if 'multiple = true' in g[0] else 'one')
    if opt: o+=' sub-optional: #t'
    if argl: o+=pad+'args: ('+(pad+'       ').join(argl)+')'
    if subs is not None: o+=pad+'subs: ('+(pad+'       ').join(subs)+')'
    return o+')'
def enum(ty,mod,ind):
    t=find(ty,mod); return [variant(at,x,t[0],ind) for at,doc,x in items(t[3]) if not off(attrs(at))]
def body(b,mod,ind):
    """args and subcommands of a struct body"""
    argl=[];subs=None;opt=False
    for at,doc,x in items(b):
        m=re.match(r'(?:pub )?(r#\w+|\w+):\s*(.*)$',x,re.S); n,ty=m.groups()
        if any(k=='subcommand' for k,_ in attrs(at)):
            mm=re.match(r'Option<(.*)>$',ty); opt=bool(mm); subs=enum(mm.group(1) if mm else ty,mod,ind+8)
        else: argl+=arg(at,n,re.sub(r'std::path::','',ty),mod,ind)
    return argl,subs,opt
def variant(at,x,mod,ind):
    m=re.match(r'(\w+)\s*(?:\((.*)\)|\{(.*)\})?$',x,re.S); n,tup,st=m.groups(); name=kebab(n)
    if st is not None: return cmd(name,at,*body(st,mod,ind),ind)
    if tup:
        t=find(tup.strip(),mod)
        if t[1]=='enum': return cmd(name,at,[],enum(tup.strip(),mod,ind+8),False,ind)
        return cmd(name,at,*body(t[3],t[0],ind),ind)
    return cmd(name,at,[],None,False,ind)
t=find('App','main')
print(cmd('fj',[],*body(t[3],'main',0),0))
