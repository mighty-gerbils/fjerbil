# Fjerbil: forgejo-cli's `fj` in Gerbil Scheme

A child of `fj` 0.7.0 (Rust), which it's a port of. It has all of `fj`'s commands and keeps them, with the same meaning and output, and adds what `fj` lacks and what we need ourselves. The program is `fjerb`; under the name `fj` (a link) it calls itself `fj` (`program` in `src/sys.ss`). One static, small program.

## What is where

- `src/cli-spec.scm`: every command and option, as data (made by `tools/cli-from-rust.py`, then by hand). `src/clap.ss` reads the command line and writes help and errors like clap 4.6. `src/completion.ss`, `completion-text.scm`: `fj completion`.
  Something new, or help that `fj` leaves blank, goes in there too: `own-help:` and `own-about:` are our texts, with ids `own-help-…` in the English and Chinese `.ftl`. Everything has help.
- `doc/fjerb.1.md`: the manual. Its commands are made from the program's help by `tools/manual.py FJERB`, which writes the man page `doc/fjerb.1` too (it needs `pandoc`); the rest is written by hand. `tools/fj-0.7.0.txt` has every command and option of `fj`: what isn't in it is marked *Not in fj*, and it's an error when one of them is gone.
- `src/endpoints.scm`: the API's addresses (made by `tools/endpoints-from-rust.py` from forgejo-api 0.12; `repo_get_release_attachment` was added by hand, the script misses it). `src/api.ss`: asks them. `src/repo-info.ss`: which forge, which repository, who asks: `(ask r 'endpoint arg … body: query: page: limit:)`, `ask-all`, `hit` (by address, without a repository), `(opt "name")` for an option.
- `src/messages.ss` holds `data/locale/*.ftl`, fj's own texts; `src/ftl.ss` is Fluent. `(say "issue-create-success" 'number n)` prints `msg-issue-create-success`. `src/date.ss`: dates as ICU writes them.
- `src/fail.ss`: errors, written like eyre: `fail!`, `need`, `bail`, `rescue`.
- `src/ui.ss`: Markdown on a terminal, colours, questions, the editor. `src/git.ss`: a thin layer over `:clan/git`, whose errors it turns into ours; the program `git` is never run. `src/settings.ss`: `fjerb config`, in git's settings; `default-host`. `src/keys.ss`, `client-ids.ss`: who is signed in, `token-for` a server, several accounts. `src/cmd-setup.ss`: `config`, and what `fj auth` lacks. `src/tls.ss`: certificates. `src/yaml.ss`, `form.ss`, `template.ss`: templates and issue forms.
- `src/cmd-*.ss`: the commands. Our version is `our-version` in `src/sys.ss`; the manual names it too. `src/main.ss`: which file has which group.
- `:clan/git` (`mighty-gerbils/gerbil-git`, ours) is a package. `tools/build.sh` fetches it into `.packages`, at the commit that is written there. After a change to it: push it there, then take its new commit in `tools/build.sh`. Regular expressions are Gerbil's own, `:std/text/rx`.
- `src/cmd-api.ss`: `fjerb api`. `--json`: a command gets the option with `json: #t` in `cli-spec.scm`, and its code says `(give x)` as soon as it has the answer: with `--json` that prints x and ends the program, otherwise it gives x back. Whatever else is printed goes to standard error then. A command or option that isn't fj's has `own: #t`. New commands that show or make something get `--json` too, and a line in `test/json-output.py`, which fails when one is left out.
- `src/cmd-runs.ss`: `actions runs` and `actions artifacts`. `src/cmd-runners.ss`: `actions runners`, `--org` and `--mine`. `src/cmd-notifications.ss`: `notifications`. `src/cmd-dashboard.ss`: `dashboard`. `src/cmd-issue-more.ss`: what `fj issue` lacks. `src/cmd-repo-more.ss`: `branch`, and what `fj repo` and `fj tag` lack. `src/cmd-extras.ss`: `package`, and what `fj wiki`, `org` and `user` lack. `src/cmd-admin.ss`: `admin`.
- `src/sys.ss`: C. Standard input is read here, never through Gambit's console port: on an empty, closed pipe that hangs. SIGPIPE ends the program only when a reader of its output has gone (`fj_pipe`).

## Working on it

- `tools/build.sh` compiles in the container `fjerbil-build`: `.gerbil/bin/fjerb`. `tools/build-loop.sh` is the same and prints nothing unless something is wrong. `tools/build.sh static`: `.static/bin/fjerb`, to give away. `tools/build.sh small`: the same without unused code, and packed (`tools/pack.sh`), in `.small/bin`; it takes a quarter of an hour. One build at a time. Drew wants full builds on GitHub's machines where possible, not on his (2026-12-25); fjerbil has no workflow for that yet. Look at the size of it: see Size.
- Before calling something done, run the tests on the static program: `FJ=$PWD/.static/bin/fjerb test/play.sh -f`. After a change to commands or help also `tools/manual.py .static/bin/fjerb` (`--check` only looks).
- Forgejo-cli's source, crates and the test servers' data are in `~/.cache/fjerbil-scratch`; what tests write is in `.out`.
- A value of an option: `#f` when it's absent, `'empty` when given without its value, `'false` for false.
- JSON objects are tables with symbols as keys: `(@ x 'user 'login)`, `#f` when it isn't there.

## Size

A small program is one of our goals: Drew wants what we give away as small as it can be, and this table kept up to date. Add a row for each release (`ls -l .small/bin`), and when it grows, find out why before releasing. We give away only the packed one.

| Version | Packed | Unpacked | What changed |
| --- | ---: | ---: | --- |
| 0.17.1 | 5,117,288 | 23,974,184 | |
| 0.18.0 | 5,154,152 | 24,191,944 | settings, accounts, certificates |
| 0.18.1 | 5,178,728 | 24,330,408 | files on the server, quotas, times |
| 0.18.2 | 5,170,536 | 24,283,784 | Gerbil v0.19, without C entries; `:std/text/rx` |

What makes it small, in `build.ss` and `tools/`:

- `optimized-static-exe:` leaves out the code that is never used; it is one C file for the whole program.
- `-Os`, no unwind tables, and `-no-pie` (relocations were 9 MB).
- `-no-c-entries`: Gambit in Gerbil v0.19 makes more C functions of each procedure (`-c-entries`, 192 by default), for speed. With them the C compiler wasn't done after 16 minutes instead of 4. Gerbil's own library is compiled with them, so the static program, which takes it as it is, went from 39 to 51 MB.
- `tools/pack.sh`: zstd at its highest, with a launcher that unpacks into memory. Starting takes 43 ms.

A build of the same sources (but for the version number) was 5,150,056 an hour before 0.18.2: 20 KB less, and we don't know why. Perhaps it matters which modules were compiled again.

Not tried yet: finding out which modules take the most room, and what the texts, the endpoints and the manual of options cost.

## Tests

They run ours through a link named `fj` (`test/as-fj.sh`), so the outputs can be compared. `FJERB_HELP=fj` leaves out our own help texts, and the tests set it: what is `fj`'s must stay the same to the letter.

The real `fj` runs in the container `fjerbil-real` (`Containerfile.test`, host network); it needs the image `localhost/fj:0.7.0`.

- `tools/ref.sh`: two new Forgejos with the same data, localhost:3117 (SSH 3127) for the real one and 3118 (3128) for ours; users drew (administrator), ann and bob, password `password1`.
- `test/play.sh [-f] [--pty] [--lang de] [scenario …]`: plays `test/scenarios/*.txt` with both at once and compares step by step, ours without a `git` in its PATH; `-f` starts from new servers, `--pty` gives them a terminal. `--lang` needs `--pty`: without a terminal `fj` always speaks English. 20 seconds. What still differs is in the manual (Differences from fj), or is a random id, or the server being a moment late.
- `test/cli.sh`: 204 help pages and 75 wrong command lines. `test/completions.sh`: the completion scripts. `test/tasks.py OURS`: lists of Actions tasks from a made-up server. `test/web-page.py OURS`: the warning when a download is a web page. `test/headers.py OURS`: the name and headers that a server gets. `test/api.py OURS`: `fjerb api` with a made-up server. `test/json-output.py OURS`: `--json` of every command that has it, on the server at 3118. `test/runs.py OURS`: runs, logs and artifacts, with a real runner: `tools/runner.sh` starts one (container `fjerbil-runner`) for the server at 3118, again after each `tools/ref.sh`. `test/reviews.py OURS`: the reviews that fj can't send. `test/notifications.py OURS`: `fjerb notifications`, as a new user. `test/dashboard.py OURS`: `fjerb dashboard`, as a new user. `test/issues.py OURS`: the rest of `issue` that fj hasn't. `test/repos.py OURS`: `branch` and the rest of `repo` and `tag`. `test/runners.py OURS`: runners, variables, secrets and checks. `test/releases.py OURS`: files of releases, several at once. `test/admin.py OURS`: `admin`. `test/setup.py OURS`: settings, accounts, signing in, git's passwords, certificates, a forge below a path. `test/remotes.py OURS`: which forge a git remote means. `test/extras.py OURS`: wikis, packages, organisations, users. `test/files.py OURS`: files changed on the server, editing webhooks, times, quotas, dates of notifications. `test/prs.py OURS`: the rest of `pr` that fj hasn't, with real branches and a fork. `test/login.py FJ PORT`: signing in with a browser, one program at a time (both listen on port 26218). `test/yaml/check.sh`: YAML beside Python's.

## Plans: what `fj` lacks

Drew picks what comes next; the numbers are the order they were listed in on 2026-12-23. Numbers with # are issues of forgejo-cli. Forgejo 17's API has 512 operations, `fj` uses 140 (a server gives the list at `/swagger.v1.json`). When something is done, move it out of here and into the manual.

1. Done: `--json` (#213) and `fjerb api` (#748).
2. CI runs: done, but for running only the failed jobs again. Forgejo 16 (git.cons.io) has no steps and no rerun.
3. PR reviews: done, but for answering a comment, resolving a conversation (neither is in the API) and working on a review that isn't sent yet (`event: PENDING`).
4. Smoother PRs: done. `pr checkout` keeps fj's names unless `--track` is given, and `pr create` pushes later commits only with `--push`.
5. Notifications: done, but for subscribing to an issue (see 7).
6. Dashboard: done, for one server at a time.
7. Issues: done, but for deleting and renaming attachments, moving pins, who follows an issue, and searching for what isn't blocked (#572).
8. Repositories: done, but for git notes, git hooks, and the approvals' whitelist of a protected branch.
9. Runners, and secrets and variables of organisations and users: done, but for jobs that wait for a runner.
10. Releases: done.
11. Wikis, packages, organisations: done, but for access tokens (Forgejo wants the password for them), OAuth applications, webhooks of organisations and users, and whom an organisation blocks.
12. Server admin: `admin` has users, tokens, organisations, addresses, runners, cron and unadopted folders. Left out: quota, webhooks of the whole forge, jobs that wait, and making a repository, an organisation or a key for somebody else.
13. Setup: done: default host (#809), from the environment (#444), settings per repository (#763), several accounts per host (#621), login without a browser (#689), scope of the token (#812, for `auth create-token`; Forgejo gives OAuth logins everything), token from a command (#452), git credential helper (#434), client certificates (#682; `:clan/git` gets them from `src/tls.ss` by its `current-ssl-context`), the right web address when SSH is on another port.

Projects (#487) have no API.

Bugs of `fj`'s, looked at in ours on 2026-12-24. Fixed: `issue create --milestone` without a template (#788), `org visibility --set public`. Ours hasn't them: a release on an existing tag (#772), `issue search --all` with a query (#675), PR status without CI (#506), `org list` (#540). Fixed too: a forge below a path, such as example.com/forge (#249, #433; `base-of` in `src/url.ss`). Fixed: a sign-in that two programs renew at once, or a login while another is renewed (#751: `refresh!` locks `keys.json.lock` and reads again), and several remotes without a branch, as with jj (#769: `origin`).

## Gerbil

We need v0.19, or its staging from #1679 on. The image `localhost/forgerbil-gerbil` is made by Forgerbil; when it's new, remove the container `fjerbil-build` and the folders `.gerbil`, `.static` and `.small`.

Open there: #1686 (`packed: #t`: executables that unpack themselves, with a compressor in Gerbil), put off until after v0.19. Asked for on 2026-12-25: a scratch folder of its own instead of `<output>.pack`, `GERBIL_PACKED_EXECUTABLE` only for packed programs, and measurements (memory of several at once, speed once started). When it's in, `packed: #t` in `build.ss` can take the place of `tools/pack.sh` and `tools/pack`: 0.5 MB bigger and 20 ms slower to start, but no zstd and no image `fjerbil-pack`.

`tools/build.sh small` works around two faults of v0.19's in single-file programs: `print-float.h` is included twice, and `std/os/file` takes `struct statx` from Linux's headers though musl has it. The fix is #1771, for v0.19.1: when the image has it, take the workaround out.

Not reported there yet: the HTTP client doesn't follow a 308, and sends a POST again as a POST after a 302 (`fetch` in `src/api.ss` follows redirects itself, so it needs neither this nor #1679); Gambit reads the command line as Latin-1 unless `LANG` ends in `.UTF-8` (`arguments` in `src/sys.ss`).
