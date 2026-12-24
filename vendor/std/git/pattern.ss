;;; -*- Gerbil -*-
;;; © Gerbil contributors
;;; Patterns of .gitignore and .gitattributes, and what these files say about a name.
;;; Names and patterns are byte strings, see ./native.
(import ./native
        ./config
        ./repository)
(export wildmatch?
        Ignores
        new-ignores
        ignored?
        Attributes
        new-attributes
        text-conversion
        to-repository
        to-worktree)

;; Whether `pattern` fits the whole of `text`: ? and * are not for a slash, ** is, [a-z] [!a-z] [[:alpha:]] are sets.
(def (wildmatch? (pattern : :string)
                 (text    : :string))
  => :boolean
  (let ((pend (string-length pattern))
        (tend (string-length text)))
    (def (p i) (string-ref pattern i))
    (def (slash-or-start? i) (or (fx= i 0) (char=? (p (fx- i 1)) #\/)))
    (def (match i j)
      (if (fx= i pend)
        (fx= j tend)
        (let (c (p i))
          (case c
            ((#\*)
             (let* ((stars (let count ((k i)) (if (and (fx< k pend) (char=? (p k) #\*)) (count (fx1+ k)) k)))
                    (deep? (and (fx>= (fx- stars i) 2)
                                (slash-or-start? i)
                                (or (fx= stars pend) (char=? (p stars) #\/)))))
               (cond
                ((and deep? (fx= stars pend)) #t)
                (deep?                  ; **/ is any number of directories, also none
                 (or (match (fx1+ stars) j)
                     (let loop ((j j))
                       (let (slash (string-index text #\/ j))
                         (and slash
                              (or (match (fx1+ stars) (fx1+ slash))
                                  (loop (fx1+ slash))))))))
                (else
                 (let loop ((j j))
                   (or (match stars j)
                       (and (fx< j tend)
                            (not (char=? (string-ref text j) #\/))
                            (loop (fx1+ j)))))))))
            ((#\?)
             (and (fx< j tend) (not (char=? (string-ref text j) #\/)) (match (fx1+ i) (fx1+ j))))
            ((#\[)
             (let-values (((in? next) (if (fx< j tend) (char-set-match pattern (fx1+ i) (string-ref text j)) (values #f #f))))
               (and in? (not (char=? (string-ref text j) #\/)) (match next (fx1+ j)))))
            (else
             (let* ((i (if (and (char=? c #\\) (fx< (fx1+ i) pend)) (fx1+ i) i)))
               (and (fx< j tend) (char=? (p i) (string-ref text j)) (match (fx1+ i) (fx1+ j)))))))))
    (: (match 0 0) :boolean)))

;; From after the [: two values, whether `c` is in the set and where the pattern goes on; #f #f without a ].
(def (char-set-match pattern start c)
  (let* ((end (string-length pattern))
         (negative? (and (fx< start end) (memv (string-ref pattern start) '(#\! #\^)) #t))
         (first (if negative? (fx1+ start) start)))
    (let loop ((i first) (in? #f))
      (if (fx>= i end)
        (values #f #f)
        (let (k (string-ref pattern i))
          (cond
           ((and (char=? k #\]) (fx> i first))
            (values (if negative? (not in?) in?) (fx1+ i)))
           ((and (char=? k #\[) (fx< (fx1+ i) end) (char=? (string-ref pattern (fx1+ i)) #\:)
                 (string-contains pattern ":]" (fx+ i 2)))
            => (lambda (close)
                 (loop (fx+ close 2) (or in? (char-class? (substring pattern (fx+ i 2) close) c)))))
           (else
            (let* ((i (if (and (char=? k #\\) (fx< (fx1+ i) end)) (fx1+ i) i))
                   (from (string-ref pattern i)))
              (if (and (fx< (fx+ i 2) end) (char=? (string-ref pattern (fx1+ i)) #\-)
                       (not (char=? (string-ref pattern (fx+ i 2)) #\])))
                (let* ((to-at (if (and (char=? (string-ref pattern (fx+ i 2)) #\\) (fx< (fx+ i 3) end)) (fx+ i 3) (fx+ i 2))))
                  (loop (fx1+ to-at) (or in? (char<=? from c (string-ref pattern to-at)))))
                (loop (fx1+ i) (or in? (char=? from c))))))))))))

(def (char-class? name c)
  (def (between? a b) (char<=? a c b))
  (def (alpha?) (or (between? #\a #\z) (between? #\A #\Z)))
  (def (digit?) (between? #\0 #\9))
  (case (string->symbol name)
    ((alpha) (alpha?))
    ((digit) (digit?))
    ((alnum) (or (alpha?) (digit?)))
    ((upper) (between? #\A #\Z))
    ((lower) (between? #\a #\z))
    ((space) (and (memv c '(#\space #\tab #\newline #\return #\vtab #\page)) #t))
    ((blank) (and (memv c '(#\space #\tab)) #t))
    ((xdigit) (or (digit?) (between? #\a #\f) (between? #\A #\F)))
    ((punct) (and (between? #\! #\~) (not (alpha?)) (not (digit?))))
    ((graph) (between? #\! #\~))
    ((print) (between? #\space #\~))
    ((cntrl) (or (char<? c #\space) (char=? c #\delete)))
    (else #f)))

;; text: the pattern. negative?: !pattern. directory?: pattern/. whole?: for the path from the directory of the file
;; that has it, not only for the last name of a path.
(defstruct Rule
  ((text       : :string)
   (negative?  : :boolean)
   (directory? : :boolean)
   (whole?     : :boolean)
   (literal?   : :boolean)
   value)
  final: #t)

(def (make-rule text value)
  (let* ((negative? (string-prefix? "!" text))
         (text (cond
                (negative? (substring text 1 (string-length text)))
                (else text)))
         (directory? (string-suffix? "/" text))
         (text (if directory? (substring text 0 (- (string-length text) 1)) text))
         (whole? (and (string-index text #\/) #t))
         (text (if (string-prefix? "/" text) (substring text 1 (string-length text)) text)))
    (Rule text negative? directory? whole?
          (not (or (string-index text #\*) (string-index text #\?) (string-index text #\[) (string-index text #\\)))
          value)))

;; path: from the directory of the rule
(def (rule-fits? (r : Rule) path directory?)
  (and (or directory? (not r.directory?))
       (let (text (if r.whole? path (last-name path)))
         (if r.literal?
           (string=? r.text text)
           (wildmatch? r.text text)))))

(def (last-name path)
  (let loop ((i (fx- (string-length path) 1)))
    (cond
     ((fx< i 0) path)
     ((char=? (string-ref path i) #\/) (substring path (fx1+ i) (string-length path)))
     (else (loop (fx- i 1))))))

(def (file-lines v)
  (map (lambda (line) (if (string-suffix? "\r" line) (substring line 0 (- (string-length line) 1)) line))
       (string-split (u8vector->latin1 v) #\newline)))

;; the blanks at the end go, but not after a backslash
(def (trim-pattern line)
  (let loop ((end (string-length line)))
    (if (and (fx> end 0) (char=? (string-ref line (fx- end 1)) #\space)
             (not (and (fx> end 1) (char=? (string-ref line (fx- end 2)) #\\))))
      (loop (fx- end 1))
      (substring line 0 end))))

;; ---- .gitignore

;; the last rule first
(def (parse-ignores v)
  (reverse
   (filter-map (lambda (line)
                 (let (line (trim-pattern line))
                   (and (not (string-empty? line))
                        (not (string-prefix? "#" line))
                        (not (string=? line "/"))
                        (make-rule line #f))))
               (file-lines v))))

;; tables: the rules of each directory (its name with a / at the end, or "")
(defstruct Ignores
  ((repo : Repository)
   tables
   everywhere)
  final: #t)

(def (new-ignores (repo : Repository))
  => Ignores
  (let* ((excludes (or (repository-config repo "core.excludesfile")
                       (string-append (let (xdg (getenv "XDG_CONFIG_HOME" #f))
                                        (if (and xdg (not (string-empty? xdg))) xdg (string-append (home-directory) "/.config")))
                                      "/git/ignore")))
         (rules (lambda (path) (let (v (read-file* path)) (if v (parse-ignores v) [])))))
    (Ignores repo (make-hash-table-string)
             (append (rules (common-file repo "info/exclude"))
                     (rules (path->bytes (expand-home excludes)))))))

(def (directory-rules (ig : Ignores) dir)
  (or (hash-get ig.tables dir)
      (let* ((path (worktree-file ig.repo (string-append dir ".gitignore")))
             (d (file-details path))
             (v (and d (details-regular? d) (read-file* path)))
             (rules (if v (parse-ignores v) [])))
        (hash-put! ig.tables dir rules)
        rules)))

;; Whether `path` (from the top, no / at the end) is ignored, when the directory it's in is not.
(def (ignored? (ig         : Ignores)
               (path       : :string)
               (directory? : :boolean))
  => :boolean
  (def (decide rules path none)
    (let loop ((l rules))
      (cond
       ((null? l) (none))
       ((rule-fits? (car l) path directory?) (not (Rule-negative? (car l))))
       (else (loop (cdr l))))))
  (: (let up ((dir (directory-part path)))
       (decide (directory-rules ig dir)
               (substring path (string-length dir) (string-length path))
               (lambda ()
                 (if (string-empty? dir)
                   (decide ig.everywhere path (lambda () #f))
                   (up (directory-part (substring dir 0 (- (string-length dir) 1))))))))
     :boolean))

;; "a/b/" of "a/b/c", "" of "c"
(def (directory-part path)
  => :string
  (substring path 0 (- (string-length path) (string-length (last-name path)))))

;; ---- .gitattributes: only what concerns the ends of lines

;; source: gives the .gitattributes of a directory ("" or "a/b/") as a byte vector, or #f
(defstruct Attributes
  ((repo : Repository)
   (source : :procedure)
   tables
   everywhere)
  final: #t)

(def (new-attributes (repo   : Repository)
                     (source : :procedure))
  => Attributes
  (let ((own (read-file* (common-file repo "info/attributes")))
        (user (read-file* (path->bytes (expand-home (repository-config repo "core.attributesfile" "~/.config/git/attributes"))))))
    (Attributes repo source (make-hash-table-string)
                (cons (if own (parse-attributes own) []) (if user (parse-attributes user) [])))))

(def (parse-attributes v)
  (reverse
   (filter-map
    (lambda (line)
      (let (words (filter (lambda (w) (not (string-empty? w)))
                          (string-split (string-map (lambda (c) (if (char=? c #\tab) #\space c)) line) #\space)))
        (and (pair? words)
             (not (string-prefix? "#" (car words)))
             (not (string-prefix? "[attr]" (car words)))
             (let (value (append-map (lambda (w)
                                       (cond
                                        ((member w '("text" "crlf")) '((text . set)))
                                        ((member w '("-text" "-crlf" "binary")) '((text . unset)))
                                        ((string=? w "text=auto") '((text . auto)))
                                        ((string=? w "crlf=input") '((text . set) (eol . lf)))
                                        ((member w '("!text" "!crlf")) '((text . #f)))
                                        ((string=? w "eol=lf") '((eol . lf)))
                                        ((string=? w "eol=crlf") '((eol . crlf)))
                                        ((string=? w "!eol") '((eol . #f)))
                                        (else [])))
                                     (cdr words)))
               (and (pair? value)
                    (make-rule (car words) (reverse value)))))))
    (file-lines v))))

(def (append-map f list)
  (apply append (map f list)))

(def (attribute (a : Attributes) path name)
  (def (look rules path)                ; the pair, or #f
    (ormap (lambda (r) (and (rule-fits? r path #f) (not (Rule-directory? r)) (assq name (Rule-value r)))) rules))
  (def (table dir)
    (or (hash-get a.tables dir)
        (let* ((v (a.source dir))
               (rules (if v (parse-attributes v) [])))
          (hash-put! a.tables dir rules)
          rules)))
  (let (found
        (or (look (car a.everywhere) path)
            (let up ((dir (directory-part path)))
              (or (look (table dir) (substring path (string-length dir) (string-length path)))
                  (and (not (string-empty? dir))
                       (up (directory-part (substring dir 0 (- (string-length dir) 1)))))))
            (look (cdr a.everywhere) path)))
    (and found (cdr found))))

;; How the ends of lines of a file are converted. Two values: the kind of file, 'text, 'auto (when it looks like text)
;; or #f (never), and the ends of lines in the worktree, 'lf or 'crlf.
(def (text-conversion (a    : Attributes)
                      (path : :string))
  (let* ((text (attribute a path 'text))
         (eol (attribute a path 'eol))
         (autocrlf (string-downcase (repository-config a.repo "core.autocrlf" "false")))
         (auto? (member autocrlf '("true" "input" "yes" "on" "1")))
         (kind (case text
                 ((set) 'text)
                 ((unset) #f)
                 ((auto) 'auto)
                 (else (cond (eol 'text) (auto? 'auto) (else #f))))))
    (values kind
            (cond
             (eol eol)
             ((string=? autocrlf "input") 'lf)
             (auto? 'crlf)
             ((string-ci=? (repository-config a.repo "core.eol" "native") "crlf") 'crlf)
             (else 'lf)))))

;; four values: how many LF, CR LF, and other CR there are, and whether it's binary
(def (line-ends (v : :u8vector))
  (let (end (u8vector-length v))
    (let loop ((i 0) (lf 0) (crlf 0) (cr 0) (printable 0) (other 0) (nul? #f))
      (if (fx= i end)
        (values lf crlf cr (or nul? (fx> cr 0) (fx< (fxarithmetic-shift-right printable 7) other)))
        (let (b (u8vector-ref v i))
          (cond
           ((fx= b 10) (loop (fx1+ i) (fx1+ lf) crlf cr printable other nul?))
           ((fx= b 13)
            (if (and (fx< (fx1+ i) end) (fx= (u8vector-ref v (fx1+ i)) 10))
              (loop (fx+ i 2) lf (fx1+ crlf) cr printable other nul?)
              (loop (fx1+ i) lf crlf (fx1+ cr) printable other nul?)))
           ((fx= b 0) (loop (fx1+ i) lf crlf cr printable (fx1+ other) #t))
           ((or (fx= b 127) (and (fx< b 32) (not (memv b '(8 9 27 12)))))
            (loop (fx1+ i) lf crlf cr printable (fx1+ other) nul?))
           (else (loop (fx1+ i) lf crlf cr (fx1+ printable) other nul?))))))))

;; The content of a file as it is kept in the repository.
;; old: gives what the repository has of the file now, or #f: a text with CR LF there stays like that.
(def (to-repository (a    : Attributes)
                    (path : :string)
                    (v    : :u8vector)
                    (old  : :procedure))
  => :u8vector
  (let-values (((kind _) (text-conversion a path)))
    (if (not kind)
      v
      (let-values (((lf crlf cr binary?) (line-ends v)))
        (if (or (fx= crlf 0)
                (and (eq? kind 'auto)
                     (or binary?
                         (let (before (old))
                           (and before
                                (let-values (((_ crlf __ binary?) (line-ends before)))
                                  (and (not binary?) (fx> crlf 0))))))))
          v
          (let (out (make-u8vector (fx- (u8vector-length v) crlf)))
            (let loop ((i 0) (j 0))
              (if (fx= j (u8vector-length out))
                out
                (let (b (u8vector-ref v i))
                  (if (and (fx= b 13) (fx< (fx1+ i) (u8vector-length v)) (fx= (u8vector-ref v (fx1+ i)) 10))
                    (loop (fx1+ i) j)
                    (begin
                      (u8vector-set! out j b)
                      (loop (fx1+ i) (fx1+ j)))))))))))))

;; The content of a file as it is checked out.
(def (to-worktree (a    : Attributes)
                  (path : :string)
                  (v    : :u8vector))
  => :u8vector
  (let-values (((kind eol) (text-conversion a path)))
    (if (not (and kind (eq? eol 'crlf)))
      v
      (let-values (((lf crlf cr binary?) (line-ends v)))
        (if (or (fx= lf 0)
                (and (eq? kind 'auto) (or binary? (fx> crlf 0) (fx> cr 0))))
          v
          (let (out (make-u8vector (fx+ (u8vector-length v) lf)))
            (let loop ((i 0) (j 0) (last 0))
              (if (fx= i (u8vector-length v))
                out
                (let (b (u8vector-ref v i))
                  (if (and (fx= b 10) (not (fx= last 13)))
                    (begin
                      (u8vector-set! out j 13)
                      (u8vector-set! out (fx1+ j) 10)
                      (loop (fx1+ i) (fx+ j 2) b))
                    (begin
                      (u8vector-set! out j b)
                      (loop (fx1+ i) (fx1+ j) b))))))))))))
