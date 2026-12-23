#!/usr/bin/env gxi
;;; build.ss compile: .gerbil/bin/fjerb, for this machine's libraries. FJERBIL_STATIC=1: one file that needs nothing, to give away; =small: without the code it never uses.
(import :std/build-script)
(def modules '("src/text" "src/sys" "src/style" "src/date" "src/messages" "src/ftl" "src/types" "src/clap" "src/fail" "src/url" "src/json" "src/api" "src/git" "src/client-ids" "src/keys" "src/repo-info" "src/ui" "src/yaml" "src/form" "src/template" "src/cmd-repo" "src/cmd-small" "src/cmd-release" "src/cmd-issue" "src/cmd-pr" "src/cmd-user" "src/cmd-org" "src/cmd-auth" "src/completion"))
(def how (getenv "FJERBIL_STATIC" #f))
(defbuild-script
  (append modules (list (if how
    [(if (equal? how "small") optimized-static-exe: static-exe:) "src/main" bin: "fjerb" "-cc-options" "-Os -fno-pie -fno-asynchronous-unwind-tables -fno-unwind-tables" "-ld-options" "-no-pie"]   ; no pie: its relocations are 9 MB
    '(exe: "src/main" bin: "fjerb" "-cc-options" "-O0")))))   ; -O0: the C compiler takes most of the time
