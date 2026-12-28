"""where.py: what differs between Linux and a Mac, for the tests: where keys.json is, and how to give a program a terminal. And one folder for all that a test writes, in TMPDIR, away again when it ends."""
import sys, tempfile, atexit, shutil
tempfile.tempdir = tempfile.mkdtemp(prefix='fjerb-test-'); atexit.register(shutil.rmtree, tempfile.tempdir, ignore_errors=True)
MAC = sys.platform == 'darwin'
KEYS = 'Library/Application Support/forgejo-cli.forgejo-cli' if MAC else '.local/share/forgejo-cli'
def on_tty(cmd): return ['script', '-q', '/dev/null', *cmd] if MAC or 'bsd' in sys.platform else ['script', '-qec', ' '.join(cmd), '/dev/null']
