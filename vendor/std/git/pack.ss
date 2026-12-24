;;; -*- Gerbil -*-
;;; © Gerbil contributors
;;; Packs: many objects in one file, most of them as differences (deltas) from others, and the index that says where
;;; each one is. Packs come from the network, so nothing in them is taken for granted.
(import :std/crypto/digest
        :std/encoding/zlib
        ./error
        ./native
        ./object)
(export (struct-out Pack)
        open-pack
        close-pack!
        pack-find
        pack-read
        pack-count
        for-each-packed-id
        apply-delta
        index-pack
        write-pack)

;; pack is mapped when it's first read
(defstruct Pack
  ((path  : :string)                    ; without .pack or .idx
   (index :- :foreign)
   data)
  final: #t)

(def (open-pack (path : :string))
  => Pack
  (Pack path (open-map (string-append path ".idx")) #f))

(def (close-pack! (p : Pack))
  => :void
  (close-map! p.index)
  (when p.data (close-map! p.data))
  (void))

(def (pack-data (p : Pack))
  => :foreign
  (: (or p.data
         (let (m (open-map (string-append p.path ".pack")))
           (check-pack-header m)
           (set! p.data m)
           m))
     :foreign))

(def (check-pack-header m)
  (unless (and (>= (map-size m) 32) (= (map-u32 m 0) #x5041434b) (memv (map-u32 m 4) '(2 3)))
    (raise-git-error open-pack "not a pack")))

(def (pack-find (p      : Pack)
                (id     : :u8vector)
                (digits : :fixnum := 40))
  (map-index-find p.index id digits))

(def (pack-count (p : Pack))
  => :fixnum
  (map-u32 p.index 1028))

(def (for-each-packed-id (f : :procedure)
                         (p : Pack))
  => :void
  (let ((count (pack-count p))
        (id (make-u8vector 20)))
    (let loop ((i 0))
      (when (fx< i count)
        (map-copy! p.index (fx+ 1032 (fx* i 20)) id)
        (f (bytes->id id))
        (loop (fx1+ i))))
    (void)))

;; An object begins with its kind and size, in groups of 7 bits. Three values: the kind, the size, where it goes on.
(def (read-entry-header m at)
  (let* ((b (map-ref m at))
         (kind (fxand (fxarithmetic-shift-right b 4) 7)))
    (let loop ((b b) (at (fx1+ at)) (size (fxand b 15)) (shift 4))
      (cond
       ((fx< b 128) (values kind size at))
       ((fx> shift 50) (raise-git-error pack-read "damaged object in a pack, at" at))
       (else
        (let (b (map-ref m at))
          (loop b (fx1+ at) (fxior size (fxarithmetic-shift-left (fxand b 127) shift)) (fx+ shift 7))))))))

;; How far back the base of a delta is. Two values: that, and where the entry goes on.
(def (read-base-distance m at)
  (let (b (map-ref m at))
    (let loop ((b b) (at (fx1+ at)) (n (fxand b 127)))
      (cond
       ((fx< b 128) (values n at))
       ((fx> n (fxarithmetic-shift-left 1 50)) (raise-git-error pack-read "damaged object in a pack, at" at))
       (else
        (let (b (map-ref m at))
          (loop b (fx1+ at) (fxior (fxarithmetic-shift-left (fx1+ n) 7) (fxand b 127)))))))))

(def (kind->type kind)
  (case kind
    ((1) 'commit)
    ((2) 'tree)
    ((3) 'blob)
    ((4) 'tag)
    (else (raise-git-error pack-read "unknown kind of object in a pack:" kind))))

;; Two values: the type and content of the object at `at`. outside: reads an object by its id (type and content),
;; for a base that the pack doesn't have.
(def (pack-read (p       : Pack)
                (at      : :fixnum)
                (outside : :procedure))
  (let (m (pack-data p))
    (let loop ((at at) (deltas []))
      (def (finish type data)
        (let apply-all ((data data) (l deltas))
          (if (null? l)
            (values type data)
            (apply-all (apply-delta data (car l)) (cdr l)))))
      (def (inflated size at)
        (let (data (make-u8vector (checked-size m size at)))
          (map-inflate! m at data)
          data))
      (let-values (((kind size next) (read-entry-header m at)))
        (case kind
          ((6)
           (let-values (((back next) (read-base-distance m next)))
             (unless (fx< 0 back at)
               (raise-git-error pack-read "damaged object in a pack, at" at))
             (loop (fx- at back) (cons (inflated size next) deltas))))
          ((7)
           (let (id (make-u8vector 20))
             (map-copy! m next id)
             (let ((delta (inflated size (fx+ next 20)))
                   (base (pack-find p id)))
               (set! deltas (cons delta deltas))
               (if base
                 (loop base deltas)
                 (let-values (((type data) (outside (bytes->id id))))
                   (finish type data))))))
          (else
           (finish (kind->type kind) (inflated size next))))))))

;; zlib makes at most about 1032 bytes of one: a size beyond that is a lie, and no reason to take the memory
(def (checked-size m size at)
  (unless (<= size (+ 1100 (* 1100 (- (map-size m) at))))
    (raise-git-error pack-read "damaged object in a pack, at" at))
  size)

;; The object that `delta` makes of `base`: copies of parts of the base, and new bytes.
(def (apply-delta (base  : :u8vector)
                  (delta : :u8vector))
  => :u8vector
  (let (end (u8vector-length delta))
    (def (damaged)
      (raise-git-error apply-delta "damaged delta"))
    (def (byte at)
      (if (fx< at end) (u8vector-ref delta at) (damaged)))
    (def (size at)
      (let loop ((at at) (n 0) (shift 0))
        (let* ((b (byte at))
               (n (fxior n (fxarithmetic-shift-left (fxand b 127) shift))))
          (cond
           ((fx< b 128) (values n (fx1+ at)))
           ((fx> shift 42) (damaged))
           (else (loop (fx1+ at) n (fx+ shift 7)))))))
    (let*-values (((from-size at) (size 0))
                  ((to-size at) (size at)))
      (unless (and (fx= from-size (u8vector-length base))
                   (fx<= to-size (fx* 16777216 (fx1+ end))))
        (damaged))
      (let (out (make-u8vector to-size))
        (let loop ((at at :- :fixnum) (to 0 :- :fixnum))
          (cond
           ((fx= at end)
            (unless (fx= to to-size) (damaged)))
           (else
            (let (op (u8vector-ref delta at))
              (cond
               ((fx>= op 128)
                ;; bits 0-3: which bytes of the offset follow, 4-6: which of the size
                (let next ((bit 0) (at (fx1+ at)) (from 0) (n 0))
                  (if (fx< bit 7)
                    (if (fxbit-set? bit op)
                      (let (b (byte at))
                        (if (fx< bit 4)
                          (next (fx1+ bit) (fx1+ at) (fxior from (fxarithmetic-shift-left b (fx* 8 bit))) n)
                          (next (fx1+ bit) (fx1+ at) from (fxior n (fxarithmetic-shift-left b (fx* 8 (fx- bit 4)))))))
                      (next (fx1+ bit) at from n))
                    (let (n (if (fx= n 0) 65536 n))
                      (unless (and (fx<= (fx+ from n) from-size) (fx<= (fx+ to n) to-size))
                        (damaged))
                      (subu8vector-move! base from (fx+ from n) out to)
                      (loop at (fx+ to n))))))
               ((fx> op 0)
                (let (from (fx1+ at))
                  (unless (and (fx<= (fx+ from op) end) (fx<= (fx+ to op) to-size))
                    (damaged))
                  (subu8vector-move! delta from (fx+ from op) out to)
                  (loop (fx+ from op) (fx+ to op))))
               (else (damaged)))))))
        out))))

;; ---- the index of a new pack

(defstruct Entry
  ((at  : :fixnum)
   (end : :fixnum)
   (kind : :fixnum)
   (size : :fixnum)
   (data : :fixnum)                     ; where its zlib stream is
   base                                 ; an offset, an id, or #f
   id)
  final: #t)

;; Reads the pack in the file `path`.pack, checks every object, and writes `path`.idx.
;; outside: reads an object by its id, for a base that the pack doesn't have, or gives #f.
;; progress: called with 'indexing, how many are done, and how many there are.
;; Gives the pack's checksum, in hexadecimal: its name.
(def (index-pack (path     : :string)
                 progress: (progress : :procedure := void))
  => :string
  (let* ((m (open-map (string-append path ".pack")))
         (_ (check-pack-header m))
         (count (map-u32 m 8))
         (end (fx- (map-size m) 20))
         (sum (check-pack-sum m end)))
    (unless (fx<= count (fxquotient end 9))
      (raise-git-error index-pack "damaged pack"))
    (let ((entries (make-vector count))
          (by-offset (make-hash-table-eqv))   ; the deltas from the object at an offset
          (by-id (make-hash-table-string))    ; … from the object with an id
          (done 0))
      (def (finished! (e :- Entry) id)
        (set! e.id id)
        (set! done (fx1+ done))
        (when (or (fx= done count) (fx= 0 (fxand done 255)))
          (progress 'indexing done count)))
      (def (content (e :- Entry))
        (let (data (make-u8vector e.size))
          (map-inflate! m e.data data)
          data))
      ;; every object once, to know where the next one begins; those that are no deltas are finished
      (let loop ((i 0) (at 12))
        (if (fx< i count)
          (let*-values (((kind size next) (read-entry-header m at))
                        ((base next)
                         (case kind
                           ((6)
                            (let-values (((back next) (read-base-distance m next)))
                              (values (fx- at back) next)))
                           ((7)
                            (let (id (make-u8vector 20))
                              (map-copy! m next id)
                              (values (bytes->id id) (fx+ next 20))))
                           (else (values #f next)))))
            (let* ((data (make-u8vector (checked-size m size next)))
                   (after (fx+ next (map-inflate! m next data)))
                   (e (Entry at after kind size next base #f)))
              (when (fx> after end)
                (raise-git-error index-pack "damaged pack"))
              (vector-set! entries i e)
              (cond
               ((not base) (finished! e (object-id (kind->type kind) data)))
               ((string? base) (hash-update! by-id base (cut cons e <>) []))
               (else (hash-update! by-offset base (cut cons e <>) [])))
              (loop (fx1+ i) after)))
          (unless (fx= at end)
            (raise-git-error index-pack "damaged pack"))))
      ;; then the deltas, each after its base. Not recursive: a chain can be thousands long
      (def (children (e :- Entry))
        (let ((a (hash-get by-offset e.at))
              (b (hash-get by-id e.id)))
          (when b (hash-remove! by-id e.id))
          (cond ((not a) (or b [])) ((not b) a) (else (append a b)))))
      (def (resolve! type data deltas)
        (let loop ((stack [(cons data deltas)]))
          (unless (null? stack)
            (let ((data (caar stack)) (deltas (cdar stack)) (rest (cdr stack)))
              (if (null? deltas)
                (loop rest)
                (let* ((e (car deltas))
                       (made (apply-delta data (content e)))
                       (rest (if (null? (cdr deltas)) rest (cons (cons data (cdr deltas)) rest))))
                  (when (Entry-id e)
                    (raise-git-error index-pack "damaged pack"))
                  (finished! e (object-id type made))
                  (let (more (children e))
                    (loop (if (null? more) rest (cons (cons made more) rest))))))))))
      (let loop ((i 0))
        (when (fx< i count)
          (let (e (vector-ref entries i))
            (unless (Entry-base e)
              (let (deltas (children e))
                (unless (null? deltas)
                  (resolve! (kind->type (Entry-kind e)) (content e) deltas)))))
          (loop (fx1+ i))))
      (unless (fx= done count)
        (raise-git-error index-pack "a pack lacks the bases of" (- count done) "objects"))
      (write-index (string-append path ".idx") m entries sum)
      (close-map! m)
      (hex-id sum))))

(def (hex-id sum)
  => :string
  (bytes->id sum))

;; SHA-1 of the first `end` bytes, which must be what the last 20 say
(def (check-pack-sum m end)
  => :u8vector
  (let ((d (Digest::sha1))
        (buffer (make-u8vector 65536))
        (said (make-u8vector 20)))
    (let loop ((at 0))
      (when (fx< at end)
        (let (n (fxmin 65536 (fx- end at)))
          (map-copy! m at buffer 0 n)
          (digest-update! d buffer 0 n)
          (loop (fx+ at n)))))
    (map-copy! m end said)
    (unless (equal? said (digest-final! d))
      (raise-git-error index-pack "a pack was damaged on the way: its checksum is wrong"))
    said))

(def (put-u32! v at n)
  (u8vector-set! v at (fxand 255 (fxarithmetic-shift-right n 24)))
  (u8vector-set! v (fx+ at 1) (fxand 255 (fxarithmetic-shift-right n 16)))
  (u8vector-set! v (fx+ at 2) (fxand 255 (fxarithmetic-shift-right n 8)))
  (u8vector-set! v (fx+ at 3) (fxand 255 n)))

(def (write-index path m entries sum)
  (let* ((sorted (list-sort (lambda (a b) (string<? (Entry-id a) (Entry-id b))) (vector->list entries)))
         (count (vector-length entries))
         (far (filter (lambda (e) (fx> (Entry-at e) #x7fffffff)) sorted))
         (v (make-u8vector (fx+ 1032 (fx* count 28) (fx* 8 (length far)) 40) 0))
         (crcs (fx+ 1032 (fx* count 20)))
         (offsets (fx+ crcs (fx* count 4)))
         (large (fx+ offsets (fx* count 4))))
    (put-u32! v 0 #xff744f63)
    (put-u32! v 4 2)
    (let loop ((l sorted) (i 0) (big 0))
      (unless (null? l)
        (let* ((e (car l))
               (id (id->bytes (Entry-id e)))
               (at (Entry-at e))
               (first (u8vector-ref id 0)))
          (put-u32! v (fx+ 8 (fx* 4 first)) (fx1+ i))
          (subu8vector-move! id 0 20 v (fx+ 1032 (fx* i 20)))
          (put-u32! v (fx+ crcs (fx* 4 i)) (map-crc32 m at (fx- (Entry-end e) at)))
          (cond
           ((fx> at #x7fffffff)
            (put-u32! v (fx+ offsets (fx* 4 i)) (fxior #x80000000 big))
            (put-u32! v (fx+ large (fx* 8 big)) (fxarithmetic-shift-right at 32))
            (put-u32! v (fx+ large (fx* 8 big) 4) (fxand at #xffffffff))
            (loop (cdr l) (fx1+ i) (fx1+ big)))
           (else
            (put-u32! v (fx+ offsets (fx* 4 i)) at)
            (loop (cdr l) (fx1+ i) big))))))
    ;; how many ids begin with a byte up to each one
    (let loop ((b 1))
      (when (fx< b 256)
        (let (at (fx+ 8 (fx* 4 b)))
          (when (and (fx= 0 (u8vector-ref v at)) (fx= 0 (u8vector-ref v (fx+ at 1)))
                     (fx= 0 (u8vector-ref v (fx+ at 2))) (fx= 0 (u8vector-ref v (fx+ at 3))))
            (subu8vector-move! v (fx- at 4) at v at)))
        (loop (fx1+ b))))
    (let (end (fx- (u8vector-length v) 40))
      (subu8vector-move! sum 0 20 v end)
      (let (d (Digest::sha1))
        (digest-update! d v 0 (fx+ end 20))
        (subu8vector-move! (digest-final! d) 0 20 v (fx+ end 20))))
    (write-file/bytes path v #o444)))

;; A pack of the objects `ids`, given in pieces to `write` (a procedure of a byte vector).
;; read: gives the type and content of an object by its id.
(def (write-pack (ids   : :list)
                 (read  : :procedure)
                 (write : :procedure))
  => :void
  (let ((d (Digest::sha1))
        (header (make-u8vector 12)))
    (def (put v)
      (digest-update! d v)
      (write v))
    (put-u32! header 0 #x5041434b)
    (put-u32! header 4 2)
    (put-u32! header 8 (length ids))
    (put header)
    (for-each
      (lambda (id)
        (let-values (((type data) (read id)))
          (put (entry-header (case type ((commit) 1) ((tree) 2) ((blob) 3) (else 4)) (u8vector-length data)))
          (put (compress data))))
      ids)
    (write (digest-final! d))
    (void)))

(def (entry-header kind size)
  (let loop ((rest (fxarithmetic-shift-right size 4))
             (b (fxior (fxarithmetic-shift-left kind 4) (fxand size 15)))
             (bytes []))
    (if (fx= rest 0)
      (apply u8vector (reverse (cons b bytes)))
      (loop (fxarithmetic-shift-right rest 7) (fxand rest 127) (cons (fxior b 128) bytes)))))
