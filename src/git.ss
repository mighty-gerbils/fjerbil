;;; git.ss: repositories, by :clan/git; no program git is needed. Errors as fj has them.
(import (prefix-in :clan/git git/) :std/misc/ports ./text ./fail)
(export #t)

(def (read-text f) (and (file-exists? f) (eq? (file-type f) 'regular) (call-with-input-file (list path: f char-encoding: 'UTF-8) read-all-as-string)))
(def (dir? f) (and (file-exists? f) (eq? (file-type f) 'directory)))
(def (in dir name) (if (starts? name "/") name (str (strip-suffix dir "/") "/" name)))
(def (parent dir) (let* ((d (strip-suffix dir "/")) (i (last-index-of d #\/))) (cond ((blank? d) #f) ((eqv? i 0) "/") (else (upto d i)))))
(def (home) (or (getenv "HOME" #f) "/"))

(def (gitting thunk) (with-catch (lambda (e) (if (git/git-error? e) (fail! (git/git-error-reason e)) (raise e))) thunk))   ; what goes wrong in there is an error for the user
(def (discover) (with-catch (lambda (e) (if (git/git-error? e) #f (raise e))) git/discover-repository))   ; or #f
(def (discover!) (or (gitting git/discover-repository) (fail! (str "could not find repository at '.'; class=Repository (6); code=NotFound (-3)"))))

;; ---- settings
(def (read-config g) (git/Repository-settings g))
(def (config-get config key) (git/config-ref config key))
(def (config-set! g key value) (gitting (lambda () (git/config-set! (str (git/Repository-common-dir g) "/config") key value) (git/reload-config! g))))
(def (remotes g) (git/remote-names g))
(def (remote-url config name) (let (u (config-get config (str "remote." name ".url"))) (and u (git/rewrite-address config u))))
(def (add-remote! g name url) (gitting (lambda () (git/add-remote! g name url))))

;; ---- names
(def (head g)   ; "refs/heads/x", or "HEAD" when no branch is checked out
  (let (name (gitting (lambda () (git/head-ref g))))
    (cond ((not name) "HEAD")
          ((ref-id g name) name)
          (else (fail! (str "reference '" name "' not found; class=Reference (4); code=UnbornBranch (-9)"))))))
(def (ref-id g name) (gitting (lambda () (git/read-ref g name))))
(def (branch-name ref) (strip-prefix ref "refs/heads/"))
(def (upstream-remote config ref) (let* ((b (branch-name ref)) (r (and b (config-get config (str "branch." b ".remote"))))) (and r (not (blank? r)) r)))

;; ---- commits and files
(def (dirty? g) (gitting (lambda () (pair? (git/status g)))))
(def (clone! url path identity progress) (gitting (lambda () (git/clone! url path identity: identity progress: progress))))
(def (fetch! g remote ref identity: (identity #f)) (gitting (lambda () (git/fetch! g remote [ref] identity: identity))))   ; then it's FETCH_HEAD
(def (checkout-fetched! g branch)   ; the branch becomes what was fetched, whatever it was
  (gitting (lambda () (git/update-ref! g (str "refs/heads/" branch) (git/peel g (git/read-ref g "FETCH_HEAD")) log: "update pr branch") (git/checkout! g branch force?: #t))))
(def (fetched-contains? g name)   ; everything of this ref
  (gitting (lambda () (let* ((new (git/peel g (git/read-ref g "FETCH_HEAD"))) (old (git/peel g (git/read-ref g name)))) (equal? (git/merge-base g new old) old)))))
(def (commits-ahead g id)   ; how many commits HEAD has that this one hasn't
  (gitting (lambda () (let* ((h (git/head-id g)) (base (git/merge-base g id h))) (if base (length (git/commits-since g base h)) 0)))))
(def (commits-since-fetched g)   ; what HEAD has and FETCH_HEAD hasn't, the oldest first: ((title . body) …)
  (gitting (lambda ()
    (let* ((h (git/head-id g)) (base (or (git/merge-base g (git/peel g (git/read-ref g "FETCH_HEAD")) h) (fail! "no merge base found; class=Merge (22); code=NotFound (-3)"))))
      (map (lambda (c) (cons (git/commit-summary c) (git/commit-body c))) (git/commits-since g base h))))))
(def (push! g remote spec options: (options []) harmless?: (harmless? (lambda (why) #f)))
  (gitting (lambda ()
    (for-each (lambda (u) (when (and (eq? (git/RefUpdate-status u) 'rejected) (not (harmless? (git/RefUpdate-reason u)))) (fail! (str "the server refused " (git/RefUpdate-name u) ": " (trim (git/RefUpdate-reason u))))))
              (git/push! g remote [spec] options: options)))))
(def (set-upstream! g branch remote) (gitting (lambda () (git/set-upstream! g branch remote (str "refs/heads/" branch)))))
