#!/usr/bin/env gxi
;;; build.ss compile: .gerbil/bin/fjerb, for this machine's libraries. FJERBIL_STATIC=1: one file that needs nothing, to give away; =small: without the code it never uses.
(import :std/build-script)
;; what these include: they are compiled again when it changes
(def (including file . inputs) [gxc: file [extra-inputs: inputs]])
(def modules `("src/text" "src/sys" "src/style" "src/date" ,(including "src/messages" "data/locale/en-US.ftl" "data/locale/de-DE.ftl" "data/locale/zh-Hans.ftl") "src/ftl" "src/types" ,(including "src/clap" "src/cli-spec.scm") "src/fail" "src/url" "src/json" "src/git" "src/settings" "src/tls" ,(including "src/api" "src/endpoints.scm") "src/client-ids" "src/keys" "src/repo-info" "src/ui" "src/yaml" "src/form" "src/template" "src/cmd-repo" "src/cmd-small" "src/cmd-repo-more" "src/cmd-runs" "src/cmd-runners" "src/cmd-release" "src/cmd-issue" "src/cmd-issue-more" "src/cmd-notifications" "src/cmd-pr" "src/cmd-dashboard" "src/cmd-user" "src/cmd-org" "src/cmd-extras" "src/cmd-setup" "src/cmd-admin" "src/cmd-auth" "src/cmd-api" ,(including "src/completion" "src/completion-text.scm")))
(def how (getenv "FJERBIL_STATIC" #f))
(defbuild-script
  (append modules (list (if how
    [(if (equal? how "small") optimized-static-exe: static-exe:) "src/main" bin: "fjerb" "-no-c-entries" "-cc-options" "-Os -fno-pie -fno-asynchronous-unwind-tables -fno-unwind-tables" "-ld-options" "-no-pie"]   ; no pie: its relocations are 9 MB. No C entries: they copy the code of every procedure to each of its callers, for speed: a third bigger. See Size in AGENTS.md
    '(exe: "src/main" bin: "fjerb" "-cc-options" "-O0")))))   ; -O0: the C compiler takes most of the time
