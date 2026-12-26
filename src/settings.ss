;;; settings.ss: our settings, kept in git's: [fjerb] host = …, or [fjerb "git.example.com"] account = … for one server.
(import (prefix-in :clan/git git/) (prefix-in (only-in :clan/git/config config-unset-section!) git/) ./text ./ftl ./fail ./url ./git)
(export #t)

(def user-settings (let (l #f) (lambda () (or l (begin (set! l (gitting git/read-config)) l)))))
(def (own-file g) (str (git/Repository-common-dir g) "/config"))
(def (own-settings g) (if g (gitting (lambda () (git/parse-config (or (read-text (own-file g)) "")))) []))
(def (user-file)   ; where git writes with --global
  (or (getenv "GIT_CONFIG_GLOBAL" #f)
      (let ((plain (in (home) ".gitconfig")) (xdg (in (let (d (getenv "XDG_CONFIG_HOME" #f)) (if (and d (not (blank? d))) d (in (home) ".config"))) "git/config")))
        (if (and (not (file-exists? plain)) (file-exists? xdg)) xdg plain))))
(def (key-of name host) (if host (str "fjerb." host "." name) (str "fjerb." name)))
(def (said l key) (let (v (git/config-ref l key)) (and v (not (blank? v)) v)))
;; the one of this server first, and in each the repository's before the user's
(def (setting g name (host #f))
  (let ((own (own-settings g)) (user (user-settings)))
    (or (and host (or (said own (key-of name host)) (said user (key-of name host)))) (said own (key-of name #f)) (said user (key-of name #f)))))
(def (set-setting! file key value) (gitting (lambda () (git/config-set! file key value))))
(def (unset-setting! file key)   ; #f when it isn't there
  (let* ((l (gitting (lambda () (git/parse-config (or (read-text file) ""))))) (section (upto key (last-index-of key #\.))) (name (from key (+ 1 (string-length section)))))
    (and (assoc key l)
         (let (rest (keep (lambda (p) (let (i (last-index-of (car p) #\.)) (and (equal? (upto (car p) i) section) (not (equal? (car p) key))))) l))
           (gitting (lambda () (git/config-unset-section! file section) (for-each (lambda (p) (git/config-set! file (car p) (cdr p) add?: #t)) rest) #t))))))

;; ---- the server when nothing else says which: FJERB_HOST, fj's FJ_FALLBACK_HOST, or the setting
(def (host-address s) (let* ((u (parse-url s)) (u (if (and u (based? u)) u (parse-url (str "https://" s "/"))))) (and u (Url-host u) (not (blank? (Url-host u))) u)))
(def default-host
  (let ((asked? #f) (found #f))
    (lambda ()
      (unless asked?
        (set! asked? #t)
        (set! found
          (let ((ours (getenv "FJERB_HOST" #f)) (theirs (getenv "FJ_FALLBACK_HOST" #f)) (s (said (user-settings) "fjerb.host")))
            (cond ((and ours (not (blank? ours))) (or (host-address ours) (bail "config-bad_host" 'value ours)))
                  (theirs (or (parse-url theirs) (begin (say-err "repo-fallback_host-invalid_url") (and s (host-address s)))))
                  (s (or (host-address s) (bail "config-bad_host" 'value s)))
                  (else #f)))))
      found)))
