;;; keys.ss: who is signed in where: forgejo-cli/keys.json, the same file as fj's.
(import ./sys ./text ./ftl ./fail ./url ./json ./api ./date ./git ./client-ids)
(export #t)

(defstruct Keys (hosts aliases default-ssh))   ; tables by host; default-ssh: a list
(def (data-dir name var fallback) (let (x (getenv var #f)) (in (if (and x (starts? x "/")) x (in (need (getenv "HOME" #f) (T "project-dir-not-found")) fallback)) name)))
(def (keys-file) (in (data-dir "forgejo-cli" "XDG_DATA_HOME" ".local/share") "keys.json"))
(def (load-keys)
  (let* ((t (read-text (keys-file))) (j (if t (with-catch (lambda (e) (fail! (str "cannot read " (keys-file) ": not the JSON expected"))) (lambda () (parse-json t))) (make-hash-table))))
    (when (and t (not (hash-table? (@ j 'hosts)))) (fail! (str "missing field `hosts` in " (keys-file))))
    (make-Keys (or (@ j 'hosts) (make-hash-table)) (or (@ j 'aliases) (make-hash-table)) (@l j 'default_ssh))))
(def (make-dirs! d) (unless (or (blank? d) (file-exists? d)) (make-dirs! (or (parent d) "")) (create-directory d)))
(def (save-keys! k)
  (let* ((f (keys-file)) (_ (make-dirs! (parent f))) (new (str f ".new")))
    (when (file-exists? new) (delete-file new))
    (make-private-file! new)   ; never half a file, never one others can read
    (call-with-output-file (list path: new char-encoding: 'UTF-8 create: #f truncate: #t)
      (lambda (p) (display (pretty (vector (cons 'hosts (Keys-hosts-for-file k)) (cons 'aliases (Keys-aliases k)) (cons 'default_ssh (list-sort string<? (Keys-default-ssh k))))) p)))
    (rename-file new f)))
(def (Keys-hosts-for-file k)
  (list->vector (map (lambda (p) (let (l (cdr p)) (cons (car p) (list->vector (map (lambda (n) (cons n (@ l n))) (keep (lambda (n) (@ l n)) '(type token refresh_token expires_at)))))))
                     (list-sort (lambda (a b) (string<? (str (car a)) (str (car b)))) (hash->list (Keys-hosts k))))))
(def (login k url) (hash-get (Keys-hosts k) (string->symbol (host-name url))))
(def (ssh-by-default? k url) (and (member (host-name url) (Keys-default-ssh k)) #t))
(def (wants-ssh? k url given) (case given ((#f) (ssh-by-default? k url)) ((empty) #t) ((false) #f) (else #t)))
(def (web-host k u)   ; an address for SSH with a port: that one is never the web's. The host as it's signed in, or without a port
  (and (equal? (Url-scheme u) "ssh") (Url-port u)
       (let ((h (Url-host u)) (there (map (lambda (p) (str (car p))) (hash->list (Keys-hosts k)))))
         (or (and (member h there) h) (let (l (keep (lambda (x) (starts? x (str h ":"))) there)) (and (= (length l) 1) (car l))) h))))
(def (deref-alias k u) (let (r (or (hash-get (Keys-aliases k) (string->symbol (host-name u))) (web-host k u))) (if r (need (parse-url (str (Url-scheme u) "://" (let (a (authority u)) (upto a (- (string-length a) (string-length (host-port u))))) r (Url-path u) (Url-rest u))) "bad alias") u)))

;; ---- the time a token ends is written as [year, day of the year, hour, minute, second, nanosecond, offset in 3 parts]
(def (now) (inexact->exact (floor (time->seconds (current-time)))))
(def (stamp->list t)
  (let* ((d (quotient t 86400)) (s (modulo t 86400)) (y (let loop ((y (+ 1970 (quotient d 366)))) (if (<= (days (+ y 1) 1 1) d) (loop (+ y 1)) y))))
    (list y (+ 1 (- d (days y 1 1))) (quotient s 3600) (quotient (modulo s 3600) 60) (modulo s 60) 0 0 0 0)))
(def (list->stamp l) (+ (* 86400 (+ (days (car l) 1 1) (- (cadr l) 1))) (* 3600 (- (list-ref l 2) (list-ref l 6))) (* 60 (- (list-ref l 3) (list-ref l 7))) (- (list-ref l 4) (list-ref l 8))))

(def (oauth-token url fields)   ; asks for a token
  (let-values (((status headers body) (fetch (str (origin url) "/login/oauth/access_token") method: "POST" headers: `(("User-Agent" . ,user-agent) ("Content-Type" . "application/json")) body: (string->utf8 (to-json fields)))))
    (let (j (with-catch (lambda (e) #f) (lambda () (parse-json (utf8->string body)))))
      (cond ((= status 200) j) ((<= 400 status 499) (fail! (str "api error: " (@s j 'error_description)))) (else (fail! (str "unexpected status code " status)))))))
(def (refresh! k url l)
  (when (and (equal? (@ l 'type) "OAuth") (>= (now) (list->stamp (@ l 'expires_at))))
    (let* ((id (need (client-id-for url) (str "Can't refresh token: no client info for " (url->string url) ".")))
           (r (oauth-token url (obj 'grant_type "refresh_token" 'refresh_token (@ l 'refresh_token) 'client_id id 'client_secret ""))))
      (set-oauth! l r) (save-keys! k))))
(def (set-oauth! l r)
  (hash-put! l 'type "OAuth") (hash-put! l 'token (@ r 'access_token)) (hash-put! l 'refresh_token (@ r 'refresh_token))
  (hash-put! l 'expires_at (stamp->list (+ (now) (max 0 (- (@n r 'expires_in) 60))))))   ; a minute early
(def (api-for k url)
  (let (l (login k url)) (when l (refresh! k url l)) (make-Api url (and l (@ l 'token)))))
