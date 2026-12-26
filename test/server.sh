#!/bin/sh
# server.sh FORGEJO: starts the program FORGEJO (17.0.4) as the test server at localhost:3118, new each time, with the users of tools/ref.sh, without containers: for GitHub's machines. test/everywhere.sh uses it.
set -e
cd "$(dirname "$0")/.."; forgejo=$1; w=$(mktemp -d); mkdir -p .out "$w/custom/conf" "$w/home"
[ ! -d "$2" ] || export FORGEJO__server__STATIC_ROOT_PATH="$2"
cat > "$w/app.ini" <<C
APP_DATA_PATH = $w/data
WORK_PATH = $w
RUN_MODE = prod
[database]
DB_TYPE = sqlite3
PATH = $w/data/forgejo.db
[repository]
ROOT = $w/repos
[security]
INSTALL_LOCK = true
SECRET_KEY = fjerbil
[server]
ROOT_URL = http://localhost:3118/
HTTP_PORT = 3118
SSH_DOMAIN = localhost
SSH_PORT = 3128
SSH_LISTEN_PORT = 3128
START_SSH_SERVER = true
OFFLINE_MODE = true
APP_DATA_PATH = $w/data
[migrations]
ALLOW_LOCALNETWORKS = true
[actions]
ENABLED = true
[quota]
ENABLED = true
[log]
LEVEL = Warn
ROOT_PATH = $w/log
C
f() { HOME="$w/home" "$forgejo" --config "$w/app.ini" --work-path "$w" "$@"; }
f migrate >"$w/migrate.log" 2>&1 || { tail -20 "$w/migrate.log"; exit 1; }
: > .out/tokens
for u in drew ann bob; do
  f admin user create --username $u --password password1 --email $u@example.com --must-change-password=false $([ $u = drew ] && echo --admin) >/dev/null 2>&1
  echo "$u $(f admin user generate-access-token --username $u --token-name test --scopes all --raw 2>/dev/null | tail -1)" >> .out/tokens
done
export TZ=UTC   # as in the containers
HOME="$w/home" nohup "$forgejo" --config "$w/app.ini" --work-path "$w" web > "$w/web.log" 2>&1 & echo $! > .out/server.pid
i=0; until curl -fs http://localhost:3118/api/v1/version; do i=$((i+1)); [ $i -lt 100 ] || { tail -20 "$w/web.log"; exit 1; }; sleep 0.3; done; echo
curl -fsS -u drew:password1 -H 'Content-Type: application/json' -d '{"name":"one","auto_init":true}' http://localhost:3118/api/v1/user/repos >/dev/null   # the one that some tests look at
