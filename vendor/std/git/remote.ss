;;; -*- Gerbil -*-
;;; © Gerbil contributors
;;; Other repositories: their addresses in the settings, and fetching from them, pushing to them, and cloning them.
(import :std/crypto/random
        :std/io
        ./error
        ./native
        ./config
        ./object
        ./pack
        ./repository
        ./history
        ./address
        ./transport
        ./worktree)
(export (struct-out RefUpdate)
        remote-names
        remote-url
        add-remote!
        remove-remote!
        set-upstream!
        upstream-of
        fetch!
        push!
        clone!)

;; What became of one ref. name: here, when fetching, or #f when nothing here was to follow it; on the server, when
;; pushing. old, new: ids, or #f. status: 'new, 'updated, 'forced, 'deleted, 'same,
;; 'fetched (nothing here was to follow it) or 'rejected; then reason says why.
(defstruct RefUpdate
  ((name :? :string)
   (old  :? :string)
   (new  :? :string)
   (status : :symbol)
   reason)
  final: #t
  transparent: #t)

(def (from str n)
  => :string
  (substring str n (string-length str)))

(def (append-map f list)
  (apply append (map f list)))

;; ---- settings

;; "remote.x.url" gives x
(def (remote-of key)
  (and (string-prefix? "remote." key)
       (let loop ((i (fx- (string-length key) 1)))
         (cond
          ((fx<= i 7) #f)
          ((char=? (string-ref key i) #\.)
           (and (member (from key (fx1+ i)) '("url" "pushurl")) (substring key 7 i)))
          (else (loop (fx- i 1)))))))

;; The names of the remotes, sorted.
(def (remote-names (repo : Repository))
  => :list
  (let loop ((l (list-sort string<? (filter-map (lambda (p) (remote-of (car p))) repo.settings))) (names []))
    (cond
     ((null? l) (reverse names))
     ((and (pair? names) (string=? (car l) (car names))) (loop (cdr l) names))
     (else (loop (cdr l) (cons (car l) names))))))

;; The address of a remote, as url.<base>.insteadOf makes it, or #f when there is no such remote.
(def (remote-url (repo : Repository)
                 (name : :string)
                 push?: (push? : :boolean := #f))
  (let* ((pushurl (and push? (repository-config repo (string-append "remote." name ".pushurl"))))
         (url (or pushurl (repository-config repo (string-append "remote." name ".url")))))
    (and url
         (rewrite-address repo.settings url push?: (and push? (not pushurl))))))

(def (config-file repo)
  (string-append (Repository-common-dir repo) "/config"))

(def (add-remote! (repo : Repository)
                  (name : :string)
                  (url  : :string))
  => :void
  (unless (valid-ref-name? (string-append "refs/remotes/" name "/x"))
    (raise-git-error add-remote! "not a name for a remote:" name))
  (when (member name (remote-names repo))
    (raise-git-error add-remote! "there is a remote with this name already:" name))
  (config-set! (config-file repo) (string-append "remote." name ".url") url)
  (config-set! (config-file repo) (string-append "remote." name ".fetch")
               (string-append "+refs/heads/*:refs/remotes/" name "/*"))
  (reload-config! repo))

(def (remove-remote! (repo : Repository)
                     (name : :string))
  => :void
  (config-unset-section! (config-file repo) (string-append "remote." name))
  (for-each (lambda (p) (delete-ref! repo (car p))) (list-refs repo (string-append "refs/remotes/" name "/")))
  (reload-config! repo))

;; Two values: the remote and the ref there that a branch (its short name) follows, or #f #f.
(def (upstream-of (repo   : Repository)
                  (branch : :string))
  (values (repository-config repo (string-append "branch." branch ".remote"))
          (repository-config repo (string-append "branch." branch ".merge"))))

(def (set-upstream! (repo   : Repository)
                    (branch : :string)
                    (remote : :string)
                    (ref    : :string))
  => :void
  (config-set! (config-file repo) (string-append "branch." branch ".remote") remote)
  (config-set! (config-file repo) (string-append "branch." branch ".merge") ref)
  (reload-config! repo))

;; ---- refspecs: [+]source[:destination], where each can have one *

(defstruct Refspec
  ((source : :string)
   (destination :? :string)
   (force? : :boolean)
   (negative? : :boolean))
  final: #t)

(def (parse-refspec str)
  => Refspec
  (let* ((negative? (string-prefix? "^" str))
         (force? (string-prefix? "+" str))
         (str (if (or force? negative?) (from str 1) str))
         (colon (string-index str #\:))
         (source (if colon (substring str 0 colon) str))
         (destination (and colon (from str (fx1+ colon)))))
    (Refspec source (and destination (not (string-empty? destination)) destination) force? negative?)))

;; what the * of `pattern` is for in `name`; "" for the same names, #f when it doesn't fit
(def (pattern-fit pattern name)
  (let (star (string-index pattern #\*))
    (if star
      (let ((before (substring pattern 0 star)) (after (from pattern (fx1+ star))))
        (and (string-prefix? before name)
             (string-suffix? after name)
             (fx>= (string-length name) (fx+ (string-length before) (string-length after)))
             (substring name (string-length before) (fx- (string-length name) (string-length after)))))
      (and (string=? pattern name) ""))))

(def (pattern-fill pattern part)
  (let (star (string-index pattern #\*))
    (if star
      (string-append (substring pattern 0 star) part (from pattern (fx1+ star)))
      pattern)))

(def +places+ '("" "refs/" "refs/tags/" "refs/heads/" "refs/remotes/"))

;; What a refspec asks for of the server's refs: (name id destination force?) …
(def (select-refs (spec : Refspec) refs)
  (cond
   ((string-index spec.source #\*)
    (filter-map (lambda (p)
                  (let (part (pattern-fit spec.source (car p)))
                    (and part
                         [(car p) (cdr p) (and spec.destination (pattern-fill spec.destination part)) spec.force?])))
                refs))
   ((and (object-id? spec.source))
    [[spec.source spec.source spec.destination spec.force?]])
   (else
    (let* ((source (if (string-empty? spec.source) "HEAD" spec.source))
           (found (ormap (lambda (place) (assoc (string-append place source) refs)) +places+)))
      (unless found
        (raise-git-error fetch! "the server has no ref" source))
      [[(car found) (cdr found)
        (and spec.destination
             (cond
              ((string-prefix? "refs/" spec.destination) spec.destination)
              ((string-prefix? "refs/tags/" (car found)) (string-append "refs/tags/" spec.destination))
              (else (string-append "refs/heads/" spec.destination))))
        spec.force?]]))))

;; ---- fetching

(def (temporary-pack repo)
  (let (dir (common-file repo "objects/pack"))
    (make-directories dir)
    (string-append dir "/tmp_" (bytes->id (random-bytes 20)))))

;; Takes a pack that was written to `path`.pack into the repository.
(def (adopt-pack! repo path progress)
  (let* ((sum (index-pack path progress: progress))
         (target (common-file repo (string-append "objects/pack/pack-" sum))))
    (sync-file (string-append path ".pack"))
    (rename! (string-append path ".pack") (string-append target ".pack"))
    (rename! (string-append path ".idx") (string-append target ".idx"))
    (rescan-packs! repo)))

(def (with-temporary-pack repo proc)
  (let (path (temporary-pack repo))
    (def (clean)
      (remove-file (string-append path ".pack"))
      (remove-file (string-append path ".idx")))
    (with-catch
     (lambda (e) (clean) (raise e))
     (lambda () (proc path)))))

;; Sideband: 1 is the pack, 2 is for the person, 3 is an error.
(def (for-each-band reader progress f)
  (let (rest "")
    (let loop ()
      (let (packet (read-packet reader))
        (cond
         ((eof-object? packet) (raise-git-error fetch! "the server hung up"))
         ((eq? packet 'flush) (void))
         ((fx= 0 (u8vector-length packet)) (loop))
         (else
          (case (u8vector-ref packet 0)
            ((1) (f packet 1))
            ((2) (progress 'remote (bytes->text packet 1) #f))
            ((3) (raise-git-error fetch! "the server says:" (packet-text (subu8vector packet 1 (u8vector-length packet)))))
            (else (raise-git-error fetch! "the server doesn't speak git's protocol")))
          (loop)))))))

;; Commits that are here, for the server to see what we have: what refs are about, then their history.
(def (haves repo limit)
  (let ((seen (make-hash-table-string)))
    (let loop ((queue (filter-map (lambda (p) (with-catch (lambda (_) #f) (cut peel repo (cdr p))))
                                  (let (head (head-id repo))
                                    (append (if head [(cons "HEAD" head)] []) (list-refs repo)))))
               (next []) (ids []) (n 0))
      (cond
       ((>= n limit) (reverse ids))
       ((pair? queue)
        (if (hash-get seen (car queue))
          (loop (cdr queue) next ids n)
          (begin
            (hash-put! seen (car queue) #t)
            (loop (cdr queue) (append (Commit-parents (read-commit repo (car queue))) next) (cons (car queue) ids) (+ n 1)))))
       ((pair? next) (loop (reverse next) [] ids n))
       (else (reverse ids))))))

;; Gets the objects for `wants` (ids) from the server.
(def (fetch-objects! repo (s : Session) wants depth progress)
  (let* ((capabilities
          (append (filter (cut session-can? s <>) '("side-band-64k" "ofs-delta" "include-tag"))
                  (if (eq? progress void) (filter (cut session-can? s <>) '("no-progress")) [])))
         (shallow (shallow-ids repo))
         (band? (member "side-band-64k" capabilities))
         (body
          (append-all
           (append
            [(packet-line "want " (car wants) " " (string-join capabilities #\space) " agent=git/gerbil\n")]
            (map (cut packet-line "want " <> "\n") (cdr wants))
            (map (cut packet-line "shallow " <> "\n") shallow)
            (if depth [(packet-line "deepen " (number->string depth) "\n")] [])
            [flush-packet]
            (map (cut packet-line "have " <> "\n") (haves repo 2048))
            [(packet-line "done\n")])))
         (reader (session-request s body)))
    (when (and (or depth (pair? shallow)) (not (session-can? s "shallow")))
      (raise-git-error fetch! "the server can't give a part of the history"))
    (when depth
      (read-shallow! repo reader))
    ;; ACK or NAK, and then the pack
    (let (answer (read-packet reader))
      (unless (and (u8vector? answer)
                   (let (text (packet-text answer)) (or (string=? text "NAK") (string-prefix? "ACK " text))))
        (raise-git-error fetch! "the server says:"
                         (if (u8vector? answer) (packet-text answer) "nothing"))))
    (with-temporary-pack repo
      (lambda (path)
        (let* ((file (string-append path ".pack"))
               (counter (and (not (eq? progress void)) (new-pack-counter)))
               (bytes 0))
          (def (part v start (end (u8vector-length v)))
            (append-file/bytes file v start: start end: end)
            (when counter
              (set! bytes (+ bytes (fx- end start)))
              (let (done (pack-counter-feed! counter v start end))
                (progress 'receiving done (pack-counter-total counter) bytes))))
          (write-file/bytes file '#u8() new: #t)
          (if band?
            (for-each-band reader progress part)
            (let (buffer (make-u8vector 65536))
              (let loop ()
                (let (n (BufferedReader-read reader buffer))
                  (when (fx> n 0)
                    (part buffer 0 n)
                    (loop))))))
          (adopt-pack! repo path progress))))))

(def (append-all vectors)
  (let* ((size (foldl (lambda (v n) (fx+ n (u8vector-length v))) 0 vectors))
         (out (make-u8vector size)))
    (let loop ((l vectors) (at 0))
      (if (null? l)
        out
        (begin
          (subu8vector-move! (car l) 0 (u8vector-length (car l)) out at)
          (loop (cdr l) (fx+ at (u8vector-length (car l)))))))))

;; the commits where the history that we get ends
(def (read-shallow! repo reader)
  (let (ids (make-hash-table-string))
    (for-each (cut hash-put! ids <> #t) (shallow-ids repo))
    (let loop ()
      (let (packet (read-packet reader))
        (when (u8vector? packet)
          (let (text (packet-text packet))
            (cond
             ((string-prefix? "shallow " text) (hash-put! ids (from text 8) #t))
             ((string-prefix? "unshallow " text) (hash-remove! ids (from text 10)))
             (else (raise-git-error fetch! "the server says:" text)))
            (loop)))))
    (set-shallow! repo (hash-keys ids))))

(def (set-shallow! repo ids)
  (let (path (common-file repo "shallow"))
    (if (null? ids)
      (remove-file path)
      (write-file/bytes path (string->utf8 (apply string-append (map (cut string-append <> "\n") (list-sort string<? ids))))))
    (set! (Repository-shallow repo) #f)))

;; From a repository on this machine.
(def (copy-objects! repo source wants progress)
  (let (ids (missing-objects source wants (map cdr (list-refs repo))))
    (unless (null? ids)
      (with-temporary-pack repo
        (lambda (path)
          (let (file (string-append path ".pack"))
            (write-file/bytes file '#u8() new: #t)
            (write-pack ids (cut read-object source <>) (cut append-file/bytes file <>))
            (adopt-pack! repo path progress)))))))

;; What a repository on this machine has, as a server would say it.
(def (local-refs source)
  (let (head (head-id source))
    (append (if head [(cons "HEAD" head)] []) (list-refs source))))

;; Calls (proc refs symref get!) with what the repository at `url` has; (get! wants) brings objects here.
(def (with-remote repo url settings identity depth progress proc)
  (let (address (parse-address url))
    (if (eq? (Address-kind address) 'local)
      (let (source (open-repository (Address-path address)))
        (when depth
          (raise-git-error fetch! "a part of the history can only be had from a server"))
        (proc (local-refs source) (head-ref source) (cut copy-objects! repo source <> progress)))
      (let (s (open-session address "git-upload-pack" settings identity: identity))
        (unwind-protect
          (proc (Session-refs s) (session-symref s) (cut fetch-objects! repo s <> depth progress))
          (close-session! s))))))

(def (complete? repo id)
  ;; that an object is here doesn't say that all it needs is, but a ref does
  (and (has-object? repo id)
       (ormap (lambda (p) (string=? (cdr p) id)) (list-refs repo))))

;; Fetches from `remote`: a name, or an address. refspecs: strings; without any, those of the remote's settings.
;; tags?: also the tags of commits that are here, when something here follows what is fetched. depth: how many commits of each history, or #f for all.
;; identity: a file with a key for ssh. progress: a procedure of what is being done and numbers: 'receiving (objects,
;; how many there are, bytes), 'indexing (objects, how many), 'remote (a text from the server, #f).
;; Gives a RefUpdate for each ref; the first one is also FETCH_HEAD.
(def (fetch! (repo     : Repository)
             (remote   : :string)
             (refspecs : :list := [])
             tags?:    (tags?    : :boolean := #t)
             depth:    (depth    : :t := #f)
             identity: (identity :? :string := #f)
             progress: (progress : :procedure := void))
  => :list
  (let* ((named (remote-url repo remote))
         (url (or named (rewrite-address repo.settings remote)))
         (configured (if named
                       (map parse-refspec (config-ref-all repo.settings (string-append "remote." remote ".fetch")))
                       []))
         (specs (if (null? refspecs)
                  (if (null? configured) [(parse-refspec "HEAD")] configured)
                  (map parse-refspec refspecs))))
    (with-remote repo url repo.settings identity depth progress
      (lambda (refs symref get!)
        (let* ((refs (filter (lambda (p) (valid-ref-name? (car p))) refs))
               (negative (filter Refspec-negative? specs))
               (selected
                (filter (lambda (s) (not (ormap (lambda (spec) (pattern-fit (Refspec-source spec) (car s))) negative)))
                        (append-map (cut select-refs <> refs) (filter (lambda (s) (not (Refspec-negative? s))) specs))))
               ;; what was asked for by name also changes the ref here that follows it
               (following
                (if (null? refspecs)
                  []
                  (append-map (lambda (s)
                                (append-map (lambda (spec)
                                              (let (part (and (Refspec-destination spec) (pattern-fit (Refspec-source spec) (car s))))
                                                (if (and part (not (caddr s)))
                                                  [[(car s) (cadr s) (pattern-fill (Refspec-destination spec) part) (Refspec-force? spec)]]
                                                  [])))
                                            configured))
                              selected)))
               (wants (unique (filter (lambda (id) (or depth (not (complete? repo id)))) (map cadr selected)))))
          (unless (null? wants)
            (get! wants))
          (let* ((known (map car selected))
                 (tags (if (and tags? (or (pair? following) (ormap caddr selected)))
                         (filter-map (lambda (p)
                                       (and (string-prefix? "refs/tags/" (car p))
                                            (not (member (car p) known))
                                            (not (read-ref repo (car p)))
                                            (has-object? repo (cdr p))
                                            [(car p) (cdr p) (car p) #f]))
                                     refs)
                         [])))
            (write-fetch-head! repo url selected (null? refspecs))
            (map (cut apply store-fetched! repo remote <>)
                 (append selected following tags)))))))) 

(def (unique ids)
  (let (seen (make-hash-table-string))
    (filter (lambda (id) (and (not (hash-get seen id)) (begin (hash-put! seen id #t) #t))) ids)))

(def (write-fetch-head! repo url selected configured?)
  (let (url (address-without-user url))
    (write-file/bytes (repository-file repo "FETCH_HEAD")
      (string->utf8
       (apply string-append
         (map (lambda (s)
                (let (name (car s))
                  (string-append (cadr s) "\t" (if configured? "not-for-merge" "") "\t"
                                 (cond
                                  ((string=? name "HEAD") "")
                                  ((string-prefix? "refs/heads/" name) (string-append "branch '" (from name 11) "' of "))
                                  ((string-prefix? "refs/tags/" name) (string-append "tag '" (from name 10) "' of "))
                                  (else (string-append "'" name "' of ")))
                                 url "\n")))
              selected))))))

(def (store-fetched! repo remote name id destination force?)
  (if (not destination)
    (RefUpdate #f #f id 'fetched #f)
    (let (old (read-ref repo destination))
      (def (store! status)
        (update-ref! repo destination id
                     log: (string-append "fetch " (address-without-user remote) ": "
                                         (case status ((new) "storing head") ((forced) "forced-update") (else "fast-forward"))))
        (RefUpdate destination old id status #f))
      (cond
       ((equal? old id) (RefUpdate destination old id 'same #f))
       ((and (Repository-worktree repo) (equal? (head-ref repo) destination))
        (RefUpdate destination old id 'rejected "this branch is checked out"))
       ((not old) (store! 'new))
       ((and (string-prefix? "refs/tags/" destination) (not force?))
        (RefUpdate destination old id 'rejected "there is another tag with this name already"))
       ((comes-from? repo id old) (store! 'updated))
       (force? (store! 'forced))
       (else (RefUpdate destination old id 'rejected "commits here would be lost"))))))

;; whether the commit `new` comes from `old`
(def (comes-from? repo new old)
  (with-catch
   (lambda (_) #f)
   (lambda ()
     (let ((new (peel repo new)) (old (peel repo old)))
       (equal? (merge-base repo new old) old)))))

;; ---- pushing

;; Pushes to `remote`, a name or an address. refspecs: "branch", "source:destination", "+…" (also when commits there
;; are lost), ":destination" (deletes). options: strings that the server's hooks get. Gives a RefUpdate for each;
;; those that the server refused have the status 'rejected.
(def (push! (repo     : Repository)
            (remote   : :string)
            (refspecs : :list)
            options:  (options  : :list := [])
            force?:   (force?   : :boolean := #f)
            identity: (identity :? :string := #f)
            progress: (progress : :procedure := void))
  => :list
  (let* ((named (remote-url repo remote push?: #t))
         (url (or named (rewrite-address repo.settings remote push?: #t)))
         (address (parse-address url))
         (local (and (eq? (Address-kind address) 'local) (open-repository (Address-path address))))
         (s (and (not local) (open-session address "git-receive-pack" repo.settings identity: identity))))
    (unwind-protect
      (let* ((refs (if local (local-refs local) (Session-refs s)))
             (updates (map (cut plan-push repo refs <> force?) refspecs))
             (todo (filter (lambda (u) (memq (RefUpdate-status u) '(new updated forced deleted))) updates))
             (updates
              (cond
               ((null? todo) updates)
               (local (push-local! repo local refs todo) updates)
               (else (push-remote! repo s refs todo options progress updates)))))
        (when named
          (for-each (cut follow-push! repo remote <>) updates))
        updates)
      (when s
        (close-session! s)))))

(def (plan-push repo refs str force?)
  (let* ((colon (string-index str #\:))
         (spec (parse-refspec str))
         (force? (or force? (Refspec-force? spec)))
         (source (Refspec-source spec))
         (delete? (and colon (string-empty? source)))
         (full (and (not delete?)
                    (if (string=? source "HEAD")
                      (or (head-ref repo) "HEAD")
                      (ormap (lambda (place) (let (name (string-append place source)) (and (valid-ref-name? name) (read-ref repo name) name)))
                             +places+))))
         (new (and (not delete?)
                   (or (if full (read-ref repo full) (resolve-revision repo source))
                       (raise-git-error push! "there is nothing here with the name" source))))
         (destination
          (let (d (or (Refspec-destination spec) (and (not colon) full)))
            (cond
             ((not d) (raise-git-error push! "where to push to is missing in" str))
             ((string-prefix? "refs/" d) d)
             ((ormap (lambda (place) (and (assoc (string-append place d) refs) (string-append place d))) (cdr +places+)))
             ((and full (string-prefix? "refs/tags/" full)) (string-append "refs/tags/" d))
             (else (string-append "refs/heads/" d)))))
         (old (let (p (assoc destination refs)) (and p (cdr p)))))
    (unless (valid-ref-name? destination)
      (raise-git-error push! "not a name for a ref:" destination))
    (def (update status (reason #f))
      (RefUpdate destination old new status reason))
    (cond
     (delete? (if old (update 'deleted) (update 'rejected "the server has no such ref")))
     ((not old) (update 'new))
     ((string=? old new) (update 'same))
     ((and (not force?) (string-prefix? "refs/tags/" destination))
      (update 'rejected "the server has another tag with this name already"))
     ((and (not force?) (not (has-object? repo old)))
      (update 'rejected "the server has commits that are not here; fetch first"))
     ((comes-from? repo new old) (update 'updated))
     (force? (update 'forced))
     (else (update 'rejected "commits on the server would be lost")))))

(def (push-remote! repo (s : Session) refs todo options progress updates)
  (when (and (pair? options) (not (session-can? s "push-options")))
    (raise-git-error push! "the server doesn't take options"))
  (let* ((capabilities (append (filter (cut session-can? s <>) '("report-status" "side-band-64k" "ofs-delta"))
                               (if (pair? options) '("push-options") [])))
         (band? (member "side-band-64k" capabilities))
         (commands
          (let loop ((l todo) (first? #t))
            (if (null? l)
              []
              (using (u (car l) :- RefUpdate)
                (cons (apply packet-line (or u.old null-id) " " (or u.new null-id) " " u.name
                             (if first? ["\x0;" " " (string-join capabilities #\space) " agent=git/gerbil"] []))
                      (loop (cdr l) #f))))))
         (new (filter identity (map RefUpdate-new todo)))
         (pack []))
    (unless (null? new)
      (write-pack (missing-objects repo new (map cdr refs)) (cut read-object repo <>)
                  (lambda (v) (set! pack (cons v pack)))))
    (let* ((reader (session-request s
                     (append-all
                      (append commands [flush-packet]
                              (if (pair? options) (append (map packet-line options) [flush-packet]) [])
                              (reverse pack)))))
           (said [])                    ; to the person
           (report (if band?
                     (let (parts [])
                       (for-each-band reader
                                      (lambda (what text n)
                                        (set! said (cons text said))
                                        (progress what text n))
                                      (lambda (v start) (set! parts (cons (subu8vector v start (u8vector-length v)) parts))))
                       (open-memory-reader (append-all (reverse parts))))
                     reader)))
      (if (member "report-status" capabilities)
        (read-report report updates (apply string-append (reverse said)))
        updates))))

(def (identity x) x)

(def (open-memory-reader v)
  (open-memory-buffered-reader v #f))

;; the server's report: "unpack ok", then "ok ref" or "ng ref reason" for each ref
(def (read-report reader updates said)
  (let ((unpacked #f) (refused (make-hash-table-string)))
    (let loop ()
      (let (packet (read-packet reader))
        (when (u8vector? packet)
          (let (text (packet-text packet))
            (cond
             ((string-prefix? "unpack " text) (set! unpacked (from text 7)))
             ((string-prefix? "ng " text)
              (let* ((text (from text 3)) (space (or (string-index text #\space) (string-length text))))
                (hash-put! refused (substring text 0 space) (if (fx< space (string-length text)) (from text (fx1+ space)) "refused")))))
            (loop)))))
    (unless (equal? unpacked "ok")
      (raise-git-error push! "the server couldn't take what was pushed:" (or unpacked "no reason given") said))
    (map (lambda (u)
           (let (reason (and (memq (RefUpdate-status u) '(new updated forced deleted))
                             (hash-get refused (RefUpdate-name u))))
             (if reason
               (RefUpdate (RefUpdate-name u) (RefUpdate-old u) (RefUpdate-new u) 'rejected
                          (if (string-empty? said) reason (string-append reason "\n" said)))
               u)))
         updates)))

(def (push-local! repo target refs todo)
  (for-each
    (lambda (u)
      (when (and (Repository-worktree target) (equal? (head-ref target) (RefUpdate-name u)))
        (raise-git-error push! "this branch is checked out there:" (RefUpdate-name u))))
    todo)
  (let (new (filter identity (map RefUpdate-new todo)))
    (unless (null? new)
      (copy-objects! target repo new void)))
  (for-each
    (lambda (u)
      (if (RefUpdate-new u)
        (update-ref! target (RefUpdate-name u) (RefUpdate-new u) log: "push")
        (delete-ref! target (RefUpdate-name u))))
    todo))

;; what was pushed is what the ref here that follows it has now
(def (follow-push! repo remote (u : RefUpdate))
  (when (memq u.status '(new updated forced deleted same))
    (for-each
      (lambda (str)
        (let* ((spec (parse-refspec str))
               (part (and (Refspec-destination spec) (not (Refspec-negative? spec)) (pattern-fit (Refspec-source spec) u.name))))
          (when part
            (let (name (pattern-fill (Refspec-destination spec) part))
              (if u.new
                (unless (equal? (read-ref repo name) u.new)
                  (update-ref! repo name u.new log: "update by push"))
                (when (read-ref repo name) (delete-ref! repo name)))))))
      (config-ref-all (Repository-settings repo) (string-append "remote." remote ".fetch")))))

;; ---- cloning

;; Makes `path` a clone of the repository at `url`, and gives it. branch: what to check out instead of what the
;; server has checked out. depth, identity, progress: as for fetch!; progress has 'checkout too (files, how many).
;; When it fails nothing is left behind.
(def (clone! (url  : :string)
             (path : :string)
             bare?:    (bare?    : :boolean := #f)
             branch:   (branch   :? :string := #f)
             remote:   (remote   : :string := "origin")
             depth:    (depth    : :t := #f)
             identity: (identity :? :string := #f)
             progress: (progress : :procedure := void))
  => Repository
  (let* ((bytes (path->bytes path))
         (details (file-details bytes))
         (address (rewrite-address (read-config) url)))
    (when (and details (or (not (details-directory? details)) (pair? (list-directory bytes))))
      (raise-git-error clone! "there is something already at" path))
    (with-catch
     (lambda (e)
       (for-each (lambda (name) (remove-all! (string-append bytes "/" name))) (list-directory bytes))
       (unless details
         (remove-directory bytes))
       (raise e))
     (lambda ()
       (let ((repo (init-repository path bare?: bare?))
             (url (if (eq? (Address-kind (parse-address address)) 'local) (path-expand url) url)))
         (add-remote! repo remote (address-to-keep url))
         (with-remote repo address (Repository-settings repo) identity depth progress
           (lambda (refs symref get!)
             (let* ((refs (filter (lambda (p) (valid-ref-name? (car p))) refs))
                    (heads (filter (lambda (p) (string-prefix? "refs/heads/" (car p))) refs))
                    (tags (filter (lambda (p) (string-prefix? "refs/tags/" (car p))) refs))
                    (head (cond ((assoc "HEAD" refs) => cdr) (else #f)))
                    (wanted (append heads (if depth [] tags) (if head [(cons "HEAD" head)] []))))
               (unless (null? wanted)
                 (get! (unique (map cdr wanted)))
                 (write-packed-refs! repo
                   (append (if bare?
                             heads
                             (map (lambda (p) (cons (string-append "refs/remotes/" remote "/" (from (car p) 11)) (cdr p))) heads))
                           (filter (lambda (p) (has-object? repo (cdr p))) tags))))
               (start-branch! repo remote branch heads tags head symref bare? address progress))))
         repo)))))

(def (remove-all! path)
  (let (d (file-details path))
    (when d
      (if (details-directory? d)
        (begin
          (for-each (lambda (name) (remove-all! (string-append path "/" name))) (list-directory path))
          (remove-directory path))
        (remove-file path)))))

;; without the password
(def (address-to-keep url)
  => :string
  (: (let (a (parse-address url))
       (if (Address-password a) (Address-url a) url))
     :string))

(def (start-branch! repo remote branch heads tags head symref bare? url progress)
  (let* ((log (string-append "clone: from " (address-without-user url)))
         (tag (and branch (not (assoc (string-append "refs/heads/" branch) heads))
                   (assoc (string-append "refs/tags/" branch) tags)))
         (name (cond
                (tag #f)
                (branch (string-append "refs/heads/" branch))
                (symref)
                ;; an old server doesn't say it: a branch that is where HEAD is
                (else
                 (let (p (and head (or (find (lambda (p) (and (string=? (cdr p) head) (member (car p) '("refs/heads/main" "refs/heads/master")))) heads)
                                       (find (lambda (p) (string=? (cdr p) head)) heads))))
                   (and p (car p))))))
         (id (cond
              (tag (peel repo (cdr tag)))
              (name (let (p (assoc name heads)) (and p (cdr p))))
              (else head))))
    (when (and branch (not id))
      (raise-git-error clone! "the server has no branch" branch))
    (when (and name (string-prefix? "refs/heads/" name) (valid-ref-name? name))
      (set-symbolic-ref! repo "HEAD" name)
      (let (short (from name 11))
        (unless bare?
          (set-upstream! repo short remote name)
          (when id
            (set-symbolic-ref! repo (string-append "refs/remotes/" remote "/HEAD") (string-append "refs/remotes/" remote "/" short))))))
    (when id
      (cond
       (name (unless bare? (update-ref! repo name id log: log)))
       (else (write-file/bytes (repository-file repo "HEAD") (string->utf8 (string-append id "\n")))))
      (unless bare?
        (checkout-tree! repo (peel repo id 'tree) progress: progress)))))
