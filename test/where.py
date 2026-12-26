"""where.py: what differs between Linux and a Mac, for the tests: where keys.json is, and how to give a program a terminal."""
import sys
MAC = sys.platform == 'darwin'
KEYS = 'Library/Application Support/forgejo-cli.forgejo-cli' if MAC else '.local/share/forgejo-cli'
def on_tty(cmd): return ['script', '-q', '/dev/null', *cmd] if MAC else ['script', '-qec', ' '.join(cmd), '/dev/null']
