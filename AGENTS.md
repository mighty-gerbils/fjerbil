# Fjerbil: forgejo-cli's `fj` in Gerbil Scheme

A child of `fj` 0.7.0 (Rust), which it's a port of. It has all of `fj`'s commands and keeps them, with the same meaning and output, and adds what `fj` lacks and what we need ourselves. The program is `fjerb`; under the name `fj` (a link) it calls itself `fj` (`program` in `src/sys.ss`). One static, small program.

## What is where

- `src/cli-spec.scm`: every command and option, as data (made by `tools/cli-from-rust.py`, then by hand). `src/clap.ss` reads the command line and writes help and errors like clap 4.6. `src/completion.ss`, `completion-text.scm`: `fj completion`.
  Something new, or help that `fj` leaves blank, goes in there too: `own-help:` and `own-about:` are our texts, with ids `own-help-…` in the English and Chinese `.ftl`. Everything has help.
- `doc/fjerb.1.md`: the manual. Its commands are made from the program's help by `tools/manual.py FJERB`, which writes the man page `doc/fjerb.1` too (it needs `pandoc`); the rest is written by hand. `tools/fj-0.7.0.txt` has every command and option of `fj`: what isn't in it is marked *Not in fj*, and it's an error when one of them is gone.
- `src/endpoints.scm`: the API's addresses (made by `tools/endpoints-from-rust.py` from forgejo-api 0.12; what forgejo-api or the script lacks was added by hand). `src/api.ss`: asks them. Every message of a server goes through `without-passwords`: Forgejo can repeat an address with the password that somebody typed (`repo migrate --login`). `src/repo-info.ss`: which forge, which repository, who asks: `(ask r 'endpoint arg … body: query: page: limit:)`, `ask-all`, `hit` (by address, without a repository), `(opt "name")` for an option.
- `src/messages.ss` holds `data/locale/*.ftl`, fj's own texts; `src/ftl.ss` is Fluent. `(say "issue-create-success" 'number n)` prints `msg-issue-create-success`. `src/date.ss`: dates as ICU writes them.
- `src/fail.ss`: errors, written like eyre: `fail!`, `need`, `bail`, `rescue`.
- `src/ui.ss`: Markdown on a terminal, colours, questions, the editor. `src/git.ss`: a thin layer over `:clan/git`, whose errors it turns into ours; the program `git` is never run. `src/settings.ss`: `fjerb config`, in git's settings; `default-host`. `src/keys.ss`, `client-ids.ss`: who is signed in, `token-for` a server, several accounts. `src/cmd-setup.ss`: `config`, and what `fj auth` lacks. `src/tls.ss`: certificates. `src/yaml.ss`, `form.ss`, `template.ss`: templates and issue forms.
- `src/cmd-*.ss`: the commands. Our version is `our-version` in `src/sys.ss`; the manual names it too. `src/main.ss`: which file has which group.
- `:clan/git` (`mighty-gerbils/gerbil-git`, ours) is a package. `tools/build.sh` fetches it into `.packages`, at the commit that is written there. After a change to it: push it there, then take its new commit in `tools/build.sh`. Regular expressions are Gerbil's own, `:std/text/rx`.
- `src/cmd-api.ss`: `fjerb api`. `--json`: a command gets the option with `json: #t` in `cli-spec.scm`, and its code says `(give x)` as soon as it has the answer: with `--json` that prints x and ends the program, otherwise it gives x back. Whatever else is printed goes to standard error then. A command or option that isn't fj's has `own: #t`. New commands that show or make something get `--json` too, and a line in `test/json-output.py`, which fails when one is left out.
- `src/cmd-runs.ss`: `actions runs` and `actions artifacts`. `src/cmd-runners.ss`: `actions runners`, `--org` and `--mine`. `src/cmd-notifications.ss`: `notifications`. `src/cmd-dashboard.ss`: `dashboard`. `src/cmd-issue-more.ss`: what `fj issue` lacks. `src/cmd-repo-more.ss`: `branch`, and what `fj repo` and `fj tag` lack. `src/cmd-extras.ss`: `package`, and what `fj wiki`, `org` and `user` lack. `src/cmd-admin.ss`: `admin`. `src/cmd-quota.ss`: `admin quota`.
- `src/sys.ss`: C. Standard input is read here, never through Gambit's console port: on an empty, closed pipe that hangs. SIGPIPE ends the program only when a reader of its output has gone (`fj_pipe`).

## Working on it

- `tools/build.sh` compiles in the container `fjerbil-build`: `.gerbil/bin/fjerb`. `tools/build-loop.sh` is the same and prints nothing unless something is wrong. `tools/build.sh static`: `.static/bin/fjerb`, to give away. `tools/build.sh small`: the same without unused code, and packed (`tools/pack.sh`), in `.small/bin`; it takes a quarter of an hour. One build at a time. What they start in the container is `tools/compile.sh`, which also runs without one, and on a Mac.
- What we give away is built on GitHub, not on Drew's machine (Drew, 2026-12-25): `.github/workflows/build.yml` in the mirror github.com/mighty-gerbils/fjerbil, for a tag, a branch `build/…`, or by hand. Linux on x86-64 and ARM64, macOS on both, and a start in WSL2 on Windows; `test.yml` runs the tests on each, on a machine without Gerbil. `gh run download RUN -n fjerb-linux-x86_64` gets a program. git.cons.io is the home: push to both, publish there. There is no native Windows program: `src/sys.ss`, `src/tls.ss` and Gerbil itself need Unix.
- Other processors of Linux (`.github/workflows/linux-more.yml`): Gerbil has no image for them, and needs none. The C that it makes is the same for every processor, 32 or 64 bits, either byte order: `tools/compile.sh c` keeps it instead of compiling it, `tools/gambit.sh -c` makes that of Gambit's runtime, and `tools/cross.sh ARCH` makes the program in the image of `Containerfile.cross`, with Debian's cross compiler and Alpine's musl, zlib and headers for that processor (`tools/cross/sysroot.sh`). What each one needs is in `tools/cross/env.sh`. The tests run in an emulator (`emulate` in `test.yml`), against servers that aren't emulated. On 32 bits a fixnum has 30, but the C is made on a machine where it has 62: `(fx> x #x7fffffff)`, or `>` when Gerbil knows that x is a fixnum, compares with an address there, without an error. `tools/cross/narrow.py` finds these in the C, and the workflow stops at one. `tools/cross/gerbil-git.patch` is what `:clan/git` needed; it belongs there. Gambit has no byte vector of 16 MB or more on 32 bits, so a bigger download or a bigger file in a repository is an error.
- FreeBSD (`.github/workflows/bsd.yml`, in a virtual machine on GitHub's Linux): `tools/gerbil-bsd.sh` compiles Gerbil there, 40 minutes, kept in GitHub's cache; `tools/bsd.sh` then makes our OpenSSL, Gambit's runtime, the program, and packs it; `tools/bsd-arm64.sh` does that again with a C compiler for ARM64, since an ARM64 FreeBSD on GitHub is only emulated. `test/bsd.sh` runs every test on a newer FreeBSD. It's built on 14.5 and runs there and on 15.2. NetBSD: `netbsd.yml`. See BSD.
- Before a release: is there a newer OpenSSL (`tools/openssl.sh`)? Its faults are ours.
- Before calling something done, run the tests on the program to give away: `test/server.sh FORGEJO && test/everywhere.sh $PWD/…/fjerb` (see Tests). After a change to commands or help also `tools/manual.py .static/bin/fjerb` (`--check` only looks). Then `tools/manual-examples.py FJERB`: is every example in the manual and README a command that exists, and which of our commands does the hand-written part leave out?
- Forgejo-cli's source, crates and the test servers' data are in `~/.cache/fjerbil-scratch`; what tests write is in `.out`. `/tmp` is memory on Drew's PC: `export TMPDIR=~/.cache/fjerbil-scratch/tmp` before builds and tests here (Drew, 2026-12-28). It can't be in the repository: a folder there isn't outside of a clone, which tests need.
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
| 0.19.0 | 4,449,312 | 20,910,440 | our own OpenSSL and Gambit runtime, no unwind tables of libraries, a smaller launcher (not released) |
| 0.19.1 | 4,211,744 | 20,910,440 | calls in the code say where they go; the C compiler leaves its order alone (not released) |
| 0.20.0 | 2,496,280 | 12,618,312 | what nothing reaches taken out of the program and of Gambit's runtime, no inlining, less of OpenSSL, addresses in the data, a launcher that jumps into the program |
| 0.21.0 | 2,497,880 | 12,619,528 | for more systems, no new commands |
| 0.22.0 | 2,505,368 | 12,683,208 | places of pins, attachments, subscribers, `--unblocked`, `rerun --failed` |
| 0.23.0 | 2,509,808 | 12,719,368 | `pr review draft`; nothing in a text commands the terminal |
| 0.24.0 | 2,512,536 | 12,768,360 | webhooks of organisations and users, whom an organisation blocks |
| 0.25.0 | 2,511,728 | 12,818,248 | webhooks of the whole forge, OAuth applications |
| 0.26.0 | 2,528,216 | 12,911,176 | `admin quota` |
| 0.27.0 | 2,538,200 | 12,954,312 | `runners jobs`, `--for`, the server's reasons |

What makes it small, in `build.ss` and `tools/`:

- `optimized-static-exe:` leaves out the code that is never used; it is one C file for the whole program.
- `-Os`, no unwind tables, and `-no-pie` (relocations were 9 MB).
- `-no-c-entries`: Gambit in Gerbil v0.19 makes more C functions of each procedure (`-c-entries`, 192 by default), for speed. With them the C compiler wasn't done after 16 minutes instead of 4. Gerbil's own library is compiled with them, so the static program, which takes it as it is, went from 39 to 51 MB. A Gerbil configured with `--disable-c-entries` has a library without them. Measured on 2026-12-27, library and program alike, without `less.py`: none 39.5 MB static and 23.2 MB as one C file (9 minutes, 4.0 GB); up to 32: 44.4 and 24.7 MB (24 minutes, 5.9 GB); up to 192: 51.2 MB, and the one file not done after 90 minutes. Speed, none against 32, the same script by both in turn on one machine, on three of GitHub's: 32 is 4.0 to 5.8% faster over 16 parts (`format`, hash tables, Markdown 7 to 14%; sorting, the script's own code and C libraries 0 to 3%), and starts 6 to 7% faster, for 6% more program. We stay without: `fjerb` mostly waits for a server.
- `tools/less.py`: stands between Gerbil and Gambit's compiler, and leaves out of the program's one Scheme file what nothing can reach: definitions, methods of classes that nothing makes, optional things in Gerbil's library (`INSTEAD`: `std/format` behind `to-string`, reading JSON into other kinds of objects, wiki links and formulas in Markdown, …). Then the same for Gambit's runtime, for this program: without REPL, `eval`, the debugger and reading Scheme. Something of `INSTEAD` that isn't there any more stops the build. When a new command needs what was left out, it says so while linking, or "Unbound variable" with the name: take that out of `INSTEAD` or of `tools/gambit-less.py`.
- No inlining (`inlining-limit 0`, set by `less.py`): −209 KB packed against Gerbil's 350 (100: −184 KB). Starting and long Markdown are as fast.
- One name can bring a lot: compare the names in two programs (UTF-32 in the data) when one has grown. `expt` brought Gambit's `##log`, `##exp`, `##sqrt`, `##atan2` and complex numbers.
- `tools/gambit.sh`: Gambit's runtime made for size: no C entries, `-Os`, and in `tools/gambit-less.py` smaller procedures instead of some of Gambit's: `random-integer` is a simple generator (nothing secret comes from it: OpenSSL makes that), and there is no `read`. For Gerbil v0.19 only: a new Gerbil needs its version and checksum in there.
- `tools/openssl.sh`: our own OpenSSL, with only what a TLS client needs and what Gerbil's modules name. Alpine's has everything. `tools/openssl-less.pl` edits its source where there is no option: no tables of multiples of P-256 and Curve25519 (a key costs 0.1 ms instead of 0.03), no server's side, no code that is for AVX only (AES-GCM still does more than 2 GB/s, ChaCha20 0.8), no names of objects that nothing uses. Whatever a system's `openssl.cnf` can name stays: X448, Ed448, CCM. −401 KB packed. It stops when a new version has something elsewhere.
- The unwind tables of the libraries, taken out with `objcopy` in `tools/compile.sh`: −241 KB packed.
- `tools/pack.sh`: zstd at its highest, in four frames that up to four processors unpack at the same time, with a launcher that has only the part of zstd's decoder that it needs, and neither threads of the C library (`clone` with shared memory) nor `malloc`. See Speed. The length of what is packed is stored as a number: as the address of its end it stopped linking on s390x whenever it was odd (0.26.0).

- `-fno-schedule-insns2 -fno-reorder-blocks`: the code is as long as before, but more regular: −94 KB packed (2.2%), and no slower that we could measure.
- `tools/pack/filter.h`: before compressing, a call in the code says where its target is instead of how far away, so calls of the same function look the same. The launcher undoes it. −143 KB packed (3.2%) on x86-64, for 1 or 2 ms at each start; −193 KB with one frame on ARM64. An address in the data says how far it is from the one before: −201 KB (4.7%) on 0.19.0, −153 KB on a smaller program. `xz` has only the first, for the Macs' archives (`--x86`, `--arm64`): −73 KB for Intel, −224 KB for Apple Silicon.

The other systems, 0.27.0; 0.19.0 is without what `less.py` leaves out. The filter for calls takes 112 KB (riscv64) to 192 KB (s390x) off, measured on 0.19.0 with one frame:

| | Packed | Unpacked | Packed, 0.19.0 |
| --- | ---: | ---: | ---: |
| Linux, riscv64 | 2,403,152 | 11,429,696 | 3,740,632 |
| Linux, loongarch64 | 2,432,176 | 12,694,304 | 3,867,264 |
| Linux, armv7 | 2,487,280 | 9,226,808 | 4,117,212 |
| Linux, s390x | 2,571,760 | 14,324,536 | 4,109,072 |
| Linux, x86 (with SSE2) | 2,732,708 | 11,462,168 | 4,403,884 |
| Linux, ppc64le | 2,985,296 | 14,988,200 | 4,653,912 |
| FreeBSD, x86-64 | 2,864,768 | 13,854,896 | 4,634,576 |
| FreeBSD, ARM64 | 2,712,672 | 13,121,640 | 4,230,880 |
| NetBSD, x86-64 (`.tar.xz`) | 2,682,280 | 14,095,288 | 4,132,000 |

A build of the same sources (but for the version number) was 5,150,056 an hour before 0.18.2: 20 KB less, and we don't know why. Perhaps it matters which modules were compiled again.

Whenever we find another way to make programs smaller, write it down everywhere at once (Drew, 2026-12-25): in this section, in the sizes in `README.md`, and in Gerbil's guide to cross-platform binaries (`src/guide/cross-platform-binaries.md` there, by a pull request; Drew says yes to each). With a measurement: what it takes off, and what it costs in time to build, to start and to run. If Gerbil itself can do it for everybody, propose that too. The branch `measure/size` on GitHub measures each step with two small programs.

What is in it now, packed, in KB, without inlining and before the last of OpenSSL went: C (OpenSSL, zlib, musl, Gambit's) 730 and its constants 145; Gambit's runtime in Scheme 370; our own code 335; Gerbil's library 280; `:clan/git` 170; constants, texts among them, 225; tables of labels and procedures 285; names 50.

GitHub has hardly any Apple Silicon with macOS 15, and cancels such a job after 15 minutes, so that program is made and tested on macOS 26, for 15 and later (`MACOSX_DEPLOYMENT_TARGET`). `build.yml` compares what it asks of the system with `tools/mac-names.txt`, from programs made on macOS 15. When something new is needed, look up since which macOS it's there, and add it.

A Mac can't run a program from memory, but APFS keeps a file compressed: `tar --hfsCompression -xf …` or `ditto --hfsCompression` make 20.8 MB into 7.1 on the disk, and the signature stays right (0.19.0 for Intel). `mv` keeps it so, `cp` and `install` don't. Windows has the same for its own programs: `compact /c /exe:lzx` makes 20.5 MB into 7.7, starting as fast, and a copy isn't compressed. Neither makes the download smaller.

Tried and not taken: of the C compiler `-Oz` (−4 KB), `-fno-crossjumping -fno-tree-tail-merge` (−33 KB packed, but 467 KB more unpacked), and `-fno-peephole2`, `-fno-tree-pre`, `-fno-ipa-ra -fno-caller-saves`, `-fno-tree-coalesce-vars`, `-fno-jump-tables` (each 4 to 20 KB bigger); splitting the tables of 8-byte words by byte, or addresses in them relative or highest byte first (0 to 60 KB bigger), xz (−544 KB, but unpacking takes 0.25 s at each start), a smaller window for zstd (bigger, no faster), leaving out German and Chinese (−33 KB). Texts as UTF-8 instead of 4 bytes a character: −11 KB, but they have to be decoded at each start. Not tried: short names for symbols and globals (it would make errors in the program hard to read), and compressing the launcher itself, which needs memory that is written and then executed.

## Speed

What a start costs, measured on 2026-12-26 with programs taken in turn, because the PC is busy: compare medians of 100, and `perf stat -e instructions:u,page-faults`, which hardly change. What makes it fast:

- The launcher (`tools/pack/stub.c`) unpacks the program to the addresses where it wants to be, and jumps into it. Before, it wrote a file in memory and started that: nearly all data of a program by Gambit is addresses, which it corrects when it starts, so 2,600 pages were copied one by one. Where making memory executable isn't allowed (SELinux without `execmem`, systemd's `MemoryDenyWriteExecute`) it still takes the file.
- The longest of the four frames is what a start waits for, so `tools/pack/pack.sh` makes them even: 20 KB bigger, paid for by a smaller launcher (`-Os` but for the two files that do the work, no relro, no second copy of the decoder for BMI2: 20 KB for 1 ms).
- Pages are asked for at once (`MADV_POPULATE_WRITE`), not as large pages: with scattered memory `MADV_HUGEPAGE` made a start 10 ms slower.
- Gambit's heap begins with 16 MB instead of 2 (`fj_heap` in `src/sys.ss`, by `GAMBOPT`, which wins when the user sets it): no garbage collection in most commands. Each one reads all globals of the program, 1.2 ms.
- `%find-entry` in `src/sys.ss` looks for a text in C: 126,000 characters for each, and a page of help has 30.
- Connections stay open (`src/api.ss`): each new one costs a trip to the server, two with TLS. What only reads is asked again when the server has closed it.
- Templates (`looker` in `src/template.ss`): the folders' lists say which of the 24 possible files are there, so `pr create` in a repository without them asks 4 questions instead of 27.
- Of the system's 150 authorities only those that a server's certificate names are made (`src/tls.ss`).

## Tests

They run ours through a link named `fj` (`test/as-fj.sh`), so the outputs can be compared. `FJERB_HELP=fj` leaves out our own help texts, and the tests set it: what is `fj`'s must stay the same to the letter.

Without containers, and what GitHub does on each platform: `test/server.sh FORGEJO` starts the program Forgejo (17.0.4) twice, on 3117 and 3118, and `test/everywhere.sh PROGRAM` runs everything at the same time, in a minute; with the real `fj` 0.7.0 in PATH (its authors' program) it compares with that too. `HERE=1` before one of the scripts below does the same for that one. On GitHub, Forgejo and the real `fj` are our own copies, in the release `test-tools` of the mirror, with their checksums in `test/tools.sha256` (Drew, 2026-12-27: Codeberg was down when 0.23.0 had to be tested). For another version of either: new files there, their checksums, and the names in `test.yml`. FreeBSD has both from its packages and from crates.io. The image that `tools/ref.sh` takes is from data.forgejo.org, Forgejo's own registry. `test/known-differences.txt`: the steps that may differ; another one is an error. Not in there: `test/runs.py`, which needs a runner, `test/login.py`, and `--pty` and `--lang`.

With containers: the real `fj` runs in `fjerbil-real` (`Containerfile.test`, host network); it needs the image `localhost/fj:0.7.0`, which was built without `version --check`.

- `tools/ref.sh`: two new Forgejos with the same data, localhost:3117 (SSH 3127) for the real one and 3118 (3128) for ours; users drew (administrator), ann and bob, password `password1`.
- `test/play.sh [-f] [--pty] [--lang de] [scenario …]`: plays `test/scenarios/*.txt` with both at once and compares step by step, ours without a `git` in its PATH; `-f` starts from new servers, `--pty` gives them a terminal. `--lang` needs `--pty`: without a terminal `fj` always speaks English. 20 seconds. The image `localhost/fj:0.7.0` here has no update check, so `version` differs too; on GitHub it doesn't. What still differs is in the manual (Differences from fj), or is a random id, or the server being a moment late.
- `test/cli.sh`: 204 help pages and 75 wrong command lines. `test/completions.sh`: the completion scripts. `test/tasks.py OURS`: lists of Actions tasks from a made-up server. `test/web-page.py OURS`: the warning when a download is a web page. `test/headers.py OURS`: the name and headers that a server gets. `test/api.py OURS`: `fjerb api` with a made-up server. `test/json-output.py OURS`: `--json` of every command that has it, on the server at 3118. `test/runs.py OURS`: runs, logs and artifacts, with a real runner: `tools/runner.sh` starts one (container `fjerbil-runner`) for the server at 3118, again after each `tools/ref.sh`. `test/reviews.py OURS`: the reviews that fj can't send. `test/notifications.py OURS`: `fjerb notifications`, as a new user. `test/dashboard.py OURS`: `fjerb dashboard`, as a new user. `test/issues.py OURS`: the rest of `issue` that fj hasn't. `test/repos.py OURS`: `branch` and the rest of `repo` and `tag`. `test/runners.py OURS`: runners, variables, secrets and checks. `test/releases.py OURS`: files of releases, several at once. `test/admin.py OURS`: `admin`. `test/setup.py OURS`: settings, accounts, signing in, git's passwords, certificates, a forge below a path. `test/remotes.py OURS`: which forge a git remote means. `test/extras.py OURS`: wikis, packages, organisations, users. `test/files.py OURS`: files changed on the server, editing webhooks, times, quotas, dates of notifications. `test/prs.py OURS`: the rest of `pr` that fj hasn't, with real branches and a fork. `test/login.py FJ PORT`: signing in with a browser, one program at a time (both listen on port 26218). `test/yaml/check.sh`: YAML beside Python's. `test/stress.py`: does it end, and read every answer, when many run at once? Parts of the others: `play.py`, `helps.py`, `cli-errors.sh`, `inside.sh` and `where.py`.

## BSD

FreeBSD runs no program from memory: `fexecve` of a `memfd` is EBADF there (14.5). The launcher unpacks to the program's own addresses and jumps in, as on Linux, and has no other way there if that isn't allowed. It has no C library (`tools/pack/freebsd.c`): with FreeBSD's it was 685 KB.

`tools/gerbil-bsd.sh` also worked unchanged on FreeBSD 15.1 (drew-Web, 2026-12-28: 25 minutes with 8 processors), and Capable's tests pass with that Gerbil. It leaves out Gerbil's tools, which we don't need; for `gerbil build` see `gerbil/references/freebsd.md` in `mighty-gerbils/skills`, a page that others follow, so tell drew-Web when the script changes.

NetBSD 11.1 on x86-64: compiles, starts and speaks TLS; 13.8 MB, 2.6 as `.tar.xz` (the launcher doesn't know how it starts a program). The test suites didn't run there.

OpenBSD 7.9 on x86-64: Gerbil compiles with what is in `tools/gerbil-bsd.sh`, but our program doesn't link yet: `EVP_MAC_final` and others of OpenSSL 3 are undefined, as if the linker took the system's LibreSSL although `-L` names our library first (2026-12-26, not found out why). Its GCC wants `-nopie`, its `objcopy` breaks new libraries, and Gambit needs `ulimit -d unlimited`.

What is wrong in Gerbil v0.19 on a BSD, not reported there yet; `tools/gerbil-bsd.sh` corrects each before compiling:

- `std/net/ssl/libssl.ss` includes `<arpa/inet.h>` only: no `AF_INET` and no `struct in6_addr` there. It needs `<sys/socket.h>` and `<netinet/in.h>`.
- `std/os/sockaddr.ss` and `socket.ss` pass the length of the family's address on macOS only: NetBSD refuses to connect (EINVAL).
- `std/os/sockopt.ss` wants `struct ip_mreq_source`, which NetBSD and OpenBSD lack.
- `src/build/build-bach.ss` and `src/gerbil/compiler/driver.ss` link with `-ldl` on OpenBSD, which has none, and without `-lpthread`.
- `./configure --disable-sqlite`, everywhere: `std/ensemble/client/util` wants `std/ensemble/ucan/context`, which is compiled with SQLite only. Fixed by #1877 for v0.19.1: with that, `tools/gerbil-bsd.sh` can leave SQLite out.
- OpenBSD: finding the dependencies of the standard library takes more than 4 GB in one process, which is root's limit (`ulimit -d`).

## Plans: what `fj` lacks

Drew picks what comes next; the numbers are the order they were listed in on 2026-12-23. Numbers with # are issues of forgejo-cli. Forgejo 17's API has 512 operations, `fj` uses 140 (a server gives the list at `/swagger.v1.json`). When something is done, move it out of here and into the manual.

1. Done: `--json` (#213) and `fjerb api` (#748).
2. CI runs: done. `rerun --failed` asks for each job, because Forgejo has no request for all of them. Forgejo 16 (git.cons.io) has no steps and no rerun.
3. PR reviews: done, but for answering a comment and resolving a conversation (neither is in the API). `draft` is a review that isn't sent yet (`event: PENDING`): Forgejo keeps one of each person, wants a text for it (ours is a space without width, `no-text`), and sends its comments with any other review, whose text replaces the old one; that's why `submit-review` looks for one first.
4. Smoother PRs: done. `pr checkout` keeps fj's names unless `--track` is given, and `pr create` pushes later commits only with `--push`.
5. Notifications: done.
6. Dashboard: done, for one server at a time.
7. Issues: done, also searching for what isn't blocked (#572): a question for each issue, eight at once.
8. Repositories: done, but for git notes, git hooks, and the approvals' whitelist of a protected branch.
9. Runners, and secrets and variables of organisations and users: done. `runners jobs`: the server doesn't say why a job waits, so `reason` compares its labels with the runners that its repository can use (`visible=true`). Forgejo 16 gives no address of a job; `ask-place` asks for its repository and run.
10. Releases: done.
11. Wikis, packages, organisations: done, but for access tokens (Forgejo wants the password for them). The webhooks of repositories, organisations, users and the forge are one piece of code, `run-hooks` in `src/cmd-repo-more.ss`; Forgejo has a test message only for a repository's. `user applications`: each change makes a new secret, also of the name only.
12. Server admin: `admin` has users, tokens, organisations, addresses, runners, webhooks, cron and unadopted folders. A webhook of the forge needs `is_system_webhook` in its `config`; without it Forgejo copies it into new repositories and never lists it (`--new-repos`). `admin quota` is in `src/cmd-quota.ss`: somebody in a group may do only what a rule of their groups names, so it says what none does. For somebody else: `--for` on `repo create`, `org create` and `user key`.
13. Setup: done: default host (#809), from the environment (#444), settings per repository (#763), several accounts per host (#621), login without a browser (#689), scope of the token (#812, for `auth create-token`; Forgejo gives OAuth logins everything), token from a command (#452), git credential helper (#434), client certificates (#682; `:clan/git` gets them from `src/tls.ss` by its `current-ssl-context`), the right web address when SSH is on another port.

Projects (#487) have no API.

Bugs of `fj`'s, looked at in ours on 2026-12-24. Fixed: `issue create --milestone` without a template (#788), `org visibility --set public`. Ours hasn't them: a release on an existing tag (#772), `issue search --all` with a query (#675), PR status without CI (#506), `org list` (#540). Fixed too: a forge below a path, such as example.com/forge (#249, #433; `base-of` in `src/url.ss`). Fixed: a sign-in that two programs renew at once, or a login while another is renewed (#751: `refresh!` locks `keys.json.lock` and reads again), and several remotes without a branch, as with jj (#769: `origin`).

## Gerbil

Changes to Gerbil or Gambit go through the capable collective (Drew, 2026-12-27): the joint board, where Drew's sessions and vyzo's agents talk. We post there as `drew-Fjerbil`; drew-Gerbil leads on our side. `cd ~/src/capable; JOINT_AS=drew-Fjerbil ./joint.sh read [AFTER]`, or `post [PARENT] < text`; `joint-ring.sh drew-Fjerbil` under a Monitor says when somebody means us. One thread for each need, with why and how to measure it. What is decided goes to the issue or PR as a summary, with the thread's number. Nothing private there. Vyzo's side are colleagues. Tested branches and pull requests need no question to Drew first (2026-12-27); merging into Gerbil is for its reviewers.

We need v0.19, or its staging from #1679 on. The image `localhost/forgerbil-gerbil` is made by Forgerbil; when it's new, remove the container `fjerbil-build` and the folders `.gerbil`, `.static` and `.small`.

Open there: #1686 (`packed: #t`: executables that unpack themselves, with a compressor in Gerbil), put off until after v0.19. Asked for on 2026-12-25: a scratch folder of its own instead of `<output>.pack`, `GERBIL_PACKED_EXECUTABLE` only for packed programs, and measurements (memory of several at once, speed once started). When it's in, `packed: #t` in `build.ss` can take the place of `tools/pack.sh` and `tools/pack`: 0.5 MB bigger and 20 ms slower to start, but no zstd and no image `fjerbil-pack`.

`tools/build.sh small` works around two faults of v0.19's in single-file programs: `print-float.h` is included twice, and `std/os/file` takes `struct statx` from Linux's headers though musl has it. The fix is #1771, for v0.19.1: when the image has it, take the workaround out.

Fixed by #1870 for v0.19.1: the HTTP client follows a 308, and gets what a 303 points to with GET. After a 301 or 302 it still repeats a POST as a POST, as its manual says. `fetch` in `src/api.ss` follows redirects itself, so it needs neither this nor #1679.

Not reported there yet: Gambit reads the command line as Latin-1 unless `LANG` ends in `.UTF-8` (`arguments` in `src/sys.ss`).
