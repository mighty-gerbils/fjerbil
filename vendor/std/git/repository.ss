;;; -*- Gerbil -*-
;;; © Gerbil contributors
;;; A repository: where it is, its objects and its refs.
(import :std/encoding/zlib
        :std/crypto/random
        ./error
        ./native
        ./config
        ./object
        ./pack)
(export (struct-out Repository)
        open-repository
        discover-repository
        init-repository
        repository-config
        reload-config!
        repository-file
        common-file
        worktree-file
        read-object
        has-object?
        write-object!
        read-commit
        read-tree
        peel
        find-object
        rescan-packs!
        valid-ref-name?
        read-ref
        symbolic-ref
        head-ref
        head-id
        list-refs
        update-ref!
        delete-ref!
        set-symbolic-ref!
        write-packed-refs!
        resolve-revision
        append-reflog!
        shallow-ids)

;; The directories are absolute paths. worktree: #f for a bare repository. common-dir differs from git-dir in a linked
;; worktree. The other fields are caches.
(defstruct Repository
  ((git-dir    : :string)
   (common-dir : :string)
   (worktree   :? :string)
   settings                             ; see ./config
   stores                               ; the directories of objects, byte strings
   packs                                ; or #f: not looked at yet
   shallow                              ; a table of ids, or #f
   no-objects                           ; why its objects and refs can't be read, or #f
   no-refs)                             ; why its refs can't
  final: #t
  print: (git-dir))

(def (in dir name)
  => :string
  (string-append dir "/" name))

(def (repository-file (repo : Repository)
                      (name : :string))
  => :string
  (path->bytes (in repo.git-dir name)))

(def (common-file (repo : Repository)
                  (name : :string))
  => :string
  (path->bytes (in repo.common-dir name)))

;; name: a byte string
(def (worktree-file (repo : Repository)
                    (name : :string))
  => :string
  (unless repo.worktree
    (raise-git-error worktree-file "this repository has no files checked out:" repo.git-dir))
  (string-append (path->bytes repo.worktree) "/" name))

(def (file-text path)
  (alet (v (read-file* path))
    (bytes->path (u8vector->latin1 v))))

(def (trim str)
  => :string
  (let trim-end ((end (string-length str)))
    (if (and (fx> end 0) (char-whitespace? (string-ref str (fx- end 1))))
      (trim-end (fx- end 1))
      (let trim-start ((start 0))
        (if (and (fx< start end) (char-whitespace? (string-ref str start)))
          (trim-start (fx1+ start))
          (substring str start end))))))

