;;; template.ss: the templates repositories have for issues and pull requests.
(import ./text ./fail ./json ./repo-info ./ui ./yaml ./form)
(export template-file from-template label-ids)

(def (raw r path) (rescue (lambda (e) (if (not-found? e) #f (raise e))) (lambda () (ask r 'repo_get_raw_file path))))
;; the first of the files: (bytes . yaml?), or #f
(def (template-file r bases)
  (ormap (lambda (b) (ormap (lambda (ext) (let (t (raw r (str b "." ext))) (and t (cons t (not (equal? ext "md")))))) '("md" "yml" "yaml"))) bases))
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
