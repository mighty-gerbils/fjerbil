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

- `tools/build.sh` compiles in the container `fjerbil-build`: `.gerbil/bin/fjerb`. `tools/build-loop.sh` is the same and prints nothing unless something is wrong. `tools/build.sh static`: `.static/bin/fjerb`, to give away. `tools/build.sh small`: the same without unused code, and packed (`tools/pack.sh`), in `.small/bin`; it takes a quarter of an hour. One build at a time. What they start in the container is `tools/compile.sh`, which also runs without one, and on a Mac.
- What we give away is built on GitHub, not on Drew's machine (Drew, 2026-12-25): `.github/workflows/build.yml` in the mirror github.com/mighty-gerbils/fjerbil, for a tag, a branch `build/…`, or by hand. Linux on x86-64 and ARM64, macOS on both, and a start in WSL2 on Windows; `test.yml` runs the tests on each, on a machine without Gerbil. `gh run download RUN -n fjerb-linux-x86_64` gets a program. git.cons.io is the home: push to both, publish there. There is no native Windows program: `src/sys.ss`, `src/tls.ss` and Gerbil itself need Unix.
- FreeBSD (`.github/workflows/bsd.yml`, in a virtual machine on GitHub's Linux): `tools/gerbil-bsd.sh` compiles Gerbil there, 40 minutes, kept in GitHub's cache; `tools/bsd.sh` then makes our OpenSSL, Gambit's runtime, the program, and packs it; `tools/bsd-arm64.sh` does that again with a C compiler for ARM64, since an ARM64 FreeBSD on GitHub is only emulated. `test/bsd.sh` runs every test on a newer FreeBSD. It's built on 14.5 and runs there and on 15.2. NetBSD: `netbsd.yml`. See BSD.
- Before a release: is there a newer OpenSSL (`tools/openssl.sh`)? Its faults are ours.
- Before calling something done, run the tests on the program to give away: `test/server.sh FORGEJO && test/everywhere.sh $PWD/…/fjerb` (see Tests). After a change to commands or help also `tools/manual.py .static/bin/fjerb` (`--check` only looks).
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
| 0.19.0 | 4,449,312 | 20,910,440 | our own OpenSSL and Gambit runtime, no unwind tables of libraries, a smaller launcher |

What makes it small, in `build.ss` and `tools/`:

- `optimized-static-exe:` leaves out the code that is never used; it is one C file for the whole program.
- `-Os`, no unwind tables, and `-no-pie` (relocations were 9 MB).
- `-no-c-entries`: Gambit in Gerbil v0.19 makes more C functions of each procedure (`-c-entries`, 192 by default), for speed. With them the C compiler wasn't done after 16 minutes instead of 4. Gerbil's own library is compiled with them, so the static program, which takes it as it is, went from 39 to 51 MB.
- `tools/openssl.sh`: our own OpenSSL, with only what a TLS client needs and what Gerbil's modules name. Without QUIC, DTLS, CMP, old ciphers, and a 0.7 MB AES-GCM for AVX-512 only. Alpine's has everything. On GitHub only, as the next one.
- `tools/gambit.sh`: Gambit's runtime made for size: no C entries, `-Os`. −156 KB packed, and no slower that we could measure. For Gerbil v0.19 only: a new Gerbil needs its version and checksum in there.
- The unwind tables of the libraries, taken out with `objcopy` in `tools/compile.sh`: −241 KB packed.
- `tools/pack.sh`: zstd at its highest, in four frames that up to four processors unpack at the same time, with a launcher that has only the part of zstd's decoder that it needs. Starting takes about 30 ms, 15 of them for unpacking (0.18.2: 47 to 62).

- `tools/pack/filter.h`: before compressing, a call in the code says where its target is instead of how far away, so calls of the same function look the same. The launcher undoes it. −143 KB packed (3.2%) on x86-64, for 1 or 2 ms at each start; −193 KB with one frame on ARM64. `xz` does the same for the Macs' archives (`--x86`, `--arm64`): −73 KB for Intel, −224 KB for Apple Silicon.

A build of the same sources (but for the version number) was 5,150,056 an hour before 0.18.2: 20 KB less, and we don't know why. Perhaps it matters which modules were compiled again.

Whenever we find another way to make programs smaller, write it down everywhere at once (Drew, 2026-12-25): in this section, in the sizes in `README.md`, and in Gerbil's guide to small programs (`src/guide/small-programs.md` there, by a pull request; Drew says yes to each). With a measurement: what it takes off, and what it costs in time to build, to start and to run. If Gerbil itself can do it for everybody, propose that too. The branch `measure/size` on GitHub measures each step with two small programs.

What is in it (0.18.2, packed, measured by leaving it out): our code with Gerbil's library 1.47 MB, OpenSSL and other C 1.18, Gambit's runtime 1.0, C's constants 0.36, unwind tables 0.24, names of symbols 0.24, texts in three languages 0.13, `cli-spec` 0.01.

A Mac can't run a program from memory, but APFS keeps a file compressed: `tar --hfsCompression -xf …` or `ditto --hfsCompression` make 20.8 MB into 7.1 on the disk, and the signature stays right (0.19.0 for Intel). `mv` keeps it so, `cp` and `install` don't. Windows has the same for its own programs: `compact /c /exe:lzx` makes 20.5 MB into 7.7, starting as fast, and a copy isn't compressed. Neither makes the download smaller.

Tried and not taken: splitting the tables of 8-byte words by byte, or addresses in them relative or highest byte first (0 to 60 KB bigger), xz (−544 KB, but unpacking takes 0.25 s at each start), a smaller window for zstd (bigger, no faster), leaving out German and Chinese (−33 KB). Not tried: Gambit's `_eval` and `_repl`, which are never used (about −140 KB, a guess), and the names of symbols.

## Tests

They run ours through a link named `fj` (`test/as-fj.sh`), so the outputs can be compared. `FJERB_HELP=fj` leaves out our own help texts, and the tests set it: what is `fj`'s must stay the same to the letter.

Without containers, and what GitHub does on each platform: `test/server.sh FORGEJO` starts the program Forgejo (17.0.4) twice, on 3117 and 3118, and `test/everywhere.sh PROGRAM` runs everything at the same time, in a minute; with the real `fj` 0.7.0 in PATH (its authors' program) it compares with that too. `HERE=1` before one of the scripts below does the same for that one. `test/known-differences.txt`: the steps that may differ; another one is an error. Not in there: `test/runs.py`, which needs a runner, `test/login.py`, and `--pty` and `--lang`.

With containers: the real `fj` runs in `fjerbil-real` (`Containerfile.test`, host network); it needs the image `localhost/fj:0.7.0`, which was built without `version --check`.

- `tools/ref.sh`: two new Forgejos with the same data, localhost:3117 (SSH 3127) for the real one and 3118 (3128) for ours; users drew (administrator), ann and bob, password `password1`.
- `test/play.sh [-f] [--pty] [--lang de] [scenario …]`: plays `test/scenarios/*.txt` with both at once and compares step by step, ours without a `git` in its PATH; `-f` starts from new servers, `--pty` gives them a terminal. `--lang` needs `--pty`: without a terminal `fj` always speaks English. 20 seconds. What still differs is in the manual (Differences from fj), or is a random id, or the server being a moment late.
- `test/cli.sh`: 204 help pages and 75 wrong command lines. `test/completions.sh`: the completion scripts. `test/tasks.py OURS`: lists of Actions tasks from a made-up server. `test/web-page.py OURS`: the warning when a download is a web page. `test/headers.py OURS`: the name and headers that a server gets. `test/api.py OURS`: `fjerb api` with a made-up server. `test/json-output.py OURS`: `--json` of every command that has it, on the server at 3118. `test/runs.py OURS`: runs, logs and artifacts, with a real runner: `tools/runner.sh` starts one (container `fjerbil-runner`) for the server at 3118, again after each `tools/ref.sh`. `test/reviews.py OURS`: the reviews that fj can't send. `test/notifications.py OURS`: `fjerb notifications`, as a new user. `test/dashboard.py OURS`: `fjerb dashboard`, as a new user. `test/issues.py OURS`: the rest of `issue` that fj hasn't. `test/repos.py OURS`: `branch` and the rest of `repo` and `tag`. `test/runners.py OURS`: runners, variables, secrets and checks. `test/releases.py OURS`: files of releases, several at once. `test/admin.py OURS`: `admin`. `test/setup.py OURS`: settings, accounts, signing in, git's passwords, certificates, a forge below a path. `test/remotes.py OURS`: which forge a git remote means. `test/extras.py OURS`: wikis, packages, organisations, users. `test/files.py OURS`: files changed on the server, editing webhooks, times, quotas, dates of notifications. `test/prs.py OURS`: the rest of `pr` that fj hasn't, with real branches and a fork. `test/login.py FJ PORT`: signing in with a browser, one program at a time (both listen on port 26218). `test/yaml/check.sh`: YAML beside Python's.

## BSD

FreeBSD runs no program from memory: `fexecve` of a `memfd` is EBADF there (14.5). So the launcher maps the program's parts to their addresses itself and jumps to its start (`tools/pack/become.h`); it's linked for another address, and stays. It has no C library (`tools/pack/freebsd.c`): with FreeBSD's it was 685 KB instead of 65. Linux could start that way too, without `vm.memfd_noexec` in the way; not tried.

NetBSD 11.1 on x86-64: compiles, starts and speaks TLS; 22.1 MB, 4.1 as `.tar.xz` (no launcher, it is FreeBSD's only). The test suites didn't run there.

OpenBSD 7.9 on x86-64: Gerbil compiles with what is in `tools/gerbil-bsd.sh`, but our program doesn't link yet: `EVP_MAC_final` and others of OpenSSL 3 are undefined, as if the linker took the system's LibreSSL although `-L` names our library first (2026-12-26, not found out why). Its GCC wants `-nopie`, its `objcopy` breaks new libraries, and Gambit needs `ulimit -d unlimited`.

What is wrong in Gerbil v0.19 on a BSD, not reported there yet; `tools/gerbil-bsd.sh` corrects each before compiling:

- `std/net/ssl/libssl.ss` includes `<arpa/inet.h>` only: no `AF_INET` and no `struct in6_addr` there. It needs `<sys/socket.h>` and `<netinet/in.h>`.
- `std/os/sockaddr.ss` and `socket.ss` pass the length of the family's address on macOS only: NetBSD refuses to connect (EINVAL).
- `std/os/sockopt.ss` wants `struct ip_mreq_source`, which NetBSD and OpenBSD lack.
- `src/build/build-bach.ss` and `src/gerbil/compiler/driver.ss` link with `-ldl` on OpenBSD, which has none, and without `-lpthread`.
- `./configure --disable-sqlite`, everywhere: `std/ensemble/client/util` wants `std/ensemble/ucan/context`, which is compiled with SQLite only.
- OpenBSD: finding the dependencies of the standard library takes more than 4 GB in one process, which is root's limit (`ulimit -d`).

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
