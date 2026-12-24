#!/bin/sh
# runner.sh: a Forgejo runner (container fjerbil-runner) for our test server at localhost:3118, new each time. Jobs with "runs-on: x" run inside that container. test/runs.py starts it.
cd "$(dirname "$0")/.." || exit 1
image=code.forgejo.org/forgejo/runner:12 secret=$(head -c 20 /dev/urandom | od -An -tx1 | tr -d ' \n')
podman rm -f -t 1 fjerbil-runner >/dev/null 2>&1
podman exec fjerbil-ref2 forgejo forgejo-cli actions register --name test --labels x --secret $secret >/dev/null || exit 1
podman run -d --name fjerbil-runner --init --user 0 --network host --entrypoint sh $image -c "
  apk add -q --no-cache curl; mkdir -p /r && cd /r && forgejo-runner create-runner-file --instance http://localhost:3118 --name test --secret $secret &&
  printf 'runner:\n  labels: [\"x:host\"]\n  fetch_interval: 1s\n  capacity: 2\ncache:\n  enabled: false\n' > c.yml && exec forgejo-runner daemon -c c.yml" >/dev/null
