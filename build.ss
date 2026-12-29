#!/usr/bin/env gxi
;;; build.ss compile: .gerbil/bin/fjerb, for this machine's libraries. FJERBIL_STATIC=1: one file that needs nothing, to give away; =small: without the code it never uses.
(import :std/build-script)
;; what these include: they are compiled again when it changes
(def (including file . inputs) [gxc: file [extra-inputs: inputs]])
(def mac? (cond-expand (darwin #t) (else #f)))   ; no static libc there: the program needs the system's libraries, and is position independent
(def ssl (getenv "FJERBIL_SSL" #f))
(def modules `("src/text" "src/sys" "src/style" "src/date" ,(including "src/messages" "data/locale/en-US.ftl" "data/locale/de-DE.ftl" "data/locale/zh-Hans.ftl") "src/ftl" "src/types" ,(including "src/clap" "src/cli-spec.scm") "src/fail" "src/url" "src/json" "src/git" "src/settings" (gxc: "src/tls" ,@(if ssl ["-cc-options" (string-append "-I" ssl "/include") (if mac? ["-ld-options" (string-append "-L" ssl "/lib -lssl -lcrypto")] []) ...] []))   ; a Mac wants the libraries of each module
 ,(including "src/api" "src/endpoints.scm") "src/client-ids" "src/keys" "src/repo-info" "src/ui" "src/yaml" "src/form" "src/template" "src/cmd-repo" "src/cmd-small" "src/cmd-repo-more" "src/cmd-runs" "src/cmd-runners" "src/cmd-release" "src/cmd-issue" "src/cmd-issue-more" "src/cmd-notifications" "src/cmd-pr" "src/cmd-dashboard" "src/cmd-user" "src/cmd-org" "src/cmd-extras" "src/cmd-quota" "src/cmd-setup" "src/cmd-admin" "src/cmd-auth" "src/cmd-api" ,(including "src/completion" "src/completion-text.scm")))
(def how (getenv "FJERBIL_STATIC" #f))
(def small? (equal? how "small"))
(defbuild-script
  (append modules (list (cond
    ((not how) '(exe: "src/main" bin: "fjerb" "-cc-options" "-O0"))   ; -O0: the C compiler takes most of the time
    ;; No C entries: they copy the code of a procedure for each place where it can be entered, for speed. See Size in AGENTS.md
    (mac? [(if small? optimized-exe: exe:) "src/main" bin: "fjerb" "-no-c-entries" "-cc-options" "-Os" "-ld-options" "-Wl,-dead_strip"])
    ;; no pie: its relocations are 9 MB. OpenBSD wants a mark at each place where code jumps to, on newer processors, or nobtcfi; and its GCC looks in /usr/lib before LIBRARY_PATH
    (else [(if small? optimized-static-exe: static-exe:) "src/main" bin: "fjerb" "-no-c-entries" "-cc-options" "-Os -fno-schedule-insns2 -fno-reorder-blocks -fno-pie -fno-asynchronous-unwind-tables -fno-unwind-tables" "-ld-options" (cond-expand (openbsd (string-append "-nopie -Wl,--gc-sections -Wl,-z,nobtcfi" (if ssl (string-append " -L" ssl "/lib") ""))) (else "-no-pie -Wl,--gc-sections"))])))))
