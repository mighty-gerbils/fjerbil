#!/usr/bin/env python3
"""endpoints-from-rust.py <forgejo-cli> <forgejo-api> > src/endpoints.scm

The endpoints of Forgejo's API that fj uses: (name method path returns (status meaning) ...).
returns: json, text, bytes, none; meaning: ok (with a body), empty (without), an error whose message is in the body, or plain.
"""
import re,sys,glob
cli=''.join(open(f).read() for f in glob.glob(sys.argv[1]+'/src/**/*.rs',recursive=True))
ep=open(sys.argv[2]+'/src/generated/endpoints.rs').read(); me=open(sys.argv[2]+'/src/generated/methods.rs').read()
K={'APIError':'api-error','APIUnauthorizedError':'unauthorized','APIForbiddenError':'forbidden','APINotFound':'not-found','APIRepoArchivedError':'archived','APIValidationError':'invalid','APIInvalidTopicsError':'topics'}
n=0
for f in re.split(r'\n    pub fn ',me)[1:]:
    name=re.match(r'\w+',f).group(0); m=re.search(r"Request<\s*'_,\s*endpoints::(\w+)(?:<'_>)?,\s*(.*?)>\s*\{",f,re.S)
    if not re.search(r'\b'+name+r'\s*\(',cli) or not m: continue
    i=re.search(r'impl Endpoint for '+m.group(1)+r"(?:<'_>)? \{",ep).start(); t=ep[i:ep.index('\n}\n',i)]
    r=re.sub(r'\s','',m.group(2)); ret={'()':'none','String':'text','Bytes':'bytes','bytes::Bytes':'bytes'}.get(r,'json')
    codes=[]
    for c,x in re.findall(r'(\d{3}) => (.*?),\n',t,re.S):
        codes.append(f'({c} '+('ok' if 'response, true' in x else 'empty' if 'response, false' in x else K[re.search(r'json_error::<(\w+)>',x).group(1)] if 'json_error' in x else 'plain')+')')
    path=re.search(r'"/api/v1([^"]*)"',t).group(1); meth=re.search(r'Method::(\w+)',t).group(1)
    print(f'({name} "{meth}" "{path}" {ret}{" list" if "Headers" in r else ""} '+' '.join(codes)+')') if 0 else print(f'({name} "{meth}" "{path}" {ret} '+' '.join(codes)+')'); n+=1
print(n,file=sys.stderr)
