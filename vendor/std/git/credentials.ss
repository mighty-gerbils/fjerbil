;;; -*- Gerbil -*-
;;; © Gerbil contributors
;;; Names and passwords for servers: from git's credential helpers, or asked for.
(import :std/net/uri
        :std/misc/ports
        ./native
        ./config)
(export current-credentials
        find-credentials
        credentials-worked!
        credentials-failed!)

;; #f, or a procedure of an address and a user name (or #f) that gives (user . password), or #f when it has none.
;; It's asked before the helpers and the person.
(def current-credentials (make-parameter #f))

;; Two values: (user . password) or #f, and whether a person was asked for it.
(def (find-credentials (settings : :list)
                       (url      : :string)
                       (user     :? :string)
                       (password :? :string))
  (cond
   ((and user password) (values (cons user password) #f))
   ((and (current-credentials) ((current-credentials) url user)) => (cut values <> #f))
   ((from-helpers settings url user) => (cut values <> #f))
   ((ask settings url user) => (cut values <> #t))
   (else (values #f #f))))

(def (credentials-worked! (settings    : :list)
                          (url         : :string)
                          (credentials : :pair))
  => :void
  (tell-helpers settings url credentials "store"))

(def (credentials-failed! (settings    : :list)
                          (url         : :string)
                          (credentials : :pair))
  => :void
  (tell-helpers settings url credentials "erase"))

;; ---- helpers

(def (split-url url)                    ; scheme, host with port, path
  (let* ((i (string-contains url "://"))
         (rest (substring url (+ i 3) (string-length url)))
         (slash (or (string-index rest #\/) (string-length rest))))
    (values (substring url 0 i) (substring rest 0 slash) (substring rest slash (string-length rest)))))

;; settings that are for this address: credential.x and credential.<url>.x
(def (credential-settings settings url name)
  (filter-map (lambda (p)
                (let (key (car p))
                  (and (or (string=? key (string-append "credential." name))
                           (and (string-prefix? "credential." key)
                                (string-suffix? (string-append "." name) key)
                                (let (base (substring key 11 (- (string-length key) (string-length name) 1)))
                                  (or (string=? base url)
                                      (string-prefix? (if (string-suffix? "/" base) base (string-append base "/"))
                                                      (string-append url "/"))))))
                       (cdr p))))
              settings))

;; an empty one takes back those before it
(def (helpers settings url)
  (let loop ((l (credential-settings settings url "helper")) (found []))
    (cond
     ((null? l) (reverse found))
     ((string-empty? (car l)) (loop (cdr l) []))
     (else (loop (cdr l) (cons (car l) found))))))

(def (helper-command helper action)
  (string-append
   (cond
    ((string-prefix? "!" helper) (substring helper 1 (string-length helper)))
    ((string-prefix? "/" helper) helper)
    (else (string-append "git-credential-" helper)))
   " " action))

;; git keeps its own helpers in a place of its own
(def (helper-path)
  (string-append (or (getenv "GIT_EXEC_PATH" #f) "/usr/lib/git-core")
                 ":/usr/libexec/git-core:/usr/local/libexec/git-core:/opt/homebrew/opt/git/libexec/git-core"))

(def (run-helper helper action settings url lines)
  (let-values (((scheme host path) (split-url url)))
    (let ((process
           (open-process
            [path: "/bin/sh"
             arguments: ["-c" (string-append "PATH=\"$PATH:$1\"; " (helper-command helper action)) "sh" (helper-path)]
             stdin-redirection: #t
             stdout-redirection: #t
             stderr-redirection: #f]))
          (path? (let (l (credential-settings settings url "usehttppath")) (and (pair? l) (member (last l) '("true" "yes" "on" "1"))))))
      (for-each (lambda (l) (display l process) (newline process))
                (append [(string-append "protocol=" scheme) (string-append "host=" host)]
                        (if (and path? (> (string-length path) 1)) [(string-append "path=" (substring path 1 (string-length path)))] [])
                        lines
                        [""]))
      (force-output process)
      (close-output-port process)
      (let (answer (read-all-as-lines process))
        (process-status process)
        (close-port process)
        answer))))

(def (last l)
  (if (null? (cdr l)) (car l) (last (cdr l))))

(def (answered lines name)
  (ormap (lambda (line)
           (and (string-prefix? (string-append name "=") line)
                (substring line (+ (string-length name) 1) (string-length line))))
         lines))

(def (from-helpers settings url user)
  (let (user (or user (let (l (credential-settings settings url "username")) (and (pair? l) (last l)))))
    (ormap (lambda (helper)
             (if (string=? helper "store")
               (from-store url user)
               (let* ((lines (with-catch (lambda (_) [])
                                         (cut run-helper helper "get" settings url
                                              (if user [(string-append "username=" user)] []))))
                      (password (answered lines "password"))
                      (user (or (answered lines "username") user)))
                 (and user password (cons user password)))))
           (helpers settings url))))

(def (tell-helpers settings url credentials action)
  (for-each
    (lambda (helper)
      (with-catch void
        (cut run-helper helper action settings url
             [(string-append "username=" (car credentials)) (string-append "password=" (cdr credentials))])))
    (helpers settings url))
  (void))

;; `store` keeps addresses with user and password, one on each line. Read here, so that git needn't be there.
(def (from-store url user)
  (let-values (((scheme host _) (split-url url)))
    (ormap
     (lambda (file)
       (let (v (read-file* (path->bytes file)))
         (and v
              (ormap
               (lambda (line)
                 (let ((i (string-contains line "://")) (at (string-index-last line #\@)))
                   (and i at
                        (string=? (substring line 0 i) scheme)
                        (let* ((rest (substring line (+ at 1) (string-length line)))
                               (there (substring rest 0 (or (string-index rest #\/) (string-length rest))))
                               (who (substring line (+ i 3) at))
                               (colon (string-index who #\:)))
                          (and colon
                               (string=? (uri-decode there) host)
                               (let ((name (uri-decode (substring who 0 colon)))
                                     (password (uri-decode (substring who (+ colon 1) (string-length who)))))
                                 (and (or (not user) (string=? user name))
                                      (cons name password))))))))
               (string-split (utf8->string v) #\newline)))))
     [(expand-home "~/.git-credentials")
      (string-append (or (getenv "XDG_CONFIG_HOME" #f) (expand-home "~/.config")) "/git/credentials")])))

(def (string-index-last str c)
  (let loop ((i (- (string-length str) 1)))
    (cond ((< i 0) #f) ((char=? (string-ref str i) c) i) (else (loop (- i 1))))))

;; ---- a person

;; by the program that is set for it, or else on the terminal
(def (ask settings url user)
  (let ((program (ormap (lambda (p) (and p (not (string-empty? p)) p))
                        [(getenv "GIT_ASKPASS" #f) (config-ref settings "core.askpass") (getenv "SSH_ASKPASS" #f)])))
    (def (question what)
      (string-append what " for '" url "': "))
    (def (named user)
      (let (i (string-contains url "://"))
        (string-append (substring url 0 (+ i 3)) (uri-encode user) "@" (substring url (+ i 3) (string-length url)))))
    (def (password-question user)
      (string-append "Password for '" (named user) "': "))
    (cond
     (program
      (let* ((run (lambda (text)
                    (let* ((p (open-process [path: program arguments: [text] stdin-redirection: #f stdout-redirection: #t stderr-redirection: #f]))
                           (answer (read-line p))
                           (status (process-status p)))
                      (close-port p)
                      (and (= status 0) (string? answer) answer))))
             (user (or user (run (question "Username"))))
             (password (and user (run (password-question user)))))
        (and password (cons user password))))
     ((equal? (getenv "GIT_TERMINAL_PROMPT" #f) "0") #f)
     (else
      (let (tty (with-catch (lambda (_) #f) (cut open-file [path: "/dev/tty" char-encoding: 'UTF-8])))
        (and tty
             (unwind-protect
               (let* ((user (or user
                                (begin
                                  (display (question "Username") tty)
                                  (force-output tty)
                                  (let (line (read-line tty)) (and (string? line) line)))))
                      (password (and user (read-password tty tty prompt: (password-question user)))))
                 (and password (cons user password)))
               (close-port tty))))))))
