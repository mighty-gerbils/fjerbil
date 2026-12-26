;;; template.ss: the templates repositories have for issues and pull requests.
(import ./text ./fail ./json ./repo-info ./ui ./yaml ./form)
(export template-file from-template label-ids)

(def (raw r path) (rescue (lambda (e) (if (not-found? e) #f (raise e))) (lambda () (ask r 'repo_get_raw_file path))))
;; whether a path may be there, by lists of the folders on the way: most repositories have none of them, so one question instead of one for each path.
;; When a list can't be had, or isn't whole, or the path is odd: yes, and asking for the file tells
(def (looker r)
  (def lists (make-hash-table))   ; a tree's id -> what is in it, or #f
  (def (in id)
    (if (hash-key? lists id) (hash-get lists id)
        (let* ((t (rescue (lambda (e) #f) (lambda () (ask r 'repo_get_tree id)))) (l (and t (@l t 'tree))) (l (and l (not (eq? #t (@ t 'truncated))) (>= (length l) (@n t 'total_count)) l))) (hash-put! lists id l) l)))
  (lambda (path)
    (let (parts (split path #\/))
      (or (pick (lambda (p) (member p '("" "." ".."))) parts)
          (let loop ((id "HEAD") (parts parts))
            (let (l (in id))
              (or (not l) (let (x (pick (lambda (x) (equal? (@ x 'path) (car parts))) l)) (and x (or (null? (cdr parts)) (and (equal? (@ x 'type) "tree") (loop (@s x 'sha) (cdr parts)))))))))))))
;; the first of the files: (bytes . yaml?), or #f
(def (template-file r bases)
  (def there? (looker r))
  (ormap (lambda (b) (ormap (lambda (ext) (let* ((path (str b "." ext)) (t (and (there? path) (raw r path)))) (and t (cons t (not (equal? ext "md")))))) '("md" "yml" "yaml"))) bases))
;; three values: the body, the labels' names (or #f), the ref (or #f)
(def (from-template body file)
  (let (text (utf8->string (car file)))
    (if (cdr file)
      (let* ((t (parse-yaml text)) (form (or body (editor (make-form t) "md")))) (values (form-content t (parse-form t form)) (labels-of t) (@ t 'ref)))
      (let-values (((front text) (front-matter text)))
        (let (meta (if front (parse-yaml front) (void))) (values (or body (editor text "md")) (labels-of meta) (@ meta 'ref)))))))
(def (labels-of t) (let (l (@ t 'labels)) (cond ((not l) #f) ((or (null? l) (pair? l)) l) (else (fail! "invalid type: string, expected a sequence")))))
(def (front-matter s)
  (let (rest (or (strip-prefix s "---\n") (strip-prefix s "---\r\n")))
    (def (at mark) (let (i (and rest (index-of rest mark))) (and i (cons (upto rest i) (from rest (+ i (string-length mark)))))))
    (let (p (or (at "\n---\n") (at "\r\n---\r\n"))) (if p (values (car p) (cdr p)) (values #f s)))))
(def (label-ids r names)   ; those there are, or #f without names
  (and names (let (all (ask r 'issue_list_labels)) (keep identity (map (lambda (n) (@ (or (pick (lambda (l) (equal? (@ l 'name) n)) all) (void)) 'id)) (uniq names))))))
