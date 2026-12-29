;;; cmd-extras.ss: what fj lacks for wikis, organisations and users, and fjerb package …. Webhooks are in cmd-repo-more.ss
(import ./sys :std/encoding/base64 ./text ./ftl ./style ./fail ./types ./date ./url ./json ./api ./repo-info ./ui (only-in ./cmd-small run-wiki) (only-in ./cmd-org run-org) (only-in ./cmd-user run-user) (only-in ./cmd-repo-more run-hooks))
(export run-wikis run-orgs run-users run-package quota size strip-prefix*)   ; the last three for cmd-quota.ss

(def (sure! id . args) (unless (or (opt "yes") (apply confirm? id args)) (bail "not_confirmed")))
(def (when-of x key) (let (d (and (@ x key) (parse-date (@s x key)))) (if d (T "notifications-at" 'at d) "")))
(def (api-here) (let-values (((api _) (open-host (opt "remote")))) api))
(def (image) (base64-encode (read-bytes (opt "file"))))

;; ---- wiki create, edit, delete, revisions
(def (run-wikis cmd)
  (def (here) (open-repo (opt "repo") (opt "remote") (lambda () (fail! "couldn't guess repo"))))
  (def (text before) (base64-encode (string->utf8 (or (opt "body") (and (opt "body_file") (read-file-or-stdin (opt "body_file"))) (editor before "md")))))
  (case cmd
    ((create) (let (x (give (ask (here) 'repo_create_wiki_page body: (obj 'title (opt "title") 'content_base64 (text "") 'message (opt "message"))))) (say "wiki-created" 'page (@s x 'title)) (outln (@s x 'html_url))))
    ((edit)
     (let* ((r (here)) (p (the-page r (opt "page"))) (old (@s (ask r 'repo_get_wiki_page (address p)) 'content_base64)) (rename? (and (opt "title") (not (opt "body")) (not (opt "body_file"))))
            ;; without a title Forgejo calls the page "unnamed"
            (x (give (ask r 'repo_edit_wiki_page (address p) body: (obj 'title (or (opt "title") (@s p 'title)) 'content_base64 (if rename? old (text (utf8->string (base64-decode old)))) 'message (opt "message"))))))
       (say "wiki-edited" 'page (@s x 'title))))
    ((delete) (let* ((r (here)) (p (the-page r (opt "page")))) (sure! "wiki-delete-confirm" 'page (@s p 'title)) (ask r 'repo_delete_wiki_page (address p)) (say "wiki-deleted" 'page (@s p 'title))))
    ((revisions)
     (let* ((r (here)) (p (the-page r (opt "page"))) (l (give (@l (ask r 'repo_get_wiki_page_revisions (address p) page: (opt "number")) 'commits))))
       (if (null? l) (say-err "commits-none") (for-each (lambda (c) (outln (style 'bright-blue) (let (s (@s c 'sha)) (upto s (min 10 (string-length s)))) (style 'reset) " " (let-values (((a _) (cut (@s c 'message) #\newline))) a) " (" (@s c 'author 'name) ", " (when-of (@ c 'author) 'date) ")")) l))))
    (else (run-wiki cmd))))
(def (the-page r name)   ; by its title, or as its address has it
  (let (l (ask-all r 'repo_get_wiki_pages))
    (or (pick (lambda (p) (equal? (@s p 'title) name)) l) (pick (lambda (p) (or (equal? (@s p 'sub_url) name) (equal? (address p) name))) l) (bail "wiki-no_page" 'page name))))
(def (address p)   ; its sub_url without the %
  (let loop ((l (string->list (@s p 'sub_url))) (bytes []))
    (cond ((null? l) (utf8->string (list->u8vector (reverse bytes))))
          ((and (char=? (car l) #\%) (pair? (cdr l)) (pair? (cddr l)) (string->number (string (cadr l) (caddr l)) 16)) => (lambda (b) (loop (cdddr l) (cons b bytes))))
          (else (loop (cdr l) (append (reverse (u8vector->list (string->utf8 (string (car l))))) bytes))))))

;; ---- org delete, rename, remove-member, block, avatar
(def (run-orgs cmd)
  (def org (opt "org"))
  (case cmd
    ((delete) (let (api (api-here)) (sure! "org-delete-confirm" 'org org) (hit api 'org_delete org) (say "org-deleted" 'org org)))
    ((rename) (hit (api-here) 'org_rename org body: (obj 'new_name (opt "new_name"))) (say "org-renamed" 'org org 'name (opt "new_name")))
    ((remove-member) (hit (api-here) 'org_delete_member org (opt "user")) (say "org-member-removed" 'org org 'user (opt "user")))
    ((block) (hit (api-here) 'org_block_user org (opt "user")) (say "user-block-success" 'user (opt "user")))
    ((unblock) (hit (api-here) 'org_unblock_user org (opt "user")) (say "user-unblock-success" 'user (opt "user")))
    ((blocked) (let (api (api-here)) (show-blocked api (hit-all api 'org_list_blocked_users org) (lambda () (say-err "org-blocked-none" 'org org)))))
    ((avatar) (if (opt "unset") (begin (hit (api-here) 'org_delete_avatar org) (say "avatar-unset"))
                  (let (i (if (opt "file") (image) (bail "avatar-which"))) (hit (api-here) 'org_update_avatar org body: (obj 'image i)) (say "avatar-set"))))
    ((quota) (quota (api-here) "org" (list org)))
    ((hooks-list hooks-add hooks-edit hooks-delete) (let (api (api-here)) (run-hooks cmd "org" (lambda (what . args) (apply hit api what org args)) (lambda (what) (hit-all api what org)))))
    (else (run-org cmd))))

;; ---- user blocked, avatar
(def (run-users cmd)
  (case cmd
    ((blocked) (let (api (api-here)) (show-blocked api (hit-all api 'user_list_blocked_users) (lambda () (say-err "user-blocked-none")))))
    ((avatar) (if (opt "unset") (begin (hit (api-here) 'user_delete_avatar) (say "avatar-unset"))
                  (let (i (if (opt "file") (image) (bail "avatar-which"))) (hit (api-here) 'user_update_avatar body: (obj 'image i)) (say "avatar-set"))))
    ((quota) (quota (api-here) "user" []))
    ((hooks-list hooks-add hooks-edit hooks-delete) (let (api (api-here)) (run-hooks cmd "user" (lambda args (apply hit api args)) (lambda (what) (hit-all api what)))))
    ((applications-list)
     (let (l (give (hit-all (api-here) 'user_get_o_auth2_applications)))
       (if (null? l) (say-err "apps-none")
           (for-each (lambda (x) (outln (style 'bold) (number->string (@n x 'id)) (style 'reset) " " (@s x 'name) ": " (@s x 'client_id) (if (@ x 'confidential_client) "" (str " (" (T "apps-public") ")")) ", " (join (@l x 'redirect_uris) " "))) l))))
    ((applications-add) (show-app "apps-added" (give (hit (api-here) 'user_create_o_auth2_application body: (obj 'name (opt "name") 'redirect_uris (opt-many "redirect") 'confidential_client (if (opt "public") 'false #t))))))
    ((applications-edit)
     (unless (or (opt "name") (pair? (opt-many "redirect")) (opt "public") (opt "confidential") (opt "new_secret")) (bail "admin-user-nothing"))
     (let* ((api (api-here)) (id (opt "id")) (x (hit api 'user_get_o_auth2_application id)) (redirects (opt-many "redirect")))
       (when (@ x 'confidential_client) (sure! "apps-edit-confirm" 'name (@s x 'name)))   ; Forgejo makes a new secret at each change
       (show-app "apps-edited" (give (hit api 'user_update_o_auth2_application id body: (obj 'name (or (opt "name") (@s x 'name)) 'redirect_uris (if (pair? redirects) redirects (@l x 'redirect_uris))
                                                                                         'confidential_client (cond ((opt "public") 'false) ((opt "confidential") #t) (else (bool (@ x 'confidential_client))))))))))
    ((applications-delete)
     (let* ((api (api-here)) (id (opt "id")) (name (@s (hit api 'user_get_o_auth2_application id) 'name)))
       (sure! "apps-delete-confirm" 'name name) (hit api 'user_delete_o_auth2_application id) (say "org-deleted" 'org name)))
    (else (run-user cmd))))
(def (show-app id x)   ; a public one has a secret too, but needs none
  (say id 'name (@s x 'name) 'id (number->string (@n x 'id))) (outln (T "apps-client_id" 'id (@s x 'client_id)))
  (when (@ x 'confidential_client) (outln (T "apps-secret" 'secret (@s x 'client_secret))) (say-err "apps-once")))
(def (show-blocked api l none)   ; the server gives only ids: their names are asked for one by one
  (for-each (lambda (x) (hash-put! x 'login (@s (let (l (@l (hit api 'user_search query: `(("uid" . ,(@n x 'block_id)))) 'data)) (if (pair? l) (car l) (obj))) 'login))) l)
  (give l) (if (null? l) (none) (for-each (lambda (x) (outln (bullet) " " (if (blank? (@s x 'login)) (str "#" (@n x 'block_id)) (@s x 'login)) ", " (when-of x 'created_at))) l)))

;; ---- org quota, user quota
(def (quota api whose who)
  (def (at what . args) (rescue (lambda (e) (if (or (and (Fail? e) (eq? (Fail-kind e) 'no-address)) (and (not-found? e) (= 0 (length who)))) (bail "quota-none") (raise e))) (lambda () (apply (if (eq? what 'quota) hit hit-all) api (string->symbol (str whose (if (eq? what 'quota) "_get_" "_quota_") what)) (append who args)))))
  (let (kind (opt "files"))
    (if kind
      (let (l (give (list-sort (lambda (a b) (> (@n a 'size) (@n b 'size))) (at kind))))
        (if (null? l) (say-err "quota-no_files") (for-each (lambda (x) (outln (size (@n x 'size)) "  " (@s x 'name) (if (blank? (@s x 'version)) "" (str " " (@s x 'version))) (let (u (or (@ x 'contained_in 'html_url) (@ x 'html_url))) (if u (str ", " u) "")))) l)))
      (let* ((x (give (at 'quota))) (u (@ x 'used 'size)) (n (lambda path (let loop ((o u) (p path)) (if (null? (cdr p)) (@n o (car p)) (loop (@ o (car p)) (cdr p))))))
             (public (n 'repos 'public)) (private (n 'repos 'private)) (lfs (n 'git 'LFS)) (issues (n 'assets 'attachments 'issues)) (releases (n 'assets 'attachments 'releases)) (artifacts (n 'assets 'artifacts)) (packages (n 'assets 'packages 'all))
             (used `(("repos:public" . ,public) ("repos:private" . ,private) ("repos:all" . ,(+ public private)) ("git:lfs" . ,lfs) ("git:all" . ,(+ public private lfs)) ("assets:attachments:issues" . ,issues) ("assets:attachments:releases" . ,releases) ("assets:attachments:all" . ,(+ issues releases))
                     ("assets:artifacts" . ,artifacts) ("assets:packages:all" . ,packages) ("assets:all" . ,(+ issues releases artifacts packages)) ("all" . ,(+ public private lfs issues releases artifacts packages))))
             (rules (apply append (map (lambda (g) (@l g 'rules)) (@l x 'groups)))))
        (for-each (lambda (p) (outln (T (car p)) " " (size (cdr p)))) `(("quota-repos" . ,(+ public private)) ("quota-lfs" . ,lfs) ("quota-releases" . ,releases) ("quota-issues" . ,issues) ("quota-artifacts" . ,artifacts) ("quota-packages" . ,packages) ("quota-all" . ,(cdr (assoc "all" used)))))
        (newline)
        (if (null? rules) (say "quota-no_limit")
            (for-each (lambda (r)
                        (let* ((what (map (lambda (s) (strip-prefix* s "size:")) (@l r 'subjects))) (known (map (lambda (s) (assoc s used)) what)) (sum (and (andmap identity known) (apply + (map cdr known)))) (limit (@n r 'limit)))
                          (outln (T "quota-limit" 'what (join what ", ")) " " (if (< limit 0) (T "quota-unlimited") (T "quota-of" 'used (if sum (size sum) "?") 'limit (size limit)))
                                 (if (and sum (>= limit 0) (>= sum limit)) (str " " (style 'bright-red) (T "quota-full") (style 'reset)) ""))))
                      rules))))))
(def (strip-prefix* s p) (if (starts? s p) (from s (string-length p)) s))
(def (size n)   ; 1.5 MB, in thousands
  (let loop ((n n) (l '("B" "kB" "MB" "GB" "TB")))
    (if (or (< n 1000) (null? (cdr l))) (let (t (inexact->exact (round (* 10 n)))) (if (or (integer? n) (= 0 (modulo t 10))) (str (quotient t 10) " " (car l)) (str (quotient t 10) "." (modulo t 10) " " (car l)))) (loop (/ n 1000.) (cdr l)))))

;; ---- package
(def (run-package cmd)
  (let* ((api (api-here)) (owner (or (opt "owner") (need (@ (hit api 'user_get_current) 'login) "user does not have login"))) (type (opt "type")) (name (opt "name")) (version (opt "version")) (full (and name (str owner "/" type "/" name))))
    (case cmd
      ((list)
       (let-values (((l total) (hit/total api 'list_packages owner page: (opt "page") limit: 50 query: `(("type" . ,type) ("q" . ,(opt "query"))))))
         (give (or l []))
         (if (null? (or l [])) (say-err "package-none" 'owner owner) (for-each show l))
         (when (> (or total 0) 50) (say-err "runs-page_number" 'page (opt "page") 'total (quotient (+ total 49) 50)))))
      ((view)
       (let* ((x (hit api 'get_package owner type name version)) (files (hit api 'list_package_files owner type name version)))
         (hash-put! x 'files files) (give x) (show x) (outln (@s x 'html_url))
         (for-each (lambda (f) (outln (bullet) " " (@s f 'name) ", " (@n f 'Size) " bytes, sha256 " (@s f 'sha256))) files)))
      ((delete) (sure! "package-delete-confirm" 'package full 'version version) (hit api 'delete_package owner type name version) (say "package-deleted" 'package full 'version version))
      ((link) (hit api 'link_package owner type name (opt "repo_name")) (say "package-linked" 'package full 'repo (str owner "/" (opt "repo_name"))))
      ((unlink) (hit api 'unlink_package owner type name) (say "package-unlinked" 'package full)))))
(def (show x)
  (outln (@s x 'type) "/" (style 'bold) (@s x 'name) (style 'reset) " " (style 'bright-green) (@s x 'version) (style 'reset) " (" (join (keep (lambda (s) (not (blank? s))) (list (@s x 'repository 'full_name) (when-of x 'created_at))) ", ") ")"))
