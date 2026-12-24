;;; -*- Gerbil -*-
;;; © Gerbil contributors
;;; git's objects: their ids, and what commits, trees and tags say.
;;; An id is a string of 40 hexadecimal digits everywhere but inside of packs and the index.
(import :std/crypto/digest
        :std/encoding/hex
        ./error
        ./native)
(export (struct-out Commit TreeEntry)
        object-id?
        null-id
        id->bytes
        bytes->id
        object-id
        object-header
        bytes->text
        parse-commit
        commit-summary
        commit-body
        parse-tree
        tree-entry-kind
        tag-target
        find-byte)

(def null-id (make-string 40 #\0))

;; message: the text after the headers. author and committer: "Name <address> seconds zone"
(defstruct Commit
  ((id        : :string)
   (tree      : :string)
   (parents   : :list)
   (author    : :string)
   (committer : :string)
   (message   : :string))
  final: #t)

;; name: a byte string, see ./native. mode: a number, #o100644 …
(defstruct TreeEntry
  ((mode : :fixnum)
   (name : :string)
   (id   : :string))
  final: #t)

(def (object-id? x)
  => :boolean
  (and (string? x)
       (fx= (string-length x) 40)
       (let loop ((i 0))
         (or (fx= i 40)
             (let (c (string-ref x i))
               (and (or (char<=? #\0 c #\9) (char<=? #\a c #\f))
                    (loop (fx1+ i))))))))

(def (id->bytes (id : :string))
  => :u8vector
  (hex-decode id))

(def (bytes->id (v     : :u8vector)
                (start : :fixnum := 0))
  => :string
  (hex-encode v start (fx+ start 20)))

(def (object-header (type : :symbol)
                    (size : :fixnum))
  => :u8vector
  (string->utf8 (string-append (symbol->string type) " " (number->string size) "\x0;")))

(def (object-id (type : :symbol)
                (data : :u8vector))
  => :string
  (let (d (Digest::sha1))
    (digest-update! d (object-header type (u8vector-length data)))
    (digest-update! d data)
    (hex-encode (digest-final! d))))

(def (bytes->text (v     : :u8vector)
                  (start : :fixnum := 0)
                  (end   : :fixnum := (u8vector-length v)))
  => :string
  (: (with-catch (lambda (_) (u8vector->latin1 v start end))
                 (lambda () (utf8->string v start end)))
     :string))

;; where `byte` is, or #f
(def (find-byte (v     : :u8vector)
                (byte  : :fixnum)
                (start : :fixnum)
                (end   : :fixnum := (u8vector-length v)))
  (let loop ((i start :- :fixnum))
    (and (fx< i end)
         (if (fx= (u8vector-ref v i) byte)
           i
           (loop (fx1+ i))))))

;; calls (header name value-start line-end) for each header line; gives where the message begins
(def (for-each-header (v : :u8vector) header)
  (let (end (u8vector-length v))
    (let loop ((at 0))
      (cond
       ((fx>= at end) end)
       ((fx= (u8vector-ref v at) 10) (fx1+ at))
       (else
        (let* ((line-end (or (find-byte v 10 at) end))
               (space (or (find-byte v 32 at line-end) line-end)))
          (unless (fx= space at)        ; a continued line, as in gpgsig
            (header (u8vector->latin1 v at space) (fxmin line-end (fx1+ space)) line-end))
          (loop (fx1+ line-end))))))))

(def (parse-commit (id : :string)
                   (v  : :u8vector))
  => Commit
  (let* ((tree #f)
         (parents [])
         (author "")
         (committer "")
         (message
          (for-each-header v
            (lambda (name start end)
              (cond
               ((string=? name "tree") (set! tree (bytes->text v start end)))
               ((string=? name "parent") (set! parents (cons (bytes->text v start end) parents)))
               ((string=? name "author") (set! author (bytes->text v start end)))
               ((string=? name "committer") (set! committer (bytes->text v start end))))))))
    (unless (and tree (andmap object-id? (cons tree parents)))
      (raise-git-error parse-commit "damaged commit" id))
    (Commit id tree (reverse parents) author committer
            (bytes->text v (fxmin message (u8vector-length v))))))

(def (skip-newlines str)
  (let loop ((i 0))
    (if (and (fx< i (string-length str)) (char=? (string-ref str i) #\newline))
      (loop (fx1+ i))
      i)))

(def (blank-line? str start end)
  (let loop ((i start))
    (or (fx= i end)
        (and (char-whitespace? (string-ref str i)) (loop (fx1+ i))))))

;; two values: the lines of the first paragraph, and where it ends
(def (first-paragraph str)
  (let loop ((at (skip-newlines str)) (lines []))
    (if (fx>= at (string-length str))
      (values (reverse lines) at)
      (let (end (or (string-index str #\newline at) (string-length str)))
        (if (blank-line? str at end)
          (values (reverse lines) at)
          (loop (fx1+ end) (cons (substring str at end) lines)))))))

(def (trim-right str)
  (let loop ((end (string-length str)))
    (if (and (fx> end 0) (char-whitespace? (string-ref str (fx- end 1))))
      (loop (fx- end 1))
      (substring str 0 end))))

;; The first paragraph of the message, on one line.
(def (commit-summary (c : Commit))
  => :string
  (let-values (((lines _) (first-paragraph c.message)))
    (string-join (map trim-right lines) #\space)))

;; What follows the first paragraph, without the blank lines around it.
(def (commit-body (c : Commit))
  => :string
  (let-values (((_ at) (first-paragraph c.message)))
    (let (str c.message)
      (let loop ((at at))
        (if (fx>= at (string-length str))
          ""
          (let (end (or (string-index str #\newline at) (string-length str)))
            (if (blank-line? str at end)
              (loop (fx1+ end))
              (trim-right (substring str at (string-length str))))))))))

(def (parse-tree (v : :u8vector))
  => :list
  (let (end (u8vector-length v))
    (let loop ((at 0) (entries []))
      (if (fx>= at end)
        (reverse entries)
        (let* ((space (find-byte v 32 at))
               (zero (and space (find-byte v 0 space))))
          (unless (and zero (fx<= (fx+ zero 21) end))
            (raise-git-error parse-tree "damaged tree"))
          (let (mode (string->number (u8vector->latin1 v at space) 8))
            (unless (fixnum? mode)
              (raise-git-error parse-tree "damaged tree"))
            (loop (fx+ zero 21)
                  (cons (TreeEntry mode (u8vector->latin1 v (fx1+ space) zero) (bytes->id v (fx1+ zero)))
                        entries))))))))

;; tree, blob, link (a symbolic one) or commit (a submodule)
(def (tree-entry-kind (e : TreeEntry))
  => :symbol
  (let (kind (fxand e.mode #o170000))
    (cond
     ((fx= kind #o040000) 'tree)
     ((fx= kind #o120000) 'link)
     ((fx= kind #o160000) 'commit)
     (else 'blob))))

;; two values: the type and id of what a tag object is about
(def (tag-target (v : :u8vector))
  (let ((id #f) (type #f))
    (for-each-header v
      (lambda (name start end)
        (cond
         ((and (string=? name "object") (not id)) (set! id (bytes->text v start end)))
         ((and (string=? name "type") (not type)) (set! type (string->symbol (bytes->text v start end)))))))
    (unless (and type (object-id? id))
      (raise-git-error tag-target "damaged tag"))
    (values type id)))
