#!/bin/sh
# as-fj.sh: a link named fj to the program to test (FJ, or the one built last), under which it calls itself fj like the real one; writes the link's path. Made aside and moved, as two may ask at once
cd "$(dirname "$0")/.." && mkdir -p .out/as-fj && ln -s "$(realpath "${FJ:-.gerbil/bin/fjerb}")" .out/as-fj/$$ && mv -f .out/as-fj/$$ .out/as-fj/fj && echo "$PWD/.out/as-fj/fj"
