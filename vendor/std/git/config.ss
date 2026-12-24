;;; -*- Gerbil -*-
;;; © Gerbil contributors
;;; git's settings: files of [section "subsection"] and key = value.
;;; Settings are a list of (key . value) in the order they were read, where the last one counts. A key is
;;; "section.subsection.name", section and name in small letters.
(import ./error
        ./native)
(export parse-config
        read-config
        config-ref
        config-ref-all
        config-true?
        config-set!
        config-unset-section!
        home-directory
        expand-home)

(def (home-directory)
  => :string
  (: (or (getenv "HOME" #f) "/") :string))

(def (expand-home (path : :string))
  => :string
  (if (string-prefix? "~/" path)
    (string-append (home-directory) (substring path 1 (string-length path)))
    path))

(def (read-text path)
  (alet (v (read-file* (path->bytes path)))
    (bytes->path (u8vector->latin1 v))))

(def (relative-to file path)
  (let (path (expand-home path))
    (if (string-prefix? "/" path)
      path
      (path-expand path (path-directory file)))))

;; The value of a line, from `at`: quotes, escapes, comments, and lines that go on after a backslash.
;; Two values: the text, and where the next line begins.
(def (parse-value str at)
  (let (end (string-length str))
    (let loop ((i at) (quoted? #f) (chars []) (kept 0) (count 0))
      ;; kept: how many of the characters stay when the blanks at the end go
      (def (add c i)
        (loop i quoted? (cons c chars) (if (or quoted? (not (char-whitespace? c))) (fx1+ count) kept) (fx1+ count)))
      (def (done i)
        (values (list->string (reverse (list-tail chars (fx- count kept)))) i))
      (if (fx>= i end)
        (done end)
        (let (c (string-ref str i))
          (cond
           ((char=? c #\newline) (done (fx1+ i)))
           ((char=? c #\") (loop (fx1+ i) (not quoted?) chars (if quoted? count kept) count))
           ((and (memv c '(#\# #\;)) (not quoted?))
            (done (fx1+ (or (string-index str #\newline i) end))))
           ((and (char=? c #\\) (fx< (fx1+ i) end))
            (let (c (string-ref str (fx1+ i)))
              (case c
                ((#\newline) (loop (fx+ i 2) quoted? chars kept count))
                ((#\n) (add #\newline (fx+ i 2)))
                ((#\t) (add #\tab (fx+ i 2)))
                ((#\b) (add #\backspace (fx+ i 2)))
                (else (add c (fx+ i 2))))))
           ((and (null? chars) (not quoted?) (char-whitespace? c)) (loop (fx1+ i) quoted? chars kept count))
           ((and (char=? c #\return) (fx< (fx1+ i) end) (char=? (string-ref str (fx1+ i)) #\newline))
            (loop (fx1+ i) quoted? chars kept count))
           (else (add c (fx1+ i)))))))))

;; [section "subsection"] from the bracket at `at`: its name, and where it ends
(def (parse-section str at)
  (let (end (string-length str))
    (let loop ((i (fx1+ at)) (chars []))
      (if (fx>= i end)
        (raise-git-error parse-config "a section without ]")
        (let (c (string-ref str i))
          (cond
           ((char=? c #\]) (values (list->string (reverse chars)) (fx1+ i)))
           ((char=? c #\")
            (let sub ((i (fx1+ i)) (chars (cons #\. chars)))
              (when (fx>= i end)
                (raise-git-error parse-config "a section without ]"))
              (let (c (string-ref str i))
                (cond
                 ((char=? c #\") (loop (fx1+ i) chars))
                 ((and (char=? c #\\) (fx< (fx1+ i) end)) (sub (fx+ i 2) (cons (string-ref str (fx1+ i)) chars)))
                 (else (sub (fx1+ i) (cons c chars)))))))
           ((char-whitespace? c) (loop (fx1+ i) chars))
           (else (loop (fx1+ i) (cons (char-downcase c) chars)))))))))

;; For each setting calls (found key value start end), and for each section (section name start end).
(def (scan-config str found section)
  (let (end (string-length str))
    (let loop ((at 0) (name ""))
      (when (fx< at end)
        (let (c (string-ref str at))
          (cond
           ((char-whitespace? c) (loop (fx1+ at) name))
           ((memv c '(#\# #\;)) (loop (fx1+ (or (string-index str #\newline at) end)) name))
           ((char=? c #\[)
            (let-values (((name next) (parse-section str at)))
              (section name at next)
              (loop next name)))
           (else
            (let key-end ((i at))
              (if (and (fx< i end) (let (c (string-ref str i)) (or (char-alphabetic? c) (char-numeric? c) (char=? c #\-))))
                (key-end (fx1+ i))
                (let (key (string-append name "." (string-downcase (substring str at i))))
                  (when (fx= i at)
                    (raise-git-error parse-config "bad line in the settings:"
                                     (substring str at (or (string-index str #\newline at) end))))
                  (let blanks ((i i))
                    (cond
                     ((and (fx< i end) (memv (string-ref str i) '(#\space #\tab))) (blanks (fx1+ i)))
                     ((and (fx< i end) (char=? (string-ref str i) #\=))
                      (let-values (((value next) (parse-value str (fx1+ i))))
                        (found key value at next)
                        (loop next name)))
                     (else
                      (let (next (fx1+ (or (string-index str #\newline i) end)))
                        (found key "true" at next)
                        (loop next name)))))))))))))))

;; Whether [includeIf "gitdir:…"] is about git-dir.
(def (include-here? key git-dir)
  (let (pattern
        (cond
         ((string-prefix? "includeif.gitdir:" key) (substring key 17 (- (string-length key) 5)))
         ((string-prefix? "includeif.gitdir/i:" key) (substring key 19 (- (string-length key) 5)))
         (else #f)))
    (and pattern git-dir
         (let* ((pattern (expand-home pattern))
                (pattern (if (string-suffix? "**" pattern)
                           (substring pattern 0 (- (string-length pattern) 2))
                           pattern))
                (dir (string-append git-dir "/")))
           (cond
            ((not (string-suffix? "/" pattern)) (string=? git-dir pattern))
            ((string-prefix? "/" pattern) (string-prefix? pattern dir))
            (else (and (string-contains dir (string-append "/" pattern)) #t)))))))

(def (parse-config (text    : :string)
                   file:    (file    :? :string := #f)
                   git-dir: (git-dir :? :string := #f)
                   depth:   (depth   : :fixnum := 0))
  => :list
  (let (settings [])
    (scan-config text
      (lambda (key value . _)
        (set! settings (cons (cons key value) settings))
        (when (and file (fx< depth 10)
                   (or (string=? key "include.path")
                       (and (string-prefix? "includeif." key) (string-suffix? ".path" key) (include-here? key git-dir))))
          (let* ((path (relative-to file value))
                 (text (read-text path)))
            (when text
              (set! settings
                (append (reverse (parse-config text file: path git-dir: git-dir depth: (fx1+ depth))) settings))))))
      void)
    (reverse settings)))

;; The settings of the system, the user and a repository (its common directory; none without one),
;; then those of GIT_CONFIG_COUNT.
(def (read-config common-dir: (common-dir :? :string := #f)
                  git-dir:    (git-dir    :? :string := common-dir))
  (let* ((xdg (let (dir (getenv "XDG_CONFIG_HOME" #f))
                (if (and dir (not (string-empty? dir))) dir (path-expand ".config" (home-directory)))))
         (system (if (config-true? [(cons "x" (or (getenv "GIT_CONFIG_NOSYSTEM" #f) "false"))] "x" #f)
                   []
                   [(or (getenv "GIT_CONFIG_SYSTEM" #f) "/etc/gitconfig")]))
         (user (cond
                ((getenv "GIT_CONFIG_GLOBAL" #f) => list)
                (else [(path-expand "git/config" xdg) (path-expand ".gitconfig" (home-directory))])))
         (own (if common-dir [(path-expand "config" common-dir)] []))
         (count (or (string->number (or (getenv "GIT_CONFIG_COUNT" #f) "0")) 0)))
    (append
     (append-map (lambda (file)
                   (let (text (read-text file))
                     (if text (parse-config text file: file git-dir: git-dir) [])))
                 (append system user own))
     (let loop ((i 0))
       (if (< i count)
         (let ((key (getenv (string-append "GIT_CONFIG_KEY_" (number->string i)) #f))
               (value (getenv (string-append "GIT_CONFIG_VALUE_" (number->string i)) "")))
           (if key (cons (cons (canonical-key key) value) (loop (+ i 1))) (loop (+ i 1))))
         [])))))

(def (append-map f list)
  (apply append (map f list)))

(def (canonical-key key)
  (let-values (((section name) (split-key key)))
    (let (dot (string-index section #\.))
      (string-append (if dot
                       (string-append (string-downcase (substring section 0 dot))
                                      (substring section dot (string-length section)))
                       (string-downcase section))
                     "." (string-downcase name)))))

(def (split-key key)
  (let loop ((i (- (string-length key) 1)))
    (cond
     ((<= i 0) (raise-git-error config-set! "not the name of a setting:" key))
     ((char=? (string-ref key i) #\.)
      (values (substring key 0 i) (substring key (+ i 1) (string-length key))))
     (else (loop (- i 1))))))

(def (config-ref (settings : :list)
                 (key      : :string)
                 (default  : :t := #f))
  (let loop ((l settings) (value default))
    (cond
     ((null? l) value)
     ((string=? (caar l) key) (loop (cdr l) (cdar l)))
     (else (loop (cdr l) value)))))

(def (config-ref-all (settings : :list)
                     (key      : :string))
  (filter-map (lambda (p) (and (string=? (car p) key) (cdr p))) settings))

(def (config-true? (settings : :list)
                   (key      : :string)
                   (default  : :t := #f))
  (let (value (config-ref settings key))
    (if value
      (and (member (string-downcase value) '("true" "yes" "on" "1")) #t)
      default)))

(def (quote-value value)
  (let (quoted
        (string-append
         (string-concatenate
          (map (lambda (c)
                 (case c
                   ((#\\) "\\\\")
                   ((#\") "\\\"")
                   ((#\newline) "\\n")
                   ((#\tab) "\\t")
                   (else (string c))))
               (string->list value)))))
    (if (or (string-empty? value)
            (char-whitespace? (string-ref value 0))
            (char-whitespace? (string-ref value (- (string-length value) 1)))
            (string-index value #\#)
            (string-index value #\;))
      (string-append "\"" quoted "\"")
      quoted)))

(def (string-concatenate strings)
  (apply string-append strings))

(def (section-heading section)
  (let (dot (string-index section #\.))
    (if dot
      (string-append "[" (substring section 0 dot) " \""
                     (string-concatenate
                      (map (lambda (c) (if (memv c '(#\\ #\")) (string #\\ c) (string c)))
                           (string->list (substring section (+ dot 1) (string-length section)))))
                     "\"]\n")
      (string-append "[" section "]\n"))))

(def (update-file file change)
  (let* ((path (path->bytes file))
         (lock (string-append path ".lock"))
         (old (or (read-text file) "")))
    (write-file/bytes lock (string->utf8 (change old)) new: #t)
    (rename! lock path)))

;; Sets `key` in a file. add?: adds another value instead of replacing the last one.
(def (config-set! (file  : :string)
                  (key   : :string)
                  (value : :string)
                  add?:  (add? : :boolean := #f))
  => :void
  (let*-values (((key) (canonical-key key))
                ((section name) (split-key key)))
    (update-file file
      (lambda (text)
        (let ((line (string-append "\t" (substring key (+ (string-length section) 1) (string-length key)) " = " (quote-value value) "\n"))
              (at #f) (until #f) (current #f) (section-end #f))
          (scan-config text
            (lambda (k _ start end)
              (when (equal? current section) (set! section-end end))
              (when (and (string=? k key) (not add?)) (set! at start) (set! until end)))
            (lambda (s _ end)
              (set! current s)
              (when (string=? s section)
                (set! section-end (let (e (string-index text #\newline end)) (if e (+ e 1) (string-length text)))))))
          (def (splice from to)
            (let ((before (substring text 0 from)))
              (string-append before (if (or (string-empty? before) (string-suffix? "\n" before)) "" "\n")
                             line (substring text to (string-length text)))))
          (cond
           (at
            (let (from (let back ((i at)) (if (and (> i 0) (memv (string-ref text (- i 1)) '(#\space #\tab))) (back (- i 1)) i)))
              (splice from (min until (string-length text)))))
           (section-end (splice (min section-end (string-length text)) (min section-end (string-length text))))
           (else
            (string-append text (if (or (string-empty? text) (string-suffix? "\n" text)) "" "\n")
                           (section-heading section) line))))))))

;; Takes a whole section out of a file.
(def (config-unset-section! (file    : :string)
                            (section : :string))
  => :void
  (update-file file
    (lambda (text)
      (let ((cuts []) (open #f))
        (scan-config text void
          (lambda (s start _)
            (when open
              (set! cuts (cons (cons open start) cuts)))
            (set! open (and (string=? s section) start))))
        (when open
          (set! cuts (cons (cons open (string-length text)) cuts)))
        (let loop ((cuts cuts) (text text))
          (if (null? cuts)
            text
            (loop (cdr cuts)
                  (string-append (substring text 0 (caar cuts))
                                 (substring text (cdar cuts) (string-length text))))))))))
