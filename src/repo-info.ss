;;; repo-info.ss: which instance and which repository a command is about: from its arguments, --host, or the remotes of the repository here.
(import ./text ./ftl ./types ./fail ./url ./git ./json ./api ./settings ./keys)
(export #t)

;; what the command line gave: set once by main
(def options (make-hash-table))
(def (set-options! t) (set! options t))
(def (opt id) (hash-get options id))          ; #f: not given; 'empty: given without its value; 'false: false
(def (opt-many id) (or (opt id) []))
(def keys #f)
(def (set-keys! k) (set! keys k))

;; ---- ~/.ssh/config, as far as HostName
(def (glob? pat s)
  (let loop ((p (string->list pat)) (s (string->list s)))
    (cond ((null? p) (null? s)) ((char=? (car p) #\*) (or (loop (cdr p) s) (and (pair? s) (loop p (cdr s)))))
          ((null? s) #f) ((or (char=? (car p) #\?) (char=? (car p) (car s))) (loop (cdr p) (cdr s))) (else #f))))
(def (config-words l) (keep (lambda (w) (not (blank? w))) (split (replace-all (replace-all (replace-all l "\t" " ") "=" " ") "\"" "") #\space)))
(def (ssh-host-name host)   ; or #f
  (let loop ((l (lines (or (read-text (in (home) ".ssh/config")) ""))) (here? #t))
    (if (null? l) #f
        (let* ((w (config-words (trim (car l)))) (k (if (null? w) "#" (string-downcase (car w)))))
          (cond ((equal? k "host") (loop (cdr l) (and (ormap (lambda (p) (glob? p host)) (cdr w)) (not (ormap (lambda (p) (and (starts? p "!") (glob? (from p 1) host))) (cdr w))))))
                ((equal? k "match") (loop (cdr l) #f))
                ((and here? (equal? k "hostname") (pair? (cdr w))) (replace-all (replace-all (cadr w) "%h" host) "%%" "%"))
                (else (loop (cdr l) here?)))))))
(def (parse-remote-url s)
  (let* ((u (or (parse-url s)
                (let* ((i (or (index-of s "@") 0)) (colon (index-of s ":" i))) (parse-url (str "ssh://" (if colon (str (upto s colon) "/" (from s (+ colon 1))) s))))
                (fail! "invalid domain character")))
         (h (and (Url-host u) (not (blank? (Url-host u))) (ssh-host-name (Url-host u)))))
    (if h (make-Url (Url-scheme u) (Url-user u) (Url-password u) h (Url-port u) (Url-path u) (Url-rest u)) u)))
(def (strip-repo-name u)   ; three values: the instance, owner, name
  (unless (and (based? u) (starts? (Url-path u) "/")) (fail! "repo url cannot be a base"))
  (let (l (reverse (cdr (split (Url-path u) #\/))))
    (when (null? (cdr l)) (fail! "repo url too short"))
    (values (with-path u (let (rest (reverse (cddr l))) (if (null? rest) "/" (str "/" (join rest "/")))) (Url-rest u)) (cadr l) (strip-suffix (car l) ".git"))))

(defstruct Info (url owner name remote))   ; owner and name: #f when only the instance is known
(def (host->url s) (let* ((u (parse-url s)) (u (if (and u (based? u)) u (parse-url (str "https://" s "/"))))) (and u (deref-alias keys u))))

(def (find-remote config name) (and name (remote-url config name)))
(def (find-remote! config name) (or (remote-url config name) (fail! (str "remote '" name "' does not exist; class=Config (7); code=NotFound (-3)"))))
(def (instance-of url) (let-values (((u o n) (strip-repo-name (parse-remote-url url)))) (deref-alias keys u)))
(def (choose-remote g config given host)
  (def names (remotes g))
  (or given
      (and (= (length names) 1) (car names))
      (let (r (rescue (lambda (e) #f) (lambda () (upstream-remote config (head g)))))   ; no commit yet: nothing is known of the branch
        (and r (or (not host) (equal? (host-name (instance-of (find-remote! config r))) (host-name host))) r))
      (and host (pick (lambda (n) (let (u (instance-of (find-remote! config n))) (and (equal? (host-name u) (host-name host)) (equal? (Url-path u) (Url-path host))))) names))
      ;; not on a branch, as always with jj: origin, as git does
      (and (not host) (member "origin" names) (equal? (rescue (lambda (e) #f) (lambda () (head g))) "HEAD") "origin")))

(def (get-current repo (remote #f))   ; repo: a RepoArg or #f
  (let* ((repo-url (and repo (RepoArg-host repo) (host->url (RepoArg-host repo)))) (g (discover)) (own (if g (own-settings g) [])) (h (or (opt "host") (and (not remote) (not repo-url) (said own "fjerb.host")))) (host (and h (host->url h))) (config (and g (read-config g))) (used (and g (choose-remote g config (or remote (and (not host) (said own "fjerb.remote"))) host))) (found (and used (find-remote config used))))
    (when (and remote (not g)) (fail! "remote specified but no git repo found"))
    (let*-values (((rurl rowner rname) (if found (strip-repo-name (parse-remote-url found)) (values #f #f #f))) ((rurl) (and rurl (deref-alias keys rurl)))
                  ((url owner name) (cond (repo (values (or repo-url host rurl) (RepoArg-owner repo) (RepoArg-name repo)))
                                          ((or remote (not host) (and rurl (equal? (host-name rurl) (host-name host)))) (values rurl rowner rname))
                                          (else (values host #f #f))))
                  ((url) (or url (default-host))))
      (cond (url (make-Info (as-https url) owner name (and found used)))
            (name (bail "repo-no_host_given"))
            (else (bail "repo-no_info_given"))))))
(def (as-https u)
  (let (u (if (member (Url-scheme u) '("http" "https")) u (need (parse-url (str "https" (from (url->string u) (string-length (Url-scheme u))))) "bad address")))
    (make-Url (Url-scheme u) "" (Url-password u) (Url-host u) (Url-port u) (Url-path u) (Url-rest u))))

;; ---- a repository to ask about: (ask r 'issue_get_issue 3)
(defstruct Repo (api url owner name remote))
(def (name-needed) (bail "repo-name_needed"))
(def (open-repo repo (remote #f) (missing name-needed))
  (let* ((i (get-current repo remote)) (api (api-for keys (Info-url i)))) (if (Info-name i) (make-Repo api (Info-url i) (Info-owner i) (Info-name i) (Info-remote i)) (missing))))
(def (ask r endpoint . args) (apply hit (Repo-api r) endpoint (Repo-owner r) (Repo-name r) args))
(def (ask/total r endpoint . args) (apply hit/total (Repo-api r) endpoint (Repo-owner r) (Repo-name r) args))
(def (ask-all r endpoint . args) (apply hit-all (Repo-api r) endpoint (Repo-owner r) (Repo-name r) args))
(def (open-host (remote #f)) (let (i (get-current #f remote)) (values (api-for keys (Info-url i)) i)))

;; ---- several questions at the same time
(def (all-at-once f l)   ; like map, in threads; what goes wrong in one is raised here
  (let (threads (map-in-order (lambda (x) (thread-start! (make-thread (lambda () (with-catch (lambda (e) (cons 'wrong e)) (lambda () (cons 'right (f x)))))))) l))
    (map-in-order (lambda (t) (let (x (thread-join! t)) (if (eq? (car x) 'right) (cdr x) (raise (cdr x))))) threads)))
(def (together . asks) (all-at-once (lambda (f) (f)) asks))   ; the answers, in this order; the first that fails is the error
