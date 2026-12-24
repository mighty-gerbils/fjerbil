;;; -*- Gerbil -*-
;;; © Gerbil contributors
;;; The index (.git/index): the files that are checked out or staged, and what they were like on the disk,
;;; so that a file that nobody touched needn't be read again.
(import :std/crypto/digest
        ./error
        ./native
        ./object
        ./repository)
(export (struct-out Index IndexEntry)
        read-index
        write-index!
        lock-index!
        unlock-index!
        index-entry-kind
        entry<?
        entry-unchanged?
        file-entry)

;; entries: sorted by name and stage. time: when the file was written (8 bytes), or #f when there was none
(defstruct Index
  ((entries : :list)
   time)
  final: #t)

;; details: 40 bytes, see file-details. name: a byte string. stage: 0, or 1 to 3 while a merge has a conflict here.
;; extended: flags of version 3
(defstruct IndexEntry
  ((details  : :u8vector)
   (mode     : :fixnum)
   (id       : :string)
   (stage    : :fixnum)
   (extended : :fixnum)
   (name     : :string))
  final: #t)

(def +skip-worktree+ #x4000)
(def +intent-to-add+ #x2000)

(def (get-u16 v at)
  => :fixnum
  (fxior (fxarithmetic-shift-left (u8vector-ref v at) 8) (u8vector-ref v (fx1+ at))))

(def (get-u32 v at)
  => :fixnum
  (fxior (fxarithmetic-shift-left (get-u16 v at) 16) (get-u16 v (fx+ at 2))))

(def (put-u32! v at n)
  (u8vector-set! v at (fxand 255 (fxarithmetic-shift-right n 24)))
  (u8vector-set! v (fx+ at 1) (fxand 255 (fxarithmetic-shift-right n 16)))
  (u8vector-set! v (fx+ at 2) (fxand 255 (fxarithmetic-shift-right n 8)))
  (u8vector-set! v (fx+ at 3) (fxand 255 n)))

(def (index-path repo)
  (repository-file repo "index"))

(def (damaged)
  (raise-git-error read-index "damaged index"))

(def (read-index (repo : Repository))
  => Index
  (let* ((path (index-path repo))
         (details (file-details path))
         (v (and details (read-file* path))))
    (if v
      (Index (parse-index v) (subu8vector details 8 16))
      (Index [] #f))))

(def (parse-index (v : :u8vector))
  => :list
  (let (size (u8vector-length v))
    (unless (and (fx>= size 32) (fx= (get-u32 v 0) #x44495243))
      (damaged))
    (let ((version (get-u32 v 4))
          (count (get-u32 v 8))
          (end (fx- size 20)))
      (unless (fx<= 2 version 4)
        (raise-git-error read-index "an index of a version that is not known here:" version))
      (let (sum (subu8vector v end size))
        ;; index.skipHash leaves zeros
        (unless (or (equal? sum (make-u8vector 20 0)) (equal? sum (sha1 (subu8vector v 0 end))))
          (damaged)))
      (let loop ((i 0) (at 12) (last "") (entries []))
        (if (fx= i count)
          (begin
            (check-extensions v at end)
            (reverse entries))
          (let* ((_ (when (fx> (fx+ at 62) end) (damaged)))
                 (flags (get-u16 v (fx+ at 60)))
                 (extended? (fxbit-set? 14 flags))
                 (extended (if (and extended? (fx>= version 3)) (get-u16 v (fx+ at 62)) 0))
                 (start (if extended? (fx+ at 64) (fx+ at 62))))
            (def (add name next)
              (loop (fx1+ i) next name
                    (cons (IndexEntry (subu8vector v at (fx+ at 40)) (get-u32 v (fx+ at 24)) (bytes->id v (fx+ at 40))
                                      (fxand 3 (fxarithmetic-shift-right flags 12)) extended name)
                          entries)))
            (if (fx= version 4)
              ;; how much of the last name to drop, and what comes in its place
              (let-values (((drop start) (read-varint v start)))
                (let (zero (or (find-byte v 0 start end) (damaged)))
                  (unless (fx<= drop (string-length last))
                    (damaged))
                  (add (string-append (substring last 0 (fx- (string-length last) drop)) (u8vector->latin1 v start zero))
                       (fx1+ zero))))
              (let (zero (or (find-byte v 0 start end) (damaged)))
                (add (u8vector->latin1 v start zero)
                     ;; 1 to 8 zeros, to a multiple of 8
                     (fx+ at (fx* 8 (fx1+ (fxquotient (fx- zero at) 8)))))))))))))

(def (read-varint v at)
  (let (b (u8vector-ref v at))
    (let loop ((b b) (at (fx1+ at)) (n (fxand b 127)))
      (if (fx< b 128)
        (values n at)
        (let (b (u8vector-ref v at))
          (loop b (fx1+ at) (fxior (fxarithmetic-shift-left (fx1+ n) 7) (fxand b 127))))))))

;; An extension whose name begins with a small letter can't be left out.
(def (check-extensions v at end)
  (let loop ((at at))
    (when (fx<= (fx+ at 8) end)
      (unless (fx<= 65 (u8vector-ref v at) 90)
        (raise-git-error read-index "the index uses something that is not known here:" (u8vector->latin1 v at (fx+ at 4))))
      (loop (fx+ at 8 (get-u32 v (fx+ at 4)))))))

(def (lock-path repo)
  (string-append (index-path repo) ".lock"))

;; Until write-index! or unlock-index! no other program changes the index.
(def (lock-index! (repo : Repository))
  => :void
  (when (file-details (lock-path repo))
    (raise-git-error lock-index! "another program is changing this repository, or one has crashed: there is a file"
                     (bytes->path (lock-path repo))))
  (write-file/bytes (lock-path repo) '#u8() new: #t))

(def (unlock-index! (repo : Repository))
  => :void
  (remove-file (lock-path repo))
  (void))

;; Writes the index, which must be locked, and unlocks it.
(def (write-index! (repo    : Repository)
                   (entries : :list))
  => :void
  (let* ((entries (list-sort entry<? entries))
         (extended? (ormap (lambda (e) (fx> (IndexEntry-extended e) 0)) entries))
         (size (lambda (e)
                 (let (n (fx+ (if (fx> (IndexEntry-extended e) 0) 64 62) (string-length (IndexEntry-name e))))
                   (fx* 8 (fx1+ (fxquotient n 8))))))
         (end (foldl (lambda (e n) (fx+ n (size e))) 12 entries))
         (v (make-u8vector (fx+ end 20) 0)))
    (put-u32! v 0 #x44495243)
    (put-u32! v 4 (if extended? 3 2))
    (put-u32! v 8 (length entries))
    (let loop ((l entries) (at 12))
      (unless (null? l)
        (let* ((e (car l))
               (name (IndexEntry-name e))
               (extended (IndexEntry-extended e))
               (flags (fxior (fxarithmetic-shift-left (IndexEntry-stage e) 12)
                             (fxmin #xfff (string-length name))
                             (if (fx> extended 0) #x4000 0)))
               (start (if (fx> extended 0) (fx+ at 64) (fx+ at 62))))
          (subu8vector-move! (IndexEntry-details e) 0 40 v at)
          (put-u32! v (fx+ at 24) (IndexEntry-mode e))
          (subu8vector-move! (id->bytes (IndexEntry-id e)) 0 20 v (fx+ at 40))
          (u8vector-set! v (fx+ at 60) (fxarithmetic-shift-right flags 8))
          (u8vector-set! v (fx+ at 61) (fxand flags 255))
          (when (fx> extended 0)
            (u8vector-set! v (fx+ at 62) (fxarithmetic-shift-right extended 8))
            (u8vector-set! v (fx+ at 63) (fxand extended 255)))
          (subu8vector-move! (latin1->u8vector name) 0 (string-length name) v start)
          (loop (cdr l) (fx+ at (size e))))))
    (subu8vector-move! (sha1 (subu8vector v 0 end)) 0 20 v end)
    (write-file/bytes (lock-path repo) v)
    (rename! (lock-path repo) (index-path repo))
    (void)))

(def (entry<? (a : IndexEntry)
              (b : IndexEntry))
  => :boolean
  (or (string<? a.name b.name)
      (and (string=? a.name b.name) (fx< a.stage b.stage))))

;; file, link, commit (a submodule)
(def (index-entry-kind (e : IndexEntry))
  => :symbol
  (let (kind (fxand e.mode #o170000))
    (cond
     ((fx= kind #o120000) 'link)
     ((fx= kind #o160000) 'commit)
     (else 'file))))

(def (same-bytes? a b start end)
  (let loop ((i start))
    (or (fx= i end)
        (and (fx= (u8vector-ref a i) (u8vector-ref b i))
             (loop (fx1+ i))))))

;; Whether a file, whose details are `d`, must be the same as when it was put in the index: the same times, inode,
;; owner and size. Not when it was changed in the moment in which the index was written.
(def (entry-unchanged? (index : Index)
                       (e     : IndexEntry)
                       (d     : :u8vector))
  => :boolean
  (and (same-bytes? e.details d 0 16)
       (same-bytes? e.details d 20 24)
       (same-bytes? e.details d 28 40)
       (alet (time index.time)
         (let before? ((i 0))
           (and (fx< i 8)
                (let ((a (u8vector-ref d (fx+ 8 i))) (b (u8vector-ref time i)))
                  (or (fx< a b)
                      (and (fx= a b) (before? (fx1+ i))))))))))

;; An entry for a file that is on the disk with `details`.
(def (file-entry (name    : :string)
                 (mode    : :fixnum)
                 (id      : :string)
                 (details : :u8vector))
  => IndexEntry
  (IndexEntry (subu8vector details 0 40) mode id 0 0 name))
