;;; -*- Gerbil -*-
;;; © Gerbil contributors
;;; Addresses of repositories: https://host/path, ssh://user@host:port/path, user@host:path, or a directory.
(import :std/net/uri
        ./error
        ./config)
(export (struct-out Address)
        parse-address
        address-without-user
        rewrite-address)

;; kind: 'http (also https), 'ssh or 'local. url: for http, without user and password. user, password, port: or #f.
;; path: for ssh and local
(defstruct Address
  ((kind : :symbol)
   (url  : :string)
   (host :? :string)
   (port :? :string)
   (user :? :string)
   (password :? :string)
   (path : :string))
  final: #t
  print: (kind host path))

(def (from str n)
  => :string
  (substring str n (string-length str)))

(def (string-last-index str c)
  (let loop ((i (fx- (string-length str) 1)))
    (cond
     ((fx< i 0) #f)
     ((char=? (string-ref str i) c) i)
     (else (loop (fx- i 1))))))

;; three values: user and password, or #f, and the rest: host:port
(def (split-authority authority)
  (let (at (string-last-index authority #\@))
    (if at
      (let* ((who (substring authority 0 at))
             (colon (string-index who #\:)))
        (values (uri-decode (if colon (substring who 0 colon) who))
                (and colon (uri-decode (from who (fx1+ colon))))
                (from authority (fx1+ at))))
      (values #f #f authority))))

(def (split-port host)                  ; [::1]:22 too
  (let ((colon (string-last-index host #\:))
        (bracket (string-last-index host #\])))
    (if (and colon (or (not bracket) (fx> colon bracket)))
      (values (substring host 0 colon) (let (p (from host (fx1+ colon))) (and (not (string-empty? p)) p)))
      (values host #f))))

(def (strip-brackets host)
  (if (and (string-prefix? "[" host) (string-suffix? "]" host))
    (substring host 1 (fx- (string-length host) 1))
    host))

(def (parse-address (str : :string))
  => Address
  (let (scheme-end (string-contains str "://"))
    (cond
     (scheme-end
      (let* ((scheme (string-downcase (substring str 0 scheme-end)))
             (rest (from str (fx+ scheme-end 3)))
             (slash (or (string-index rest #\/) (string-length rest)))
             (path (from rest slash)))
        (cond
         ((string=? scheme "file")
          (Address 'local str #f #f #f #f (uri-decode path)))
         ((member scheme '("http" "https"))
          (let-values (((user password host) (split-authority (substring rest 0 slash))))
            (when (string-empty? host)
              (raise-git-error parse-address "an address without a host:" str))
            (Address 'http (string-append scheme "://" host path) host #f user password path)))
         ((member scheme '("ssh" "git+ssh" "ssh+git"))
          (let*-values (((user password host) (split-authority (substring rest 0 slash)))
                        ((host port) (split-port host))
                        ((path) (uri-decode path)))
            (ssh-address str (strip-brackets host) port user
                         ;; /~user/x is in the home of user
                         (if (string-prefix? "/~" path) (from path 1) path))))
         (else
          (raise-git-error parse-address "a way to reach a repository that is not known here:" scheme)))))
     ;; host:path, when there is no slash before the colon
     ((let ((slash (string-index str #\/)) (colon (string-index str #\:)))
        (and colon (or (not slash) (fx< colon slash) (string-prefix? "[" str))))
      (let* ((bracket (if (string-contains str "[") (string-index str #\]) #f))
             (colon (string-index str #\: (or bracket 0))))
        (unless colon
          (raise-git-error parse-address "not an address:" str))
        (let-values (((user _ host) (split-authority (substring str 0 colon))))
          (ssh-address str (strip-brackets host) #f user (from str (fx1+ colon))))))
     (else (Address 'local str #f #f #f #f (expand-home str))))))

;; ssh would take what begins with - for an option
(def (ssh-address str host port user path)
  (when (or (string-empty? host) (string-empty? path)
            (string-prefix? "-" host) (string-prefix? "-" path)
            (and user (string-prefix? "-" user))
            (and port (not (string->number port))))
    (raise-git-error parse-address "not an address:" str))
  (Address 'ssh str host port user #f path))

;; For messages and files, where no password belongs.
(def (address-without-user (str : :string))
  => :string
  (let (a (with-catch (lambda (_) #f) (cut parse-address str)))
    (if (and a (eq? (Address-kind a) 'http)) (Address-url a) str)))

;; What url.<base>.insteadOf makes of an address, and for pushing url.<base>.pushInsteadOf.
(def (rewrite-address (settings : :list)
                      (str      : :string)
                      push?:    (push? : :boolean := #f))
  => :string
  (def (rewrite ending)
    (let loop ((l settings) (best "") (base #f))
      (cond
       ((null? l) (and base (string-append base (from str (string-length best)))))
       ((and (string-prefix? "url." (caar l))
             (string-suffix? ending (caar l))
             (string-prefix? (cdar l) str)
             (fx> (string-length (cdar l)) (string-length best)))
        (loop (cdr l) (cdar l) (substring (caar l) 4 (fx- (string-length (caar l)) (string-length ending)))))
       (else (loop (cdr l) best base)))))
  (: (or (and push? (rewrite ".pushinsteadof"))
         (rewrite ".insteadof")
         str)
     :string))