(def (lines str)
  (string-split str #\newline))

(def (directory? path)
  (alet (d (file-details (string-append (path->bytes path) "/.")))
    (details-directory? d)))

(def (absolute path base)
  => :string
  (let (path (path-normalize (if (string-prefix? "/" path) path (in base path))))
    (if (and (> (string-length path) 1) (string-suffix? "/" path))
      (substring path 0 (- (string-length path) 1))
      path)))

(def (git-directory? dir)
  (and (file-details (path->bytes (in dir "HEAD")))
       (or (file-details (path->bytes (in dir "commondir")))
           (and (directory? (in dir "objects")) (directory? (in dir "refs"))))
       #t))

;; The git directory that belongs to `dir`, or #f. Two values: it, and the worktree.
(def (git-directory-of dir)
  (let (dot-git (in dir ".git"))
    (cond
     ((git-directory? dot-git) (values dot-git dir))
     ((and (not (directory? dot-git)) (file-text (path->bytes dot-git)))
      => (lambda (text)
           (if (string-prefix? "gitdir:" text)
             (let (target (absolute (trim (substring text 7 (string-length text))) dir))
               (if (git-directory? target) (values target dir) (values #f #f)))
             (values #f #f))))
     ((git-directory? dir) (values dir #f))
     (else (values #f #f)))))

;; Opens the repository of the directory `path`: its worktree, or its git directory.
;; trust?: also when it belongs to somebody else and safe.directory doesn't name it. Its settings can run programs.
(def (open-repository (path   : :string)
                      trust?: (trust? : :boolean := #f))
  => Repository
  (let*-values (((path) (absolute path (current-directory)))
                ((git-dir worktree) (git-directory-of path)))
    (unless git-dir
      (raise-git-error open-repository "not a git repository:" path))
    (let* ((common (file-text (path->bytes (in git-dir "commondir"))))
           (common-dir (if common (absolute (trim common) git-dir) git-dir))
           (owner (or worktree git-dir)))
      (unless (or trust?
                  (alet (d (file-details (string-append (path->bytes owner) "/."))) (details-ours? d))
                  (safe-directory? owner))
        (raise-git-error open-repository "this repository belongs to somebody else, and safe.directory doesn't name it:" owner))
      (let* ((settings (read-config common-dir: common-dir git-dir: git-dir))
             (repo (Repository git-dir common-dir
                               (cond
                                ((config-ref settings "core.worktree") => (cut absolute <> git-dir))
                                ((config-true? settings "core.bare") #f)
                                (worktree)
                                ((string-suffix? "/.git" git-dir) (substring git-dir 0 (- (string-length git-dir) 5)))
                                (else #f))
                               settings #f #f #f #f #f)))
        (check-format repo settings)
        (set! repo.stores (object-stores (in common-dir "objects")))
        repo))))

(def (safe-directory? dir)
  (ormap (lambda (safe)
           (or (string=? safe "*")
               (string=? (expand-home safe) dir)
               (and (string-suffix? "/*" safe)
                    (string-prefix? (substring safe 0 (- (string-length safe) 1)) (string-append dir "/")))))
         ;; not from the repository itself
         (config-ref-all (read-config) "safe.directory")))

;; What isn't known here is an error only when it's needed: the settings can be read in any case.
(def (check-format (repo : Repository) settings)
  (let (version (or (string->number (config-ref settings "core.repositoryformatversion" "0")) 0))
    (cond
     ((> version 1)
      (set! repo.no-objects "this repository has a newer format than is known here:"))
     ((not (string=? (config-ref settings "extensions.objectformat" "sha1") "sha1"))
      (set! repo.no-objects "repositories with SHA-256 ids are not supported:")))
    (set! repo.no-refs
      (or repo.no-objects
          (and (not (string=? (config-ref settings "extensions.refstorage" "files") "files"))
               "repositories that keep their refs in tables (reftable) are not supported:")))))

;; The object folders to look in: the repository's own, and those it borrows from.
;; Like git, this leaves out one that isn't there: what is missing shows when it's needed.
(def (object-stores dir)
  (let loop ((todo [dir]) (seen []))
    (cond
     ((null? todo) (map path->bytes (reverse seen)))
     ((or (member (car todo) seen) (> (length seen) 10)) (loop (cdr todo) seen))
     (else
      (let* ((dir (car todo))
             (more (file-text (path->bytes (in dir "info/alternates")))))
        (loop (append (cdr todo)
                      (if more
                        (filter-map (lambda (line)
                                      (and (not (string-empty? line))
                                           (not (string-prefix? "#" line))
                                           (directory? (if (string-prefix? "/" line) line (in dir line)))
                                           (absolute line dir)))
                                    (lines more))
                        []))
              (cons dir seen)))))))

;; Opens the repository that `path` is in, looking in the directories above it too; #f when there is none.
(def (discover-repository (path   : :string := (current-directory))
                          trust?: (trust? : :boolean := #f))
  (let loop ((dir (absolute path (current-directory))))
    (let-values (((git-dir _) (git-directory-of dir)))
      (cond
       (git-dir (open-repository dir trust?: trust?))
       ((string=? dir "/") #f)
       (else
        (let (slash (last-slash dir))
          (loop (if (= slash 0) "/" (substring dir 0 slash)))))))))

(def (last-slash str)
  => :fixnum
  (: (let loop ((i (fx- (string-length str) 1)))
       (cond
        ((fx< i 0) 0)
        ((char=? (string-ref str i) #\/) i)
        (else (loop (fx- i 1)))))
     :fixnum))

;; Makes a new repository in `path`, and the directory itself when it isn't there.
(def (init-repository (path   : :string)
                      bare?:  (bare?  : :boolean := #f)
                      branch: (branch :? :string := #f))
  => Repository
  (let* ((path (absolute path (current-directory)))
         (git-dir (if bare? path (in path ".git")))
         (branch (or branch (config-ref (read-config) "init.defaultbranch") "master")))
    (when (git-directory? git-dir)
      (raise-git-error init-repository "there is a repository already:" git-dir))
    (unless (valid-ref-name? (string-append "refs/heads/" branch))
      (raise-git-error init-repository "not a name for a branch:" branch))
    (for-each (lambda (name) (make-directories (path->bytes (in git-dir name))))
              '("objects/info" "objects/pack" "refs/heads" "refs/tags" "info"))
    (write-file/bytes (path->bytes (in git-dir "config"))
                      (string->utf8 (string-append "[core]\n\trepositoryformatversion = 0\n\tfilemode = true\n\tbare = "
                                                   (if bare? "true" "false")
                                                   (if bare? "\n" "\n\tlogallrefupdates = true\n"))))
    (write-file/bytes (path->bytes (in git-dir "HEAD")) (string->utf8 (string-append "ref: refs/heads/" branch "\n")))
    (open-repository path trust?: #t)))

(def (repository-config (repo    : Repository)
                        (key     : :string)
                        (default : :t := #f))
  (config-ref repo.settings key default))

;; To be called after changing the repository's settings.
(def (reload-config! (repo : Repository))
  => :void
  (set! repo.settings (read-config common-dir: repo.common-dir git-dir: repo.git-dir))
  (void))

;; ---- objects

(def (repository-packs (repo : Repository))
  (or repo.packs
      (let (packs
            (append-map
             (lambda (store)
               (let (dir (string-append store "/pack"))
                 (filter-map (lambda (name)
                               (and (string-suffix? ".idx" name)
                                    (let (path (string-append dir "/" (substring name 0 (- (string-length name) 4))))
                                      (and (file-details (string-append path ".pack"))
                                           (open-pack path)))))
                             (list-directory dir))))
             repo.stores))
        (set! repo.packs packs)
        packs)))

(def (append-map f list)
  (apply append (map f list)))

;; To be called when there may be new packs. Open ones stay open.
(def (rescan-packs! (repo : Repository))
  => :void
  (set! repo.packs #f)
  (void))

(def (loose-path store id)
  (string-append store "/" (substring id 0 2) "/" (substring id 2 40)))

(def (loose-object repo id)
  (let loop ((stores (Repository-stores repo)))
    (and (pair? stores)
         (or (read-file* (loose-path (car stores) id))
             (loop (cdr stores))))))

;; Two values: the pack that has the object and where it is there; #f #f when none has.
(def (packed-object (repo : Repository) id)
  (when repo.no-objects
    (raise-git-error read-object repo.no-objects repo.git-dir))
  (let (bytes (id->bytes id))
    (let loop ((packs (repository-packs repo)))
      (if (null? packs)
        (values #f #f)
        (let (at (pack-find (car packs) bytes))
          (if at
            (values (car packs) at)
            (loop (cdr packs))))))))

(def (has-object? (repo : Repository)
                  (id   : :string))
  => :boolean
  (let-values (((pack _) (packed-object repo id)))
    (or (and pack #t)
        (ormap (lambda (store) (and (file-details (loose-path store id)) #t)) repo.stores))))

;; Two values: the type (commit, tree, blob, tag) and content (a byte vector) of an object.
(def (read-object (repo : Repository)
                  (id   : :string))
  (let (again? #t)
    (let loop ()
      (let-values (((pack at) (packed-object repo id)))
        (cond
         (pack (pack-read pack at (cut read-object repo <>)))
         ((loose-object repo id) => (cut parse-loose id <>))
         (again?                        ; another program may have packed it by now
          (set! again? #f)
          (rescan-packs! repo)
          (loop))
         (else (raise-git-error read-object "object not found:" id)))))))

(def (parse-loose id packed)
  (let* ((v (uncompress packed))
         (space (find-byte v 32 0))
         (zero (and space (find-byte v 0 space)))
         (type (and zero (assoc (u8vector->latin1 v 0 space)
                                '(("commit" . commit) ("tree" . tree) ("blob" . blob) ("tag" . tag))))))
    (unless (and type (equal? (string->number (u8vector->latin1 v (fx1+ space) zero))
                              (fx- (u8vector-length v) zero 1)))
      (raise-git-error read-object "damaged object:" id))
    (values (cdr type) (subu8vector v (fx1+ zero) (u8vector-length v)))))

(def (temporary-name)
  (string-append "tmp_" (random-hex)))

(def (random-hex)
  (bytes->id (random-bytes 20)))

;; Keeps an object, and gives its id.
(def (write-object! (repo : Repository)
                    (type : :symbol)
                    (data : :u8vector))
  => :string
  (let (id (object-id type data))
    (unless (has-object? repo id)
      (let* ((store (car repo.stores))
             (path (loose-path store id))
             (temporary (string-append store "/" (temporary-name))))
        (make-directories (string-append store "/" (substring id 0 2)))
        (write-file/bytes temporary (compress (append-bytes (object-header type (u8vector-length data)) data)) #o444 new: #t)
        (rename! temporary path)))
    id))

(def (append-bytes a b)
  => :u8vector
  (let* ((n (u8vector-length a))
         (v (make-u8vector (fx+ n (u8vector-length b)))))
    (subu8vector-move! a 0 n v 0)
    (subu8vector-move! b 0 (u8vector-length b) v n)
    v))

(def (read-typed repo id want)
  (let-values (((type data) (read-object repo id)))
    (unless (eq? type want)
      (raise-git-error read-object "not a" want id))
    data))

;; The parents of a commit where a shallow history ends are left out.
(def (read-commit (repo : Repository)
                  (id   : :string))
  => Commit
  (let (c (parse-commit id (: (read-typed repo id 'commit) :u8vector)))
    (when (hash-get (shallow-table repo) id)
      (set! c.parents []))
    c))

(def (read-tree (repo : Repository)
                (id   : :string))
  => :list
  (parse-tree (: (read-typed repo id 'tree) :u8vector)))

;; The commit (or tree) that `id` is, or that a tag with this id is about.
(def (peel (repo : Repository)
           (id   : :string)
           (want : :symbol := 'commit))
  => :string
  (let-values (((type data) (read-object repo id)))
    (cond
     ((eq? type want) id)
     ((eq? type 'tag)
      (let-values (((_ target) (tag-target data)))
        (peel repo target want)))
     ((and (eq? type 'commit) (eq? want 'tree))
      (Commit-tree (parse-commit id data)))
     (else (raise-git-error peel "this is no" want (string-append "but a " (symbol->string type) ":") id)))))

;; The whole id of the only object whose id begins with `prefix`, or #f.
(def (find-object (repo   : Repository)
                  (prefix : :string))
  (let (n (string-length prefix))
    (and (fx<= 4 n 40)
         (object-id? (string-append prefix (make-string (fx- 40 n) #\0)))
         (if (fx= n 40)
           (and (has-object? repo prefix) prefix)
           (let* ((found (make-hash-table-string))
                  (first (substring prefix 0 2))
                  (rest (substring prefix 2 n)))
             (for-each
               (lambda (pack)
                 (let* ((id (id->bytes (string-append prefix (make-string (fx- 40 n) #\0))))
                        (at (pack-find pack id n)))
                   (cond
                    ((eq? at 'ambiguous) (hash-put! found "a" #t) (hash-put! found "b" #t))
                    (at (hash-put! found (bytes->id id) #t)))))
               (repository-packs repo))
             (for-each
               (lambda (store)
                 (for-each (lambda (name)
                             (when (and (string-prefix? rest name) (object-id? (string-append first name)))
                               (hash-put! found (string-append first name) #t)))
                           (list-directory (string-append store "/" first))))
               repo.stores)
             (let (ids (hash-keys found))
               (and (pair? ids) (null? (cdr ids)) (car ids))))))))

(def (shallow-table (repo : Repository))
  (or repo.shallow
      (let ((table (make-hash-table-string))
            (text (file-text (common-file repo "shallow"))))
        (when text
          (for-each (lambda (line)
                      (when (object-id? (trim line))
                        (hash-put! table (trim line) #t)))
                    (lines text)))
        (set! repo.shallow table)
        table)))

;; The commits that a shallow history ends with.
(def (shallow-ids (repo : Repository))
  => :list
  (hash-keys (shallow-table repo)))

;; ---- refs

;; Whether git allows this name. Names come from servers and become names of files.
(def (valid-ref-name? (name : :string))
  => :boolean
  (and (not (string-empty? name))
       (not (string-suffix? "." name))
       (not (string-suffix? "/" name))  ; string-split leaves out an empty last part
       (not (string-contains name ".."))
       (not (string-contains name "@{"))
       (not (string=? name "@"))
       (andmap (lambda (part)
                 (and (not (string-empty? part))
                      (not (string-prefix? "." part))
                      (not (string-suffix? ".lock" part))))
               (string-split name #\/))
       (let loop ((i 0))
         (or (fx= i (string-length name))
             (let (c (string-ref name i))
               (and (char>? c #\space)
                    (not (char=? c #\delete))
                    (not (memv c '(#\~ #\^ #\: #\? #\* #\[ #\\)))
                    (loop (fx1+ i))))))))

(def (ref-file repo name)
  (unless (or (valid-ref-name? name))
    (raise-git-error read-ref "not a name for a ref:" name))
  (if (and (string-prefix? "refs/" name)
           (not (string-prefix? "refs/bisect/" name))
           (not (string-prefix? "refs/worktree/" name)))
    (common-file repo name)
    (repository-file repo name)))

(def (packed-refs (repo : Repository))
  (when repo.no-refs
    (raise-git-error read-ref repo.no-refs repo.git-dir))
  (let (text (file-text (common-file repo "packed-refs")))
    (if text
      (filter-map
       (lambda (line)
         (and (fx> (string-length line) 41)
              (char=? (string-ref line 40) #\space)
              (object-id? (substring line 0 40))
              (cons (substring line 41 (string-length line)) (substring line 0 40))))
       (lines text))
      [])))

;; What a ref says: an id, "ref: name", or #f.
(def (raw-ref repo name)
  (let (text (file-text (ref-file repo name)))
    (cond
     ((and text (not (string-empty? (trim text)))) (trim text))
     ((assoc name (packed-refs repo)) => cdr)
     (else #f))))

(def (symbolic-target text)
  (and text
       (string-prefix? "ref:" text)
       (trim (substring text 4 (string-length text)))))

;; The name that a symbolic ref stands for, or #f.
(def (symbolic-ref (repo : Repository)
                   (name : :string))
  (symbolic-target (raw-ref repo name)))

;; The id that a ref has, also through other refs; #f when there is no such ref.
(def (read-ref (repo : Repository)
               (name : :string))
  (let loop ((name name) (depth 0))
    (let* ((text (raw-ref repo name))
           (target (symbolic-target text)))
      (cond
       ((not text) #f)
       (target (and (< depth 5) (loop target (+ depth 1))))
       ;; FETCH_HEAD has more after the id
       ((and (>= (string-length text) 40) (object-id? (substring text 0 40))
             (not (Repository-no-refs repo)))
        (substring text 0 40))
       (else (raise-git-error read-ref "damaged ref:" name))))))

;; The branch that is checked out, as refs/heads/…, also when it has no commits yet; #f when a commit itself is.
(def (head-ref (repo : Repository))
  (symbolic-ref repo "HEAD"))

(def (head-id (repo : Repository))
  (read-ref repo "HEAD"))

;; All refs whose names begin with `prefix`, sorted: (name . id) …
(def (list-refs (repo   : Repository)
                (prefix : :string := "refs/"))
  => :list
  (let (table (make-hash-table-string))
    (for-each (lambda (p) (hash-put! table (car p) (cdr p))) (packed-refs repo))
    (let walk ((dir "refs"))
      (for-each
        (lambda (bytes)
          (let* ((name (string-append dir "/" (bytes->path bytes)))
                 (details (file-details (common-file repo name))))
            (cond
             ((not details))
             ((details-directory? details) (walk name))
             ((valid-ref-name? name)
              (let (id (with-catch (lambda (_) #f) (cut read-ref repo name)))
                (if id (hash-put! table name id) (hash-remove! table name)))))))
        (list-directory (common-file repo dir))))
    (list-sort (lambda (a b) (string<? (car a) (car b)))
               (filter (lambda (p) (string-prefix? prefix (car p))) (hash->list table)))))

(def (write-ref-file repo name text)
  (let* ((path (ref-file repo name))
         (lock (string-append path ".lock")))
    (make-directories (substring path 0 (last-slash path)))
    (write-file/bytes lock (string->utf8 text) new: #t)
    (with-catch
     (lambda (e) (remove-file lock) (raise e))
     (lambda ()
       (clear-empty-directories path)
       (rename! lock path)))))

;; Empty directories can be left from deleted refs.
(def (clear-empty-directories path)
  (alet (d (file-details path))
    (when (details-directory? d)
      (for-each (lambda (name) (clear-empty-directories (string-append path "/" name))) (list-directory path))
      (remove-directory path))))

;; Gives a ref an id. A symbolic ref stays: what it stands for is changed. log: a line for the log of the ref.
(def (update-ref! (repo : Repository)
                  (name : :string)
                  (id   : :string)
                  log:  (log :? :string := #f))
  => :void
  (let* ((target (or (symbolic-ref repo name) name))
         (old (or (read-ref repo target) null-id)))
    (write-ref-file repo target (string-append id "\n"))
    (when log
      (append-reflog! repo target old id log)
      (cond
       ((not (string=? target name)) (append-reflog! repo name old id log))
       ((equal? (head-ref repo) name) (append-reflog! repo "HEAD" old id log))))
    (void)))

(def (set-symbolic-ref! (repo   : Repository)
                        (name   : :string)
                        (target : :string))
  => :void
  (unless (valid-ref-name? target)
    (raise-git-error set-symbolic-ref! "not a name for a ref:" target))
  (write-ref-file repo name (string-append "ref: " target "\n"))
  (void))

(def (delete-ref! (repo : Repository)
                  (name : :string))
  => :void
  (let (packed (packed-refs repo))
    (when (assoc name packed)
      (write-packed-refs! repo (filter (lambda (p) (not (string=? (car p) name))) packed)))
    (remove-file (ref-file repo name))
    (remove-file (common-file repo (string-append "logs/" name)))
    (void)))

;; refs: (name . id) …, all that packed-refs shall have.
(def (write-packed-refs! (repo : Repository)
                         (refs : :list))
  => :void
  (let* ((path (common-file repo "packed-refs"))
         (lock (string-append path ".lock"))
         (sorted (list-sort (lambda (a b) (string<? (path->bytes (car a)) (path->bytes (car b)))) refs)))
    (write-file/bytes lock
      (string->utf8
       (apply string-append "# pack-refs with: sorted \n"
         (map (lambda (p) (string-append (cdr p) " " (car p) "\n")) sorted)))
      new: #t)
    (rename! lock path)
    (void)))

(def (who repo)
  (let ((name (or (getenv "GIT_COMMITTER_NAME" #f) (repository-config repo "user.name") (getenv "USER" #f) "unknown"))
        (email (or (getenv "GIT_COMMITTER_EMAIL" #f) (repository-config repo "user.email") "unknown"))
        (time (inexact->exact (floor (time->seconds (current-time))))))
    (string-append name " <" email "> " (number->string time) " +0000")))

(def (append-reflog! (repo    : Repository)
                     (name    : :string)
                     (old     : :string)
                     (new     : :string)
                     (message : :string))
  => :void
  (when (and (config-true? repo.settings "core.logallrefupdates" (and repo.worktree #t))
             (or (string=? name "HEAD")
                 (ormap (cut string-prefix? <> name) '("refs/heads/" "refs/remotes/" "refs/notes/"))))
    (let (path (if (string=? name "HEAD")
                 (repository-file repo "logs/HEAD")
                 (common-file repo (string-append "logs/" name))))
      (make-directories (substring path 0 (last-slash path)))
      (append-file/bytes path
        (string->utf8 (string-append old " " new " " (who repo) "\t" message "\n")))))
  (void))

;; ---- names of commits

;; The id that a name stands for, or #f: an id or its beginning, HEAD, a ref, a tag, a branch, a remote's branch;
;; then any of ~3 ^2 ^{commit} ^{tree}.
(def (resolve-revision (repo : Repository)
                       (name : :string))
  (let* ((end (string-length name))
         (cut-at (let loop ((i 0))
                   (if (or (fx= i end) (memv (string-ref name i) '(#\~ #\^))) i (loop (fx1+ i))))))
    (let loop ((id (resolve-name repo (if (fx= cut-at 0) "HEAD" (substring name 0 cut-at)))) (at cut-at))
      (if (or (not id) (fx= at end))
        id
        (let (op (string-ref name at))
          (if (and (char=? op #\^) (fx< (fx1+ at) end) (char=? (string-ref name (fx1+ at)) #\{))
            (let* ((close (or (string-index name #\} at) (raise-git-error resolve-revision "not a revision:" name)))
                   (want (substring name (fx+ at 2) close)))
              (loop (peel repo id (if (string-empty? want) 'commit (string->symbol want))) (fx1+ close)))
            (let digits ((to (fx1+ at)))
              (if (and (fx< to end) (char-numeric? (string-ref name to)))
                (digits (fx1+ to))
                (let (n (if (fx= to (fx1+ at)) 1 (string->number (substring name (fx1+ at) to))))
                  (loop (cond
                         ((char=? op #\~) (ancestor repo id n))
                         ((not (char=? op #\^)) (raise-git-error resolve-revision "not a revision:" name))
                         ((= n 0) (peel repo id))
                         (else
                          (let (parents (Commit-parents (read-commit repo (peel repo id))))
                            (and (<= n (length parents)) (list-ref parents (- n 1))))))
                        to))))))))))

(def (ancestor repo id n)
  (let loop ((id (peel repo id)) (n n))
    (if (= n 0)
      id
      (let (parents (Commit-parents (read-commit repo id)))
        (and (pair? parents) (loop (car parents) (- n 1)))))))

(def (resolve-name repo name)
  (cond
   ((and (object-id? name) (has-object? repo name)) name)
   ((not (valid-ref-name? name)) #f)
   (else
    (or (ormap (lambda (prefix) (read-ref repo (string-append prefix name)))
               '("" "refs/" "refs/tags/" "refs/heads/" "refs/remotes/"))
        (read-ref repo (string-append "refs/remotes/" name "/HEAD"))
        (find-object repo (string-downcase name))))))
