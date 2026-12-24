;;; -*- Gerbil -*-
;;; © Gerbil contributors
;;; Walks through the history: what two commits have in common, what one has and another hasn't,
;;; and which objects somebody else needs.
(import ./error
        ./object
        ./repository)
(export commit-time
        merge-base
        commits-since
        missing-objects)

;; When a commit was made, in seconds.
(def (commit-time (c : Commit))
  => :integer
  (let* ((str c.committer)
         (close (let loop ((i (fx- (string-length str) 1)))
                  (if (or (fx< i 0) (char=? (string-ref str i) #\>)) i (loop (fx- i 1)))))
         (parts (string-split (substring str (fx1+ close) (string-length str)) #\space))
         (n (ormap (lambda (s) (and (not (string-empty? s)) (string->number s))) parts)))
    (: (if (and n (exact-integer? n)) n 0) :integer)))

;; A queue of commits, the newest first. Kept as a sorted list: it's as long as the history is wide.
(def (enqueue c queue)
  (let (time (commit-time c))
    (let loop ((l queue) (before []))
      (if (or (null? l) (> time (commit-time (car l))))
        (foldl cons (cons c l) before)
        (loop (cdr l) (cons (car l) before))))))

(def +a+ 1)
(def +b+ 2)
(def +stale+ 4)

;; The commits that both `a` and `b` come from, none of which comes from another one through this walk; newest first.
(def (common-ancestors repo a b)
  (let ((flags (make-hash-table-string)))
    (def (flag id) (or (hash-get flags id) 0))
    (def (mark! id f) (hash-put! flags id (fxior (flag id) f)))
    (mark! a +a+)
    (mark! b +b+)
    (let loop ((queue (let (q [(read-commit repo a)]) (if (string=? a b) q (enqueue (read-commit repo b) q))))
               (found []))
      (if (andmap (lambda (c) (fx/= 0 (fxand (flag (Commit-id c)) +stale+))) queue)
        (filter (lambda (id) (fx= 0 (fxand (flag id) +stale+))) (reverse found))
        (let* ((c (car queue))
               (id (Commit-id c))
               (f (flag id))
               (both? (fx= (fxand f 3) 3))
               (new? (and both? (fx= 0 (fxand f +stale+)) (not (member id found))))
               (pass (if both? (fxior f +stale+) f)))
          (let next ((parents (Commit-parents c)) (queue (cdr queue)))
            (cond
             ((null? parents) (loop queue (if new? (cons id found) found)))
             ((fx= (fxand (flag (car parents)) pass) pass) (next (cdr parents) queue))
             (else
              (mark! (car parents) pass)
              (next (cdr parents) (enqueue (read-commit repo (car parents)) queue))))))))))

(def (fx/= a b)
  (not (fx= a b)))

;; The newest commit that both `a` and `b` (ids) come from, or #f.
(def (merge-base (repo : Repository)
                 (a    : :string)
                 (b    : :string))
  (let loop ((l (common-ancestors repo a b)))
    (cond
     ((null? l) #f)
     ;; clocks can be wrong: leave out what another one of them comes from
     ((and (pair? (cdr l))
           (ormap (lambda (other) (equal? (common-ancestors repo (car l) other) [(car l)])) (cdr l)))
      (loop (append (cdr l) [])))
     (else (car l)))))

;; The commits that `tip` comes from and `base` doesn't, itself included; the oldest first, parents before children.
(def (commits-since (repo : Repository)
                    (base :? :string)
                    (tip  : :string))
  => :list
  (let ((hidden (make-hash-table-string))
        (seen (make-hash-table-string))
        (found []))
    (def (visible? c) (not (hash-get hidden (Commit-id c))))
    (def (hide! id)
      (let loop ((l [id]))
        (unless (null? l)
          (if (hash-get hidden (car l))
            (loop (cdr l))
            (begin
              (hash-put! hidden (car l) #t)
              ;; what was passed already takes its parents with it
              (loop (let (c (hash-get seen (car l)))
                      (if (Commit? c) (append (Commit-parents c) (cdr l)) (cdr l)))))))))
    (when base (hide! base))
    (let loop ((queue (foldl (lambda (id q)
                               (hash-put! seen id #t)
                               (enqueue (read-commit repo id) q))
                             [] (if (and base (not (string=? base tip))) [tip base] [tip])))
               (oldest #f))
      (when (or (ormap visible? queue)
                (and oldest (pair? queue) (>= (commit-time (car queue)) oldest)))
        (let* ((c (car queue))
               (id (Commit-id c)))
          (hash-put! seen id c)
          (if (visible? c)
            (set! found (cons c found))
            (for-each hide! (Commit-parents c)))
          (loop (foldl (lambda (id q)
                         (if (hash-get seen id)
                           q
                           (begin
                             (hash-put! seen id #t)
                             (enqueue (read-commit repo id) q))))
                       (cdr queue) (Commit-parents c))
                (if (visible? c)
                  (if oldest (min oldest (commit-time c)) (commit-time c))
                  oldest)))))
    (reverse (children-first (filter visible? (reverse found))))))

;; newest first, but a parent only after all of its children
(def (children-first commits)
  (let (waiting (make-hash-table-string))
    (for-each (lambda (c) (hash-put! waiting (Commit-id c) (cons 0 c))) commits)
    (for-each (lambda (c)
                (for-each (lambda (p)
                            (alet (w (hash-get waiting p))
                              (hash-put! waiting p (cons (+ (car w) 1) (cdr w)))))
                          (Commit-parents c)))
              commits)
    (let loop ((queue (foldl enqueue [] (filter (lambda (c) (= 0 (car (hash-ref waiting (Commit-id c))))) commits)))
               (done []))
      (if (null? queue)
        (reverse done)
        (let (c (car queue))
          (loop (foldl (lambda (p q)
                         (let (w (hash-get waiting p))
                           (cond
                            ((not w) q)
                            (else
                             (hash-put! waiting p (cons (- (car w) 1) (cdr w)))
                             (if (= (car w) 1) (enqueue (cdr w) q) q)))))
                       (cdr queue) (Commit-parents c))
                (cons c done)))))))

;; The ids of all objects that somebody needs for `wanted` who has everything that `have` (ids) stand for.
(def (missing-objects (repo   : Repository)
                      (wanted : :list)
                      (have   : :list))
  => :list
  (let ((known (make-hash-table-string))
        (ids []))
    (def (add! id)
      (and (not (hash-get known id))
           (begin
             (hash-put! known id #t)
             (set! ids (cons id ids))
             #t)))
    (def (tree id each)
      (when (each id)
        (for-each
          (lambda (e)
            (case (tree-entry-kind e)
              ((tree) (tree (TreeEntry-id e) each))
              ((blob link) (each (TreeEntry-id e)))
              (else (void))))            ; the commit of a submodule is in another repository
          (read-tree repo id))))
    (def (know! id)
      (and (not (hash-get known id))
           (begin (hash-put! known id #t) #t)))
    (def (target id tag!)               ; the commit, or #f
      (let-values (((type data) (read-object repo id)))
        (case type
          ((commit) id)
          ((tag) (tag! id) (let-values (((_ of) (tag-target data))) (target of tag!)))
          ((tree) (tree id tag!) #f)
          (else (tag! id) #f))))
    (let* ((have (filter identity (map (lambda (id) (and (has-object? repo id) (target id know!))) have)))
           (theirs (make-hash-table-string))
           (seen (make-hash-table-string))
           (commits []))
      ;; first the commits: those from `wanted`, newest first, until only theirs are left
      (def (theirs! id)
        (let loop ((l [id]))
          (unless (null? l)
            (if (hash-get theirs (car l))
              (loop (cdr l))
              (begin
                (hash-put! theirs (car l) #t)
                (loop (let (c (hash-get seen (car l)))
                        (if (Commit? c) (append (Commit-parents c) (cdr l)) (cdr l)))))))))
      (for-each theirs! have)
      (def (push id q)
        (if (hash-get seen id)
          q
          (begin (hash-put! seen id #t) (enqueue (read-commit repo id) q))))
      (let (wanted (filter identity (map (lambda (id) (target id add!)) wanted)))
        (let loop ((queue (foldl push (foldl push [] wanted) have)))
          (when (ormap (lambda (c) (not (hash-get theirs (Commit-id c)))) queue)
            (let (c (car queue))
              (hash-put! seen (Commit-id c) c)
              (if (hash-get theirs (Commit-id c))
                (for-each theirs! (Commit-parents c))
                (set! commits (cons c commits)))
              (loop (foldl push (cdr queue) (Commit-parents c)))))))
      ;; then the trees: what the commits at the border have is there already
      (let (mine (filter (lambda (c) (not (hash-get theirs (Commit-id c)))) commits))
        (for-each
          (lambda (c)
            (for-each (lambda (p) (when (hash-get theirs p) (tree (Commit-tree (read-commit repo p)) know!)))
                      (Commit-parents c)))
          mine)
        (for-each (lambda (c) (add! (Commit-id c)) (tree (Commit-tree c) add!)) (reverse mine))))
    (reverse ids)))

(def (identity x) x)
