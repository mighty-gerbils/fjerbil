#!/bin/sh
# server.sh FORGEJO: starts the program FORGEJO (17.0.4) twice, new each time and with the same data: localhost:3117 for the real fj, 3118 for ours, as tools/ref.sh does with containers. For GitHub's machines.
set -e
cd "$(dirname "$0")/.."; forgejo=$1; top=$(mktemp -d); mkdir -p .out; export TZ=UTC   # as in the containers
f() { w=$1; shift; HOME="$w/home" "$forgejo" --config "$w/app.ini" --work-path "$w" "$@"; }
config() {   # folder port sshport
  mkdir -p "$1/home"; cat > "$1/app.ini" <<C
APP_DATA_PATH = $1/data
WORK_PATH = $1
RUN_MODE = prod
[database]
DB_TYPE = sqlite3
PATH = $1/data/forgejo.db
[repository]
ROOT = $1/repos
[security]
INSTALL_LOCK = true
SECRET_KEY = fjerbil
[server]
ROOT_URL = http://localhost:$2/
HTTP_PORT = $2
SSH_DOMAIN = localhost
SSH_PORT = $3
SSH_LISTEN_PORT = $3
START_SSH_SERVER = true
OFFLINE_MODE = true
APP_DATA_PATH = $1/data
[migrations]
ALLOW_LOCALNETWORKS = true
[actions]
ENABLED = true
[quota]
ENABLED = true
[log]
LEVEL = Warn
ROOT_PATH = $1/log
C
}
echo "$top" > .out/server.top; a=$top/a b=$top/b; config "$a" 3117 3127
f "$a" migrate >"$top/migrate.log" 2>&1 || { tail -20 "$top/migrate.log"; exit 1; }
: > .out/tokens
for u in drew ann bob; do
  f "$a" admin user create --username $u --password password1 --email $u@example.com --must-change-password=false $([ $u = drew ] && echo --admin) >/dev/null 2>&1
  echo "$u $(f "$a" admin user generate-access-token --username $u --token-name test --scopes all --raw 2>/dev/null | tail -1)" >> .out/tokens
done
cp -R "$a" "$b"; config "$b" 3118 3128; : > .out/server.pid
for w in "$a" "$b"; do HOME="$w/home" nohup "$forgejo" --config "$w/app.ini" --work-path "$w" web > "$w/web.log" 2>&1 & echo $! >> .out/server.pid; done
for p in 3117 3118; do i=0; until curl -fs http://localhost:$p/api/v1/version; do i=$((i+1)); [ $i -lt 100 ] || { tail -20 "$top"/?/web.log; exit 1; }; sleep 0.3; done; done; echo
