;;; cmd-runners.ss: fjerb actions runners …, and the variables and secrets of an organisation or of yourself.
(import ./sys ./text ./ftl ./style ./fail ./types ./date ./json ./api ./repo-info ./ui (only-in ./cmd-small rust-date) ./cmd-runs)
(export run-actions-more whole-forge?)
(def whole-forge? (make-parameter #f))   ; #t: for fjerb admin runners

(def (run-actions-more cmd)
  (let ((elsewhere? (or (opt "org") (opt "mine"))) (name (opt "name")))
    (case cmd
      ((runners-list)
       (let (l (give (every-page 'runners query: (if (opt "all") all-of-them []))))
         (if (null? l) (say-err "runners-none")
             (for-each (lambda (x) (outln (style 'bold) (@n x 'id) (style 'reset) " " (@s x 'name) " (" (T "runners-state" 'state (@s x 'status)) ")" (let (l (@l x 'labels)) (if (null? l) "" (str ": " (join l ", ")))) (if (blank? (@s x 'description)) "" (str " " (dash) " " (@s x 'description))))) l))))
      ((runners-jobs) (show-jobs (give (or (scoped 'runner_jobs query: (if (opt "labels") `(("labels" . ,(opt "labels"))) [])) []))))
      ((runners-add) (let (x (give (scoped 'runner_add body: (obj 'name name 'description (opt "description") 'ephemeral (and (opt "ephemeral") #t))))) (say-err "runners-added" 'name name) (outln "uuid: " (@s x 'uuid)) (outln "token: " (@s x 'token))))
      ((runners-delete) (scoped 'runner_delete (opt "id")) (say "runners-deleted" 'id (number->string (opt "id"))))
      ((variables-list) (if (not elsewhere?) (run-all-actions cmd)
                            (for-each (lambda (v) (outln (@s v 'name) (if (blank? (@s v 'data)) "" (str " = " (@s v 'data))))) (give (every-page 'variables)))))
      ((variables-create) (if (not elsewhere?) (run-all-actions cmd)
                              (let ((d (or (opt "data") (editor "" "variable_content.txt"))) (there? (pick (lambda (v) (string-ci=? (@s v 'name) name)) (every-page 'variables))))
                                (when (and there? (not (opt "force"))) (bail "actions-variable-create-already_exists"))
                                (scoped (if there? 'variable_update 'variable_create) name body: (obj 'value d)))))
      ((variables-delete) (if (not elsewhere?) (run-all-actions cmd) (begin (scoped 'variable_delete name) (say "actions-variable-delete-success" 'name name))))
      ((secrets-list) (if (not elsewhere?) (run-all-actions cmd) (for-each (lambda (s) (outln "(" (if (@ s 'created_at) (rust-date (parse-date (@ s 'created_at))) "?") ") " (@s s 'name))) (give (every-page 'secrets)))))
      ((secrets-create) (if (not elsewhere?) (run-all-actions cmd) (scoped 'secret_put name body: (obj 'data (opt "data")))))
      ((secrets-delete) (if (not elsewhere?) (run-all-actions cmd) (scoped 'secret_delete name)))
      (else (run-all-actions cmd)))))
;; An address there is of four kinds: of a repository, an organisation (org_…), the one who asks (my_…), and the whole forge (admin_…)
(def (scoped endpoint . args) (let-values (((api prefix start) (scope))) (apply hit api (string->symbol (str prefix endpoint)) (append start args))))
(def (scope)   ; the server, what the address's name begins with, and what is in the address
  (cond ((whole-forge?) (let-values (((api _) (open-host (opt "remote")))) (values api "admin_" [])))
        ((or (opt "org") (opt "mine")) (let-values (((api _) (open-host (opt "remote")))) (if (opt "org") (values api "org_" [(opt "org")]) (values api "my_" []))))
        (else (let (r (open-repo (opt "repo") (opt "remote") (lambda () (fail! "can't figure what repo to access, try specifying with `--repo`")))) (values (Repo-api r) "repo_" [(Repo-owner r) (Repo-name r)])))))
(def (every-page endpoint . args)
  (let loop ((page 1) (acc [])) (let (l (or (apply scoped endpoint page: page limit: 50 args) [])) (if (< (length l) 50) (append acc l) (loop (+ page 1) (append acc l))))))

;; ---- jobs. The server tells only what they want; why one waits is in the state of the runners that its repository can use
(def all-of-them '(("visible" . "true")))
(def (show-jobs l)
  (def api (if (null? l) #f (let-values (((api _ __) (scope))) api)))
  (def places (eight-at-once (lambda (x) (or (place-of x) (ask-place api x))) l))
  (def repos (let loop ((l places) (acc [])) (if (null? l) (reverse acc) (loop (cdr l) (if (or (not (car l)) (member (cdar l) acc)) acc (cons (cdar l) acc))))))
  (def runners (map cons repos (eight-at-once (lambda (p) (or-nothing (lambda () (hit-all api 'repo_runners (car p) (cadr p) query: all-of-them)))) repos)))
  (if (null? l) (say-err "runners-no_jobs")
      (for-each (lambda (x p)
                  (let (wants (@l x 'runs_on))
                    (outln (style 'bold) (if p (str (cadr p) "/" (caddr p) " #" (car p)) (@n x 'id)) (style 'reset) " " (@s x 'name)
                           " (" (T "runners-job" 'state (if (equal? (@s x 'status) "waiting") (reason wants (and p (cdr (assoc (cdr p) runners)))) (@s x 'status))) ")"
                           (if (null? wants) "" (str ": " (join wants ", "))))))
                l places)))
(def (place-of x)   ; number of the run, owner and repository, from …/OWNER/REPO/actions/runs/N/jobs/…; #f if it's another address
  (let loop ((l (reverse (string-split (@s x 'html_url) #\/))))
    (match l ([n "runs" "actions" repo owner . _] [n owner repo]) ([_ . more] (loop more)) (else #f))))
(def (ask-place api x)   ; Forgejo 16 tells no address
  (or-nothing (lambda () (let* ((r (hit api 'repo_get_by_id (@n x 'repo_id))) (owner (@s r 'owner 'login)) (repo (@s r 'name))) [(number->string (@n (hit api 'get_action_run owner repo (@n x 'run_id)) 'index_in_repo)) owner repo]))))
(def (or-nothing f) (rescue (lambda (_) #f) f))   ; #f when we may not ask, or the server doesn't know
(def (reason wants runners)
  (if (not runners) "waiting"
      (let (states (map (lambda (r) (@s r 'status)) (keep (lambda (r) (let (has (@l r 'labels)) (null? (keep (lambda (w) (not (member w has))) wants)))) runners)))
        (cond ((null? states) "none") ((member "idle" states) "idle") ((member "active" states) "active") (else "offline")))))
(def (eight-at-once f l) (if (null? l) [] (let (n (min 8 (length l))) (append (all-at-once f (take-at-most l n)) (eight-at-once f (list-tail l n))))))
