#!/usr/bin/env gxi
;;; :std/git, as it is in Gerbil's branch std-git, for a Gerbil that doesn't have it yet
(import :std/build-script)
(defbuild-script
  '("git/error" (gxc: "git/native" "-ld-options" "-lz") "git/object" "git/config" "git/pack" "git/repository" "git/history"
    "git/index" "git/pattern" "git/worktree" "git/address" "git/credentials" "git/transport" "git/remote" "git"))
