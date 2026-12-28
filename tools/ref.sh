#!/bin/sh
# ref.sh: two private Forgejos with the same data, new each time: http://localhost:3117 for the real fj (container fjerbil-ref), 3118 for ours (fjerbil-ref2).
# Users drew (admin), ann, bob; password "password1"; a token for each in .out/tokens (user token).
set -e
cd "$(dirname "$0")/.."
top="$HOME/.cache/fjerbil-scratch"
start() {   # name data port sshport
  podman run -d --name $1 --userns=keep-id:uid=1000,gid=1000 -p 127.0.0.1:$3:3000 -p 127.0.0.1:$4:2222 --security-opt label=disable -v "$2:/var/lib/gitea" \
    -e FORGEJO__security__INSTALL_LOCK=true -e FORGEJO__security__SECRET_KEY=fjerbil -e FORGEJO__database__DB_TYPE=sqlite3 -e FORGEJO__server__ROOT_URL=http://localhost:$3/ -e FORGEJO__server__SSH_PORT=$4 -e FORGEJO__server__SSH_LISTEN_PORT=2222 \
    -e FORGEJO__server__SSH_DOMAIN=localhost -e FORGEJO__server__START_SSH_SERVER=true -e FORGEJO__migrations__ALLOW_LOCALNETWORKS=true -e FORGEJO__server__OFFLINE_MODE=true -e FORGEJO__actions__ENABLED=true -e FORGEJO__quota__ENABLED=true -e FORGEJO__log__LEVEL=Warn \
    data.forgejo.org/forgejo/forgejo:17.0.4-rootless >/dev/null
}
ready() { for i in $(seq 100); do curl -fs http://localhost:$1/api/v1/version >/dev/null 2>&1 && return; sleep 0.2; done; echo "no answer on port $1" >&2; exit 1; }
podman rm -f -t 1 fjerbil-ref fjerbil-ref2 >/dev/null 2>&1 || true
mkdir -p .out "$top"
if [ ! -d "$top/ref-seed" ]; then   # the users are made once
  mkdir "$top/ref-seed"; start fjerbil-ref "$top/ref-seed" 3117 3127; ready 3117
  : > "$top/tokens"
  for u in drew ann bob; do
    podman exec fjerbil-ref forgejo admin user create --username $u --password password1 --email $u@example.com --must-change-password=false $([ $u = drew ] && echo --admin) >/dev/null
    echo "$u $(podman exec fjerbil-ref forgejo admin user generate-access-token --username $u --token-name test --scopes all --raw)" >> "$top/tokens"
  done
  podman stop -t 5 fjerbil-ref >/dev/null; podman rm fjerbil-ref >/dev/null
fi
cp "$top/tokens" .out/tokens
for d in ref ref2; do podman unshare rm -rf "$top/$d"; podman unshare cp -a "$top/ref-seed" "$top/$d"; done
start fjerbil-ref "$top/ref" 3117 3127; start fjerbil-ref2 "$top/ref2" 3118 3128
ready 3117; ready 3118
