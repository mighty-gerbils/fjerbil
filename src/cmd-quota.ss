;;; cmd-quota.ss: fjerb admin quota …: how much space people and organisations may use. What somebody uses is shown by `quota` in cmd-extras.ss
(import ./sys ./text ./ftl ./style ./fail ./types ./json ./api ./repo-info ./ui (only-in ./cmd-extras quota size strip-prefix*))
(export run-quota)

(def (sure! id . args) (unless (or (opt "yes") (apply confirm? id args)) (bail "not_confirmed")))
(def (run-quota api cmd)
  (def name (opt "name")) (def group (opt "group")) (def rule (opt "rule")) (def user (opt "user"))
  ;; a server without quotas hasn't these addresses at all
  (def (at what . args) (rescue (lambda (e) (if (and (Fail? e) (eq? (Fail-kind e) 'no-address)) (bail "quota-none") (raise e))) (lambda () (apply hit api what args))))
  ;; not found is all that Forgejo says: which one?
  (def (there what name) (rescue (lambda (e) (if (not-found? e) (bail (if (eq? what 'admin_get_quota_rule) "admin-quota-no_rule" "admin-quota-no_group") 'name name) (raise e))) (lambda () (at what name))))
  (def (a-rule name) (there 'admin_get_quota_rule name)) (def (a-group name) (there 'admin_get_quota_group name))
  (case cmd
    ((quota-show) (quota api "admin_user" (list user)) (refused-now (at 'admin_user_get_quota user) user))
    ((quota-rules-list) (let (l (give (or (at 'admin_list_quota_rules) []))) (if (null? l) (say-err "admin-quota-no_rules") (for-each (lambda (x) (show-rule x "")) l))))
    ((quota-rules-create) (let (x (give (at 'admin_create_quota_rule body: (obj 'name name 'limit (bytes (opt "limit")) 'subjects (subjects))))) (show-rule x "")))
    ((quota-rules-edit)
     (unless (or (opt "limit") (pair? (subjects))) (bail "admin-user-nothing"))
     (a-rule name) (show-rule (give (at 'admin_edit_quota_rule name body: (obj 'limit (and (opt "limit") (bytes (opt "limit"))) 'subjects (let (l (subjects)) (and (pair? l) l))))) ""))
    ((quota-rules-delete) (a-rule name) (sure! "admin-quota-rule-confirm" 'name name) (at 'admin_delete_quota_rule name) (say "org-deleted" 'org name))
    ((quota-groups-list)
     (let (l (give (or (at 'admin_list_quota_groups) [])))
       (if (null? l) (say-err "admin-quota-no_groups") (for-each show-group l))))
    ((quota-groups-create)   ; Forgejo would make a rule that isn't there, with the limit 0
     (let (rules (map a-rule (opt-many "rule"))) (show-group (give (at 'admin_create_quota_group body: (obj 'name name 'rules (map (lambda (r) (obj 'name (@s r 'name))) rules)))))))
    ((quota-groups-delete) (a-group name) (sure! "admin-quota-group-confirm" 'name name) (at 'admin_delete_quota_group name) (say "org-deleted" 'org name))
    ((quota-groups-add-rule) (a-group group) (a-rule rule) (at 'admin_add_rule_to_quota_group group rule) (show-group (a-group group)))
    ((quota-groups-remove-rule) (a-group group) (unless (pick (lambda (r) (equal? (@s r 'name) rule)) (@l (a-group group) 'rules)) (bail "admin-quota-not_in" 'name rule 'group group))
     (at 'admin_remove_rule_from_quota_group group rule) (show-group (a-group group)))
    ((quota-groups-users) (a-group group) (let (l (give (or (at 'admin_list_users_in_quota_group group) []))) (if (null? l) (say-err "admin-quota-no_users" 'name group) (for-each (lambda (x) (outln (@s x 'login))) l))))
    ((quota-groups-add-user) (a-group group) (at 'admin_add_user_to_quota_group group user) (say "admin-quota-added" 'user user 'name group) (refused-now (at 'admin_user_get_quota user) user))
    ((quota-groups-remove-user)
     (unless (begin (a-group group) (pick (lambda (x) (string-ci=? (@s x 'login) user)) (or (at 'admin_list_users_in_quota_group group) []))) (bail "admin-quota-not_in" 'name user 'group group))
     (at 'admin_remove_user_from_quota_group group user) (say "admin-quota-removed" 'user user 'name group) (refused-now (at 'admin_user_get_quota user) user))))

(def (subjects) (map (lambda (s) (str "size:" s)) (opt-many "for")))
(def (show-rule r before)
  (let (limit (@n r 'limit)) (outln before (style 'bold) (@s r 'name) (style 'reset) ": " (if (< limit 0) (T "admin-quota-unlimited") (size limit)) ", " (join (map (lambda (s) (strip-prefix* s "size:")) (@l r 'subjects)) " + "))))
(def (show-group g)
  (outln (style 'bold) (@s g 'name) (style 'reset)) (let (l (@l g 'rules)) (if (null? l) (outln "  " (T "admin-quota-empty")) (for-each (lambda (r) (show-rule r "  ")) l))))

;; Who is in a group may do only what a rule of their groups names. So one rule about packages alone stops pushes
(def (refused-now x user)
  (let* ((groups (@l x 'groups)) (named (apply append (map (lambda (g) (apply append (map (lambda (r) (@l r 'subjects)) (@l g 'rules)))) groups)))
         (l (keep (lambda (s) (and (not (ormap (lambda (p) (member (str "size:" p) named)) (cons s (above s)))) s)) '("git:all" "repos:all" "git:lfs" "assets:attachments:releases" "assets:attachments:issues" "assets:artifacts" "assets:packages:all" "assets:wiki"))))
    (when (and (pair? groups) (pair? l)) (say-err "admin-quota-refused" 'user user 'what (join l ", ")))))
(def (above s) (cond ((equal? s "git:all") '("all")) ((or (equal? s "repos:all") (equal? s "git:lfs")) '("git:all" "all")) ((starts? s "assets:attachments:") '("assets:attachments:all" "assets:all" "all")) (else '("assets:all" "all"))))

;; 500MB, 1.5G, 2GiB, 1000 or unlimited, in bytes; as shown, a kB is 1000. Without expt: it brings Gambit's logarithms, roots and complex numbers into the program
(def (bytes s)
  (def (wrong) (bail "admin-quota-size" 'size s))
  (if (equal? (string-downcase s) "unlimited") -1
      (let* ((n (let loop ((i 0)) (if (and (< i (string-length s)) (or (char<=? #\0 (string-ref s i) #\9) (char=? (string-ref s i) #\.))) (loop (+ i 1)) i))) (unit (string-downcase (trim (from s n))))
             (x (and (> n 0) (not (memv (string-ref s 0) '(#\.))) (not (char=? (string-ref s (- n 1)) #\.)) (string->number (upto s n))))
             (f (cond ((member unit '("" "b")) 1) ((and (memv (string-ref unit 0) '(#\k #\m #\g #\t)) (member (from unit 1) '("" "b" "ib")))
                       (let (k (if (ends? unit "ib") 1024 1000)) (let loop ((c (string-ref unit 0)) (l '(#\k #\m #\g #\t)) (f k)) (if (eqv? c (car l)) f (loop c (cdr l) (* f k)))))) (else #f))))
        (if (and x f) (let (b (inexact->exact (round (* x f)))) (if (< b 9223372036854775807) b (wrong))) (wrong)))))
