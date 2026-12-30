# Fjerbil

[forgejo-cli](https://codeberg.org/forgejo-contrib/forgejo-cli)'s `fj` in [Gerbil Scheme](https://git.cons.io/mighty-gerbils/gerbil): a port of `fj` 0.7.0, the command line for [Forgejo](https://forgejo.org). The program is called `fjerb`, so both can be installed.

It's a child of `fj`: it has and keeps `fj`'s commands, and adds what they lack and what we need ourselves.

- **The same commands.** Every command and option of `fj` 0.7.0, with the same output, errors and exit codes, in English, German and Chinese, and the same help where `fj` has any.
- **The same files.** It reads and writes `fj`'s own `keys.json` and `client_ids`: if you are signed in with `fj`, you are with `fjerb`. A program or link named `fj` calls itself `fj`.
- **One file.** A static program for Linux (x86-64, ARM64, riscv64, armv7, x86, ppc64le, s390x, loongarch64), FreeBSD (x86-64, ARM64) and NetBSD (x86-64), that needs no libraries, and one for macOS that needs only the system's. In Windows the Linux one runs in WSL2. It does the git work itself, so `git` needn't be installed. `ssh` and `gpg` are used by the commands that need them.
- **What `fj` lacks.** `--json` for scripts and `fjerb api` for the whole API; runs, logs and artifacts of Actions, runners, and why a job waits; reviews with comments on lines; notifications and a dashboard; protected branches, webhooks, packages, quotas, and administration of a forge; several accounts, and settings per repository. The [manual](doc/fjerb.1.md) describes it all.
- **Checked against the original.** The tests do the same things with the real `fj` and with this one, each on its own Forgejo, and compare every answer.

## Install

Take a program from the [releases](https://git.cons.io/mighty-gerbils/fjerbil/releases):

```sh
# Linux; or arm64, riscv64, armv7, x86, ppc64le, s390x, loongarch64 instead of x86_64
install -m755 fjerb-linux-x86_64 ~/.local/bin/fjerb
# FreeBSD 14 or later; or fjerb-freebsd-arm64
install -m755 fjerb-freebsd-x86_64 ~/.local/bin/fjerb
# NetBSD 11
tar -xf fjerb-netbsd-x86_64.tar.xz -C ~/.local/bin
# macOS 15 or later, downloaded with curl; or fjerb-macos-x86_64.tar.xz
tar --hfsCompression -xf fjerb-macos-arm64.tar.xz -C ~/.local/bin
```

The ones for Linux and FreeBSD are packed, 2.4 to 3.0 MB. On a Mac, with `--hfsCompression`, the file system keeps the program compressed: 5 MB instead of 16 or 17. `cp` would write it out in full.

## Build

You need Linux, `podman` and the image `localhost/forgerbil-gerbil` (Gerbil v0.19 from source on Alpine), made by [Forgerbil](https://git.cons.io/mighty-gerbils/forgerbil)'s `Containerfile.gerbil`.

```sh
tools/build.sh static      # a few minutes
cp .static/bin/fjerb ~/.local/bin/
```

That is 51 MB. `tools/build.sh small` takes a quarter of an hour and 8 GB of memory, and leaves out the code that is never used: `.small/bin/fjerb` and, packed, `.small/bin/fjerb-packed`; what GitHub builds, with an OpenSSL and a Gambit runtime of our own, is 13.0 MB, and 2.5 packed. A small program is a goal: [AGENTS.md](AGENTS.md#size) has the size of each version. The packed one unpacks itself into memory each time it starts, which takes a few hundredths of a second; it needs a Linux that lets a program make memory executable, or start one from memory (`vm.memfd_noexec` below 2), as is usual. The image for it: `podman build -t localhost/fjerbil-pack -f Containerfile.pack`.

Then as with `fj`: `fjerb auth login`, `fjerb repo view`, `fjerb issue search`, `fjerb completion bash`.

HTTPS needs the system's list of certificates; `SSL_CERT_FILE` names another one.

## Manual

[doc/fjerb.1.md](doc/fjerb.1.md) describes every command, the files and the settings, and what differs from `fj`. `man doc/fjerb.1` is the same as a man page; to have it as `man fjerb`, copy `doc/fjerb.1` to `~/.local/share/man/man1/`.

## Working on it

[AGENTS.md](AGENTS.md) says what each file does, how the tests work, and the traps.

## License

MIT or Apache-2.0, as you like, the same as forgejo-cli, whose messages and behaviour it ports. The fixed parts of the completion scripts are clap_complete's (MIT or Apache-2.0). Fjerbil is not made or endorsed by the forgejo-cli or Forgejo projects.
