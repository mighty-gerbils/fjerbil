#!/bin/sh
# as-fj.sh: a link named fj to the program to test (FJ, or the one built last), under which it calls itself fj like the real one; writes the link's path
cd "$(dirname "$0")/.." && mkdir -p .out/as-fj && ln -sf "$(realpath "${FJ:-.gerbil/bin/fjerb}")" .out/as-fj/fj && echo "$PWD/.out/as-fj/fj"
