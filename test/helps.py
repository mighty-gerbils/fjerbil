# helps.py <fj> <out.json>: every help page (-h, --help) of a fj, by walking its subcommands.
import json,re,subprocess,sys
from concurrent.futures import ThreadPoolExecutor
fj,out=sys.argv[1:]
res={}
def run(a):
    p=subprocess.run([fj,*a],capture_output=True,text=True); return p.stdout+(f'\n[stderr]{p.stderr}' if p.stderr else '')
def walk(path):
    s,l=run([*path,'-h']),run([*path,'--help']); res[' '.join(path)]=[s,l]
    m=re.search(r'^Commands:\n(.*?)(?:\n\n|\Z)',s,re.S|re.M)
    return [path+[x] for x in re.findall(r'^  ([a-z][\w-]*)',m.group(1),re.M)] if m else []
with ThreadPoolExecutor(8) as ex:
    todo=[[]]
    while todo: todo=[c for cs in ex.map(walk,todo) for c in cs]
json.dump(res,open(out,'w'),indent=1,sort_keys=True); print(len(res),'pages')
