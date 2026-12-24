;;; -*- Gerbil -*-
;;; © Gerbil contributors
;;; The files that are checked out: what has changed, and changing them to another commit.
(import ./error
        ./native
        ./config
        ./object
        ./repository
        ./index
        ./pattern)
(export (struct-out Change)
        status
        flatten-tree
        checkout-tree!
        checkout!
        safe-path?)

;; One file that isn't as in the last commit. path: an ordinary string; a directory of which nothing is known to git
;; ends in /. staged: what the index says against the commit: #f (the same), 'added, 'modified, 'deleted or 'conflict.
;; unstaged: what the file says against the index: #f, 'modified, 'deleted or 'untracked.
(defstruct Change
  ((path : :string)
   staged
   unstaged)
  final: #t
  transparent: #t)

;; The files of a tree and all below it: a table from name (a byte string) to TreeEntry.
(def (flatten-tree (repo : Repository)
                   (id   : :string))
  (let (table (make-hash-table-string))
    (let walk ((id id) (dir ""))
      (for-each
        (lambda (e)
          (let (name (string-append dir (TreeEntry-name e)))
            (if (eq? (tree-entry-kind e) 'tree)
              (walk (TreeEntry-id e) (string-append name "/"))
              (hash-put! table name e))))
        (read-tree repo id)))
    table))

(def (worktree-attributes repo)
  (new-attributes repo
    (lambda (dir)
      (let* ((path (worktree-file repo (string-append dir ".gitattributes")))
             (d (file-details path)))
        (and d (details-regular? d) (read-file* path))))))

;; The mode that git has for a file: links, programs and other files are all it knows.
(def (git-mode repo d old)
  (cond
   ((details-symlink? d) #o120000)
   ((not (config-true? (Repository-settings repo) "core.filemode" #t))
    (if (and old (fx= (fxand old #o170000) #o100000)) old #o100644))
   ((fx= 0 (fxand (details-mode d) #o100)) #o100644)
   (else #o100755)))

;; Whether the file of an index entry has changed: #f, 'modified or 'deleted.
(def (entry-change repo (index : Index) attributes (e : IndexEntry))
  (let* ((path (worktree-file repo e.name))
         (d (file-details path)))
    (cond
     ((fxbit-set? 14 e.extended) #f)    ; not checked out on purpose
     ((not d) 'deleted)
     ((eq? (index-entry-kind e) 'commit)
      (cond
       ((not (details-directory? d)) 'deleted)
       ((submodule repo e.name)
        => (lambda (sub)
             (and (or (not (equal? (head-id sub) e.id)) (pair? (status sub)))
                  'modified)))
       (else #f)))
     ((details-directory? d) 'deleted)
     ((not (or (details-regular? d) (details-symlink? d))) 'modified)
     ((not (fx= (git-mode repo d e.mode) e.mode))
      ;; without links in the worktree they are files
      (if (and (eq? (index-entry-kind e) 'link) (not (config-true? (Repository-settings repo) "core.symlinks" #t)))
        (and (not (string=? (object-id 'blob (read-file/bytes path)) e.id)) 'modified)
        'modified))
     ((entry-unchanged? index e d) #f)
     (else
      (let (data (if (details-symlink? d)
                   (read-link path)
                   (to-repository attributes e.name (read-file/bytes path)
                                  (lambda ()
                                    (and (has-object? repo e.id)
                                         (let-values (((_ data) (read-object repo e.id))) data))))))
        (and (not (string=? (object-id 'blob data) e.id))
             'modified))))))

;; the repository of a submodule, or #f when it isn't there
(def (submodule repo name)
  (let (path (bytes->path (worktree-file repo name)))
    (and (file-details (path->bytes (string-append path "/.git")))
         (with-catch (lambda (_) #f) (cut open-repository path)))))

;; The files that have changed since the last commit, sorted.
;; untracked?: also those that git doesn't know, but not the ignored ones.
(def (status (repo : Repository)
             untracked?: (untracked? : :boolean := #t))
  => :list
  (let* ((index (read-index repo))
         (entries (Index-entries index))
         (attributes (worktree-attributes repo))
         (head (head-id repo))
         (committed (if head (flatten-tree repo (peel repo head 'tree)) (make-hash-table-string)))
         (known (make-hash-table-string))
         (changes []))
    (def (add! name staged unstaged)
      (when (or staged unstaged)
        (set! changes (cons (Change (bytes->path name) staged unstaged) changes))))
    (let loop ((l entries) (last #f))
      (unless (null? l)
        (let* ((e (car l))
               (name (IndexEntry-name e))
               (old (hash-get committed name)))
          (hash-put! known name #t)
          (cond
           ((fx> (IndexEntry-stage e) 0)
            (unless (equal? name last)
              (add! name 'conflict #f)))
           (else
            (add! name
                  (cond
                   ((fxbit-set? 13 (IndexEntry-extended e)) #f)
                   ((not old) 'added)
                   ((and (string=? (TreeEntry-id old) (IndexEntry-id e))
                         (fx= (normal-mode (TreeEntry-mode old)) (IndexEntry-mode e)))
                    #f)
                   (else 'modified))
                  (entry-change repo index attributes e))))
          (loop (cdr l) name))))
    (hash-for-each (lambda (name _)
                     (unless (hash-get known name)
                       (add! name 'deleted #f)))
                   committed)
    (when untracked?
      (for-each (cut add! <> #f 'untracked) (untracked-files repo known entries)))
    (list-sort (lambda (a b) (string<? (path->bytes (Change-path a)) (path->bytes (Change-path b)))) changes)))

;; old repositories have other modes too, like 100664
(def (normal-mode mode)
  => :fixnum
  (: (if (fx= (fxand mode #o170000) #o100000)
       (if (fx= 0 (fxand mode #o100)) #o100644 #o100755)
       mode)
     :fixnum))

(def (untracked-files repo known entries)
  (let ((ignores (new-ignores repo))
        (directories (make-hash-table-string))  ; those with files that git knows
        (found []))
    (for-each
      (lambda (e)
        (let (name (IndexEntry-name e))
          (let up ((slash (string-index-back name (string-length name))))
            (when slash
              (let (dir (substring name 0 slash))
                (unless (hash-get directories dir)
                  (hash-put! directories dir #t)
                  (up (string-index-back name slash))))))))
      entries)
    (def (add! name) (set! found (cons name found)))
    (def (each dir f)                   ; what is in a directory and not ignored; (f name directory?)
      (for-each
        (lambda (last)
          (let (name (string-append dir last))
            (unless (or (string-ci=? last ".git") (hash-get known name))
              (let (d (file-details (worktree-file repo name)))
                (when d
                  (let (directory? (details-directory? d))
                    (when (and (or directory? (details-regular? d) (details-symlink? d))
                               (or (and directory? (hash-get directories name))
                                   (not (ignored? ignores name directory?))))
                      (f name directory?))))))))
        (list-directory (worktree-file repo dir))))
    (def (any-file? dir)
      (let/cc return
        (each dir (lambda (name directory?)
                    (when (or (not directory?) (repository-in? repo name) (any-file? (string-append name "/")))
                      (return #t))))
        #f))
    (let walk ((dir ""))
      (each dir
        (lambda (name directory?)
          (cond
           ((not directory?) (add! name))
           ((hash-get directories name) (walk (string-append name "/")))
           ((or (repository-in? repo name) (any-file? (string-append name "/"))) (add! (string-append name "/")))))))
    found))

(def (repository-in? repo name)
  (and (file-details (worktree-file repo (string-append name "/.git"))) #t))

(def (string-index-back str end)
  (let loop ((i (fx- end 1)))
    (cond
     ((fx< i 0) #f)
     ((char=? (string-ref str i) #\/) i)
     (else (loop (fx- i 1))))))

;; ---- checking out

;; Whether a name from a tree (a byte string) may become a file: not outside of the worktree, and nothing that some
;; system takes for .git. Trees come from anywhere.
(def (safe-path? (path : :string))
  => :boolean
  (and (not (string-empty? path))
       (not (string-prefix? "/" path))
       (not (string-suffix? "/" path))  ; string-split leaves out an empty last part
       (andmap (lambda (part)
                 (and (not (member part '("" "." "..")))
                      (not (string-index part #\\))
                      (let (plain (plain-name part))
                        (not (member plain '(".git" "git~1"))))))
               (string-split path #\/))))

;; what Windows (dots and blanks at the end, streams after a colon) and macOS (characters that it leaves out) make of it
(def (plain-name part)
  (let* ((part (let (colon (string-index part #\:)) (if colon (substring part 0 colon) part)))
         (part (let loop ((end (string-length part)))
                 (if (and (> end 0) (memv (string-ref part (- end 1)) '(#\. #\space))) (loop (- end 1)) (substring part 0 end))))
         (chars (let loop ((l (string->list part)))
                  (cond
                   ((null? l) [])
                   ((and (memv (car l) '(#\xe2 #\xef)) (pair? (cdr l)) (pair? (cddr l))) (loop (cdddr l)))
                   (else (cons (char-downcase (car l)) (loop (cdr l))))))))
    (list->string chars)))

(def (parent-names name)
  (let loop ((i 0) (names []))
    (let (slash (string-index name #\/ i))
      (if slash
        (loop (fx1+ slash) (cons (substring name 0 slash) names))
        (reverse names)))))

;; Changes the worktree and the index from what the index has to the files of `tree`.
;; force?: also files that were changed, or that are in the way. Without it these are an error, before anything is done.
;; progress: called with 'checkout, how many files are done, and how many there are.
(def (checkout-tree! (repo : Repository)
                     (tree : :string)
                     force?:   (force?   : :boolean := #f)
                     progress: (progress : :procedure := void))
  => :void
  (let ((wanted (flatten-tree repo tree))
        (symlinks? (config-true? repo.settings "core.symlinks" #t)))
    (hash-for-each
     (lambda (name _)
       (unless (safe-path? name)
         (raise-git-error checkout-tree! "this commit has a file with a name that is not safe:" (bytes->path name)))
       (for-each (lambda (dir)
                   (when (hash-get wanted dir)
                     (raise-git-error checkout-tree! "damaged tree: a file and a directory have the name" (bytes->path dir))))
                 (parent-names name)))
     wanted)
    (lock-index! repo)
    (with-catch
     (lambda (e)
       (unlock-index! repo)
       (raise e))
     (lambda ()
       (let* ((index (read-index repo))
              (attributes (worktree-attributes repo))
              (current (make-hash-table-string))
              (keep [])                 ; entries that stay as they are
              (write [])                ; names
              (remove [])
              (trouble []))
         (def (complain! name) (set! trouble (cons (bytes->path name) trouble)))
         (for-each
           (lambda (e)
             (let* ((name (IndexEntry-name e))
                    (want (hash-get wanted name))
                    (conflict? (fx> (IndexEntry-stage e) 0))
                    (same? (and want (not conflict?)
                                (string=? (TreeEntry-id want) (IndexEntry-id e))
                                (fx= (normal-mode (TreeEntry-mode want)) (IndexEntry-mode e)))))
               (hash-put! current name #t)
               (cond
                (conflict?
                 (unless force? (complain! name))
                 (if want (set! write (cons name write)) (set! remove (cons name remove))))
                ((and same? (not force?)) (set! keep (cons e keep)))
                (else
                 (let (change (entry-change repo index attributes e))
                   (cond
                    ((and same? (not change)) (set! keep (cons e keep)))
                    (else
                     (when (and change (not force?) (not (eq? change 'deleted)))
                       (complain! name))
                     (if want (set! write (cons name write)) (set! remove (cons name remove))))))))))
           (Index-entries index))
         (let (new [])
           (hash-for-each (lambda (name _) (unless (hash-get current name) (set! new (cons name new)))) wanted)
           (unless force?
             (for-each
               (lambda (name)
                 (when (in-the-way? repo current name)
                   (complain! name)))
               new))
           (set! write (append new write)))
         (unless (null? trouble)
           (raise-git-error checkout-tree! "these files would be lost:"
                            (string-join (list-sort string<? (delete-doubles trouble)) ", ")))
         (for-each (cut remove-checked-out! repo <>) (delete-doubles remove))
         ;; Links last, so that no file is written through one of them.
         (let* ((names (list-sort string<? (delete-doubles write)))
                (link? (lambda (name) (eq? (tree-entry-kind (hash-ref wanted name)) 'link)))
                (names (append (filter (lambda (n) (not (link? n))) names) (filter link? names)))
                (total (length names))
                (attributes (tree-attributes repo wanted))
                (ready (make-hash-table-string)))
           (let loop ((l names) (done 0) (entries []))
             (if (null? l)
               (write-index! repo (append entries keep))
               (let (entry (write-out! repo attributes ready (car l) (hash-ref wanted (car l)) symlinks?))
                 (progress 'checkout (+ done 1) total)
                 (loop (cdr l) (+ done 1) (cons entry entries)))))))))
    (void)))

(def (delete-doubles names)
  (let (seen (make-hash-table-string))
    (filter (lambda (n) (and (not (hash-get seen n)) (begin (hash-put! seen n #t) #t))) names)))

;; the attributes come from the commit too: its files aren't there yet
(def (tree-attributes repo wanted)
  (new-attributes repo
    (lambda (dir)
      (let (e (hash-get wanted (string-append dir ".gitattributes")))
        (and e (eq? (tree-entry-kind e) 'blob)
             (let-values (((_ data) (read-object repo (TreeEntry-id e)))) data))))))

;; whether a file is where a new one shall go, or where a directory for it shall be, that git doesn't know
(def (in-the-way? repo current name)
  (or (let (d (file-details (worktree-file repo name)))
        (and d
             (if (details-directory? d)
               ;; one that only has files that go away is no trouble
               (let look ((dir name))
                 (ormap (lambda (last)
                          (let* ((n (string-append dir "/" last)) (d (file-details (worktree-file repo n))))
                            (cond
                             ((not d) #f)
                             ((details-directory? d) (look n))
                             (else (not (hash-get current n))))))
                        (list-directory (worktree-file repo dir))))
               #t)))
      (ormap (lambda (dir)
               (let (d (file-details (worktree-file repo dir)))
                 (and d (not (details-directory? d)) (not (hash-get current dir)))))
             (parent-names name))))

;; whether all directories above a name are directories, and no links
(def (real-parents? repo name)
  (andmap (lambda (dir)
            (let (d (file-details (worktree-file repo dir)))
              (and d (details-directory? d))))
          (parent-names name)))

(def (remove-checked-out! repo name)
  (when (real-parents? repo name)
    (let* ((path (worktree-file repo name))
           (d (file-details path)))
      (when d
        (if (details-directory? d)
          (remove-directory path)       ; a submodule, when it's empty
          (remove-file path)))
      (let up ((dirs (reverse (parent-names name))))
        (when (and (pair? dirs) (remove-directory (worktree-file repo (car dirs))))
          (up (cdr dirs)))))))

(def (remove-all! path)
  (let (d (file-details path))
    (when d
      (if (details-directory? d)
        (begin
          (for-each (lambda (name) (remove-all! (string-append path "/" name))) (list-directory path))
          (remove-directory path))
        (remove-file path)))))

(def (make-parents! repo ready name)
  (for-each
    (lambda (dir)
      (unless (hash-get ready dir)
        (let* ((path (worktree-file repo dir))
               (d (file-details path)))
          (unless (and d (details-directory? d))
            (when d (remove-file path))
            (make-directory path))
          (hash-put! ready dir #t))))
    (parent-names name)))

;; Writes a file; gives its entry for the index.
(def (write-out! repo attributes ready name (want : TreeEntry) symlinks?)
  (let ((path (worktree-file repo name))
        (kind (tree-entry-kind want))
        (mode (normal-mode want.mode)))
    ;; what was known of directories is not enough for a link: another link may be above it
    (make-parents! repo (if (eq? kind 'link) (make-hash-table-string) ready) name)
    (let (d (file-details path))
      (when (and d (not (and (eq? kind 'commit) (details-directory? d))))
        (remove-all! path)))
    (case kind
      ((commit) (make-directory path))
      (else
       (let-values (((type data) (read-object repo want.id)))
         (unless (eq? type 'blob)
           (raise-git-error checkout-tree! "damaged tree"))
         (if (and (eq? kind 'link) symlinks?)
           (make-link (u8vector->latin1 data) path)
           (write-file/bytes path (if (eq? kind 'link) data (to-worktree attributes name data))
                             (if (fx= mode #o100755) #o777 #o666)
                             new: #t)))))
    (file-entry name mode want.id (: (file-details path) :u8vector))))

;; Checks out a branch (its short name, which must be there), or a commit by its id, which leaves no branch checked out.
(def (checkout! (repo : Repository)
                (name : :string)
                force?:   (force?   : :boolean := #f)
                progress: (progress : :procedure := void))
  => :void
  (let* ((branch (string-append "refs/heads/" name))
         (tip (and (valid-ref-name? branch) (read-ref repo branch)))
         (id (or tip (resolve-revision repo name) (raise-git-error checkout! "no such branch or commit:" name)))
         (commit (peel repo id))
         (old (head-id repo))
         (from (or (head-ref repo) old "")))
    (checkout-tree! repo (peel repo commit 'tree) force?: force? progress: progress)
    (if tip
      (set-symbolic-ref! repo "HEAD" branch)
      (write-file/bytes (repository-file repo "HEAD") (string->utf8 (string-append commit "\n"))))
    (append-reflog! repo "HEAD" (or old null-id) commit
                    (string-append "checkout: moving from "
                                   (if (string-prefix? "refs/heads/" from) (substring from 11 (string-length from)) from)
                                   " to " name))))
