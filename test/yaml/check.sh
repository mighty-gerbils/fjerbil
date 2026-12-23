#!/bin/sh
# check.sh: src/yaml.ss beside Python's yaml module on cases.yaml
cd "$(dirname "$0")/../.." || exit 1
cat > .out/yaml.ss <<'S'
(import :fjerbil/src/yaml :fjerbil/src/json :fjerbil/src/text :std/misc/ports)
(for-each (lambda (t) (displayln (with-catch (lambda (e) "error") (lambda () (json-string (parse-yaml t)))))) (let loop ((s (call-with-input-file (list path: "test/yaml/cases.yaml" char-encoding: 'UTF-8) read-all-as-string))) (let (i (index-of s "\n---\n")) (if i (cons (upto s (+ i 1)) (loop (from s (+ i 5)))) (list s)))))
S
podman exec -w "$PWD" fjerbil-build gxi .out/yaml.ss > .out/yaml-ours.txt
python3 - <<'P'
import yaml,json
class L(yaml.SafeLoader): pass
L.yaml_implicit_resolvers={k:[(t,r) for t,r in v if t in('tag:yaml.org,2002:null',)] for k,v in yaml.SafeLoader.yaml_implicit_resolvers.items()}
import re
L.add_implicit_resolver('tag:yaml.org,2002:bool',re.compile('^(?:true|True|TRUE|false|False|FALSE)$'),list('tTfF'))
def key(x): return {('null' if k is None else str(k)):key(v) for k,v in x.items()} if isinstance(x,dict) else [key(v) for v in x] if isinstance(x,list) else x
bad=0
docs=open('test/yaml/cases.yaml').read().split('\n---\n'); ours=open('.out/yaml-ours.txt').read().split('\n')
for d,o in zip(docs,ours):
    want=key(yaml.load(d+'\n',L))
    try: got=json.loads(o)
    except Exception: got=o
    if want!=got: bad+=1; print('want',json.dumps(want)); print('got ',o)
print(f'{len(docs)-bad} of {len(docs)} the same')
P
