# Fjerbil

[forgejo-cli](https://codeberg.org/forgejo-contrib/forgejo-cli)'s `fj` in [Gerbil Scheme](https://git.cons.io/mighty-gerbils/gerbil): a port of `fj` 0.7.0, the command line for [Forgejo](https://forgejo.org). The program is called `fjerb`, so both can be installed.

- **The same commands.** Every command and option of `fj` 0.7.0, with the same help, output, errors and exit codes, in English, German and Chinese.
- **The same files.** It reads and writes `fj`'s own `keys.json` and `client_ids`: if you are signed in with `fj`, you are with `fjerb`. A program or link named `fj` calls itself `fj`.
- **One file.** A static program for Linux on x86-64 that needs no libraries. It does the git work itself, so `git` needn't be installed. `ssh` and `gpg` are used by the commands that need them.
- **Checked against the original.** The tests do the same things with the real `fj` and with this one, each on its own Forgejo, and compare every answer.

## Build

You need Linux, `podman` and the image `localhost/forgerbil-gerbil` (Gerbil from source on Alpine), made by [Forgerbil](https://git.cons.io/mighty-gerbils/forgerbil)'s `Containerfile.gerbil`.

```sh
tools/build.sh static      # three minutes
cp .static/bin/fjerb ~/.local/bin/
```

That is 35 MB. `tools/build.sh small` takes a quarter of an hour and 8 GB of memory, and leaves out the code that is never used: `.small/bin/fjerb` is 20 MB, and `.small/bin/fjerb-packed` 4.5 MB. The packed one unpacks itself into memory each time it starts, which takes a few hundredths of a second; it needs a Linux that allows running programs from memory (`vm.memfd_noexec` below 2, as is usual). The image for it: `podman build -t localhost/fjerbil-pack -f Containerfile.pack`.

Then as with `fj`: `fjerb auth login`, `fjerb repo view`, `fjerb issue search`, `fjerb completion bash`.

HTTPS needs the system's list of certificates; `SSL_CERT_FILE` names another one.

## What differs from fj 0.7.0

Better, on purpose:

- Where `fj` crashes, this doesn't: `user following`, `user followers` and `user repos` of somebody else, a missing file for `repo edit --avatar`, some lines of `user activity`, issue forms with fields that only show in the result, `issue block` and `issue depend` in Chinese when it can't tell the repository.
- `actions variables create` says that a variable exists, and `--force` replaces it. `fj` stops with a 409 both times.
- `repo create --push --ssh` pushes. `fj` creates the repository, then fails to push.
- The editor always gets the text. `fj` now and then opens it on an empty file, before the text is written.
- An issue form takes negative numbers, and keeps what you typed as it is instead of putting backslashes in it.
- No `Location: src/….rs` under errors.
- `release asset download` warns when the server sent a web page instead of the file, as a check for bots does. `fj` saves the page and says nothing.
- `fj` needs the program `git` for a password over HTTPS. This asks git's credential helpers itself.

Other words, same meaning: errors about the network, TLS, broken JSON or YAML, and git work that fails (`fj` has libgit2, this has `:std/git`). For SSH addresses this runs `ssh`, so `~/.ssh/config` counts in full.

`fj`'s other quirks are kept for now. `fjerb version` says 0.7.0, the version it does the work of.

## Working on it

[AGENTS.md](AGENTS.md) says what each file does, how the tests work, and the traps.

## License

MIT or Apache-2.0, as you like, the same as forgejo-cli, whose messages and behaviour it ports. The fixed parts of the completion scripts are clap_complete's (MIT or Apache-2.0). Fjerbil is not made or endorsed by the forgejo-cli or Forgejo projects.
