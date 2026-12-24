# Fjerbil: forgejo-cli's `fj` in Gerbil Scheme

A child of `fj` 0.7.0 (Rust), which it's a port of. It has all of `fj`'s commands and keeps them, with the same meaning and output, and adds what `fj` lacks and what we need ourselves. The program is `fjerb`; under the name `fj` (a link) it calls itself `fj` (`program` in `src/sys.ss`). One static, small program.

## What is where

- `src/cli-spec.scm`: every command and option, as data (made by `tools/cli-from-rust.py`, then by hand). `src/clap.ss` reads the command line and writes help and errors like clap 4.6. `src/completion.ss`, `completion-text.scm`: `fj completion`.
  Something new, or help that `fj` leaves blank, goes in there too: `own-help:` and `own-about:` are our texts, with ids `own-help-…` in the English and Chinese `.ftl`. Everything has help.
- `doc/fjerb.1.md`: the manual. Its commands are made from the program's help by `tools/manual.py FJERB`, which writes the man page `doc/fjerb.1` too (it needs `pandoc`); the rest is written by hand. `tools/fj-0.7.0.txt` has every command and option of `fj`: what isn't in it is marked *Not in fj*, and it's an error when one of them is gone.
- `src/endpoints.scm`: the API's addresses (made by `tools/endpoints-from-rust.py` from forgejo-api 0.12; `repo_get_release_attachment` was added by hand, the script misses it). `src/api.ss`: asks them. `src/repo-info.ss`: which forge, which repository, who asks: `(ask r 'endpoint arg … body: query: page: limit:)`, `ask-all`, `hit` (by address, without a repository), `(opt "name")` for an option.
- `src/messages.ss` holds `data/locale/*.ftl`, fj's own texts; `src/ftl.ss` is Fluent. `(say "issue-create-success" 'number n)` prints `msg-issue-create-success`. `src/date.ss`: dates as ICU writes them.
- `src/fail.ss`: errors, written like eyre: `fail!`, `need`, `bail`, `rescue`.
- `src/ui.ss`: Markdown on a terminal, colours, questions, the editor. `src/git.ss`: a thin layer over `:std/git`, whose errors it turns into ours; the program `git` is never run. `src/keys.ss`, `client-ids.ss`: who is signed in. `src/yaml.ss`, `form.ss`, `template.ss`: templates and issue forms.
- `src/cmd-*.ss`: the commands. Our version is `our-version` in `src/sys.ss`; the manual names it too. `src/main.ss`: which file has which group.
- `vendor/std/`: `:std/git`, a copy of what is meant for Gerbil's own library (its page is `src/std/git.md` there). Change it in a Gerbil checkout, then `tools/vendor.sh CHECKOUT`. `tools/build.sh` builds it first, unless Gerbil has it already.
- `src/sys.ss`: C. Standard input is read here, never through Gambit's console port: on an empty, closed pipe that hangs.

## Working on it

- `tools/build.sh` compiles in the container `fjerbil-build`: `.gerbil/bin/fjerb`. `tools/build-loop.sh` is the same and prints nothing unless something is wrong. `tools/build.sh static`: `.static/bin/fjerb`, to give away. `tools/build.sh small`: the same without unused code, and packed (`tools/pack.sh`), in `.small/bin`; it takes a quarter of an hour. One build at a time. It works around two faults of Gerbil's in the container: `fix_client` (headers sent twice) and, for `small`, a helper defined twice. Take them out when Gerbil has the fixes.
- Before calling something done, run the tests on the static program: `FJ=$PWD/.static/bin/fjerb test/play.sh -f`. After a change to commands or help also `tools/manual.py .static/bin/fjerb` (`--check` only looks).
- Forgejo-cli's source, crates and the test servers' data are in `~/.cache/fjerbil-scratch`; what tests write is in `.out`.
- A value of an option: `#f` when it's absent, `'empty` when given without its value, `'false` for false.
- JSON objects are tables with symbols as keys: `(@ x 'user 'login)`, `#f` when it isn't there.

## Tests

They run ours through a link named `fj` (`test/as-fj.sh`), so the outputs can be compared. `FJERB_HELP=fj` leaves out our own help texts, and the tests set it: what is `fj`'s must stay the same to the letter.

The real `fj` runs in the container `fjerbil-real` (`Containerfile.test`, host network); it needs the image `localhost/fj:0.7.0`.

- `tools/ref.sh`: two new Forgejos with the same data, localhost:3117 (SSH 3127) for the real one and 3118 (3128) for ours; users drew (administrator), ann and bob, password `password1`.
- `test/play.sh [-f] [--pty] [--lang de] [scenario …]`: plays `test/scenarios/*.txt` with both at once and compares step by step, ours without a `git` in its PATH; `-f` starts from new servers, `--pty` gives them a terminal. `--lang` needs `--pty`: without a terminal `fj` always speaks English. 20 seconds. What still differs is in the manual (Differences from fj), or is a random id, or the server being a moment late.
- `test/cli.sh`: 204 help pages and 75 wrong command lines. `test/completions.sh`: the completion scripts. `test/tasks.py OURS`: lists of Actions tasks from a made-up server. `test/web-page.py OURS`: the warning when a download is a web page. `test/headers.py OURS`: the name and headers that a server gets. `test/login.py FJ PORT`: signing in with a browser, one program at a time (both listen on port 26218). `test/yaml/check.sh`: YAML beside Python's.
