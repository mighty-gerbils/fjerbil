;;; main.ss: fj, in Gerbil.
(import ./sys ./tls ./text ./ftl ./style ./fail ./clap ./keys ./repo-info ./cmd-repo ./cmd-small ./cmd-release ./cmd-issue ./cmd-issue-more ./cmd-pr ./cmd-user ./cmd-org ./cmd-auth ./cmd-setup ./cmd-repo-more (only-in ./cmd-extras run-wikis run-orgs run-users run-package) ./cmd-admin ./cmd-api ./cmd-runs ./cmd-runners ./cmd-notifications ./cmd-dashboard ./ui ./completion)
(export main)

(def groups
  [["repo" run-repos] ["issue" run-issues] ["pr" run-pr] ["milestone" run-milestone] ["wiki" run-wikis] ["actions" run-actions-more] ["whoami" run-whoami] ["auth" run-auths] ["config" run-config]
   ["release" run-release] ["tag" run-tags] ["branch" run-branch] ["user" run-users] ["package" run-package] ["admin" run-admin] ["org" run-orgs] ["version" run-version] ["notifications" run-notifications] ["dashboard" run-dashboard] ["api" run-api] ["completion" run-completion]])
(def (run path table)
  (set-options! table)
  (let (d (opt "cwd")) (when d (with-catch (lambda (e) (fail! "No such file or directory (os error 2)")) (lambda () (current-directory d)))))
  (set-fancy! (not (or (opt "json") (equal? (opt "style") "minimal"))))
  (when (opt "json") (json-only!))
  (set-keys! (load-keys)) (git-uses-ours!)
  ((cadr (assoc (car path) groups)) (string->symbol (join (cdr path) "-"))))
(def (main . argv)
  (%on-sigpipe!)
  (for-each (lambda (p) (port-settings-set! p '(char-encoding: UTF-8))) (list (current-output-port) (current-error-port)))
  (let-values (((path table) (parse-command-line (arguments argv))))
    (let (failed? (with-catch (lambda (e) (force-output)
                                (let (p (current-error-port)) (if (Fail? e) (display (fail->string e) p) (begin (display "Error: " p) (display-exception e p))) (force-output p)) #t)
                    (lambda () (run path table) #f)))
      (force-output) (when failed? (exit 1)))))
