;;; -*- Gerbil -*-
;;; © Gerbil contributors
;;; The way to a server: git's protocol (version 0) over HTTP, or over ssh, for which the program ssh is used.
;;; A session begins with what the server has, and then has one request and one answer.
(import :std/encoding/base64
        :std/io
        :std/net/http/client
        :std/net/ssl
        :std/net/url
        ./error
        ./native
        ./config
        ./object
        ./address
        ./credentials)
(export current-ssl-context
        (struct-out Session)
        open-session
        session-request
        close-session!
        session-can?
        session-symref
        read-packet
        packet-line
        flush-packet
        packet-text
        read-acknowledgements
        find-certificates!)

;; refs: ((name . id) …) as the server has them. peeled: a table from the name of a tag to the id it's about.
;; capabilities: a list of strings
(defstruct Session
  ((address      : Address)
   (service      : :string)
   (settings     : :list)
   refs
   peeled
   capabilities
   port                                 ; of ssh, or #f
   reader
   url                                  ; for http: where the repository really is
   authorization)                       ; for http: a header, or #f
  final: #t
  print: (service))

(def +agent+ "git/2.0 (gerbil)")

;; ---- packets: 4 hexadecimal digits for the length, these included, then the content

(def flush-packet (string->utf8 "0000"))

(def (packet-line . parts)
  => :u8vector
  (let* ((parts (map (lambda (p) (if (string? p) (string->utf8 p) p)) parts))
         (size (foldl (lambda (p n) (fx+ n (u8vector-length p))) 4 parts))
         (digits (number->string size 16)))
    (when (fx> size 65520)
      (raise-git-error packet-line "too long for the protocol of git:" size "bytes"))
    (append-u8vectors [(string->utf8 (string-append (make-string (fx- 4 (string-length digits)) #\0) digits)) parts ...])))

;; Fills `v` from `start`.
(def (read-fully (reader : BufferedReader)
                 (v      : :u8vector)
                 (start  : :fixnum := 0))
  => :void
  (let (end (u8vector-length v))
    (let loop ((at start))
      (when (fx< at end)
        (let (n (reader.read v at end))
          (when (fx= n 0)
            (raise-git-error read-packet "the server hung up"))
          (loop (fx+ at n)))))))

;; A packet as a byte vector, 'flush, or the end of the input (an eof-object).
(def (read-packet (reader : BufferedReader))
  (let* ((head (make-u8vector 4))
         (n (reader.read head)))
    (if (fx= n 0)
      #!eof
      (begin
        (read-fully reader head n)
        (let (size (string->number (u8vector->latin1 head) 16))
          (cond
           ((not size)
            (raise-git-error read-packet "the server doesn't speak git's protocol; it began with"
                             (u8vector->latin1 head)))
           ((fx< size 4) 'flush)
           (else
            (let (v (make-u8vector (fx- size 4)))
              (read-fully reader v)
              v))))))))

(def (packet-text (v : :u8vector))
  => :string
  (let* ((str (bytes->text v))
         (n (string-length str)))
    (if (and (fx> n 0) (char=? (string-ref str (fx- n 1)) #\newline))
      (substring str 0 (fx- n 1))
      str)))

;; What a server says before the pack: NAK, or an ACK for each commit that both have. It's one line as a rule, but
;; when a commit was followed by its ancestors, git answers each of them. Gives the packet after them if there are
;; bands; without, what follows is the pack itself, which begins with "PACK" and not with a size, and it gives #f.
(def (read-acknowledgements (reader : BufferedReader) band?)
  (let loop ((packet (read-packet reader)) (first? #t))
    (let (text (and (u8vector? packet)
                    (fx> (u8vector-length packet) 3)
                    (memv (u8vector-ref packet 0) '(65 78)) ; A, N
                    (packet-text packet)))
      (cond
       ((and text (or (string=? text "NAK") (string-prefix? "ACK " text)))
        (and (or band? (eqv? (reader.peek-u8) 48)) ; 0
             (loop (read-packet reader) #f)))
       ((or first? (not band?))
        (raise-git-error read-acknowledgements "the server says:"
                         (if (u8vector? packet) (packet-text packet) "nothing")))
       (else packet)))))

;; ---- what the server has

(def (read-advertisement (s : Session))
  (let (peeled (make-hash-table-string))
    (let loop ((refs []) (first? #t))
      (let (packet (read-packet s.reader))
        (cond
         ((eq? packet 'flush)
          (set! s.refs (reverse refs))
          (set! s.peeled peeled)
          (unless s.capabilities (set! s.capabilities [])))
         ((eof-object? packet)
          (if first?
            (raise-git-error open-session "the server gave no answer; is there such a repository, and may you see it?")
            (raise-git-error open-session "the server hung up")))
         (else
          (let* ((line (packet-text packet))
                 (zero (string-index line #\nul))
                 (text (if zero (substring line 0 zero) line)))
            (when zero
              (set! s.capabilities
                (string-split (substring line (fx1+ zero) (string-length line)) #\space)))
            (cond
             ((string-prefix? "ERR " text)
              (raise-git-error open-session "the server says:" (substring text 4 (string-length text))))
             ((string=? text "version 1") (loop refs first?))
             ((string-prefix? "shallow " text) (loop refs #f))
             ((not (and (fx> (string-length text) 41) (object-id? (substring text 0 40))))
              (raise-git-error open-session "the server doesn't speak git's protocol; it said:" text))
             (else
              (let ((id (substring text 0 40)) (name (substring text 41 (string-length text))))
                (cond
                 ((string=? name "capabilities^{}") (loop refs #f))
                 ((string-suffix? "^{}" name)
                  (hash-put! peeled (substring name 0 (fx- (string-length name) 3)) id)
                  (loop refs #f))
                 (else (loop (cons (cons name id) refs) #f)))))))))))))

(def (session-can? (s    : Session)
                   (name : :string))
  => :boolean
  (and (member name s.capabilities) #t))

;; The branch that HEAD stands for on the server, or #f.
(def (session-symref (s : Session))
  (ormap (lambda (c)
           (and (string-prefix? "symref=HEAD:" c)
                (substring c 12 (string-length c))))
         s.capabilities))

;; ---- opening

;; service: "git-upload-pack", for fetching, or "git-receive-pack", for pushing.
;; identity: a file with a key for ssh, or #f
(def (open-session (address  : Address)
                   (service  : :string)
                   (settings : :list)
                   identity: (identity :? :string := #f))
  => Session
  (let (s (Session address service settings #f #f #f #f #f #f #f))
    (with-catch
     (lambda (e)
       (close-session! s)
       (raise e))
     (lambda ()
       (if (eq? address.kind 'ssh)
         (open-ssh! s identity)
         (open-http! s))))
    s))

(def (close-session! (s : Session))
  => :void
  (when s.port
    (with-catch void (cut close-port s.port))
    (set! s.port #f))
  (when s.reader
    (with-catch void (lambda () (BufferedReader-close s.reader)))
    (set! s.reader #f))
  (void))

;; Sends the request; gives a BufferedReader with the answer.
(def (session-request (s    : Session)
                      (body : :u8vector))
  (cond
   (s.port
    (write-subu8vector body 0 (u8vector-length body) s.port)
    (force-output s.port)
    s.reader)
   (else
    (set! s.reader (Request-reader (http s "POST" (string-append s.url "/" s.service) body)))
    s.reader)))

;; ---- ssh

(def (shell-quote str)
  (string-append "'"
                 (apply string-append
                   (map (lambda (c) (if (char=? c #\') "'\\''" (string c)))
                        (string->list str)))
                 "'"))

(def (open-ssh! (s : Session) identity)
  (using (a s.address :- Address)
    (let* ((command (or (getenv "GIT_SSH_COMMAND" #f) (config-ref s.settings "core.sshcommand")))
           (program (or (getenv "GIT_SSH" #f) "ssh"))
           (arguments
            (append (if identity ["-o" "IdentitiesOnly=yes" "-i" identity] [])
                    (if a.port ["-p" a.port] [])
                    [(if a.user (string-append a.user "@" a.host) a.host)
                     (string-append s.service " " (shell-quote a.path))]))
           (port
            (with-catch
             (lambda (_) (raise-git-error open-session "cannot run ssh, which is needed for this address:" program))
             (lambda ()
               (open-process
                [path: (if command "/bin/sh" program)
                 arguments: (if command ["-c" (string-append command " \"$@\"") "ssh" arguments ...] arguments)
                 stdin-redirection: #t
                 stdout-redirection: #t
                 stderr-redirection: #f])))))
      (set! s.port port)
      (set! s.reader (open-input-port-buffered-reader port))
      (read-advertisement s))))

;; ---- http

;; OpenSSL that is linked into a program knows only the directory it was made for; each system has its own.
(def (find-certificates!)
  => :void
  (unless (or (getenv "SSL_CERT_FILE" #f) (getenv "SSL_CERT_DIR" #f))
    (let (file (find file-exists?
                     '("/etc/ssl/certs/ca-certificates.crt"
                       "/etc/pki/tls/certs/ca-bundle.crt"
                       "/etc/ssl/ca-bundle.pem"
                       "/etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem"
                       "/etc/ssl/cert.pem")))
      (when file
        (setenv "SSL_CERT_FILE" file))))
  (void))

(def (header headers name)
  (ormap (lambda (h) (and (string-ci=? (car h) name) (cdr h))) headers))

;; A program's own certificates and authorities: takes an address, gives an SSL context or #f
(def current-ssl-context (make-parameter #f))

(def (ssl-context-for settings url)
  (cond
   ((and (string-prefix? "https:" url) (current-ssl-context)) => (lambda (choose) (or (choose url) (usual-ssl-context settings))))
   (else (usual-ssl-context settings))))

(def (usual-ssl-context settings)
  (if (verify? settings) (default-client-ssl-context) (insecure-client-ssl-context)))

(def (verify? settings)
  (and (not (getenv "GIT_SSL_NO_VERIFY" #f))
       (config-true? settings "http.sslverify" #t)))

(def (basic credentials)
  (string-append "Basic " (base64-encode (string->utf8 (string-append (car credentials) ":" (cdr credentials))))))

(def (http-once (s : Session) method url body)
  (find-certificates!)
  (http-request (as-url url)
                method: method
                headers: (append (if (string=? method "POST")
                                   [(cons "Content-Type" (string-append "application/x-" s.service "-request"))
                                    (cons "Accept" (string-append "application/x-" s.service "-result"))]
                                   [])
                                 [(cons "User-Agent" +agent+)]
                                 (filter-map (lambda (h)
                                               (let (colon (string-index h #\:))
                                                 (and colon
                                                      (cons (substring h 0 colon)
                                                            (string-trim-start (substring h (fx1+ colon) (string-length h)))))))
                                             (config-ref-all s.settings "http.extraheader"))
                                 (if s.authorization [(cons "Authorization" s.authorization)] []))
                body: body
                follow-redirects: #f
                redirect-history: []
                max-redirects: 0
                ssl-context: (ssl-context-for s.settings (address-without-user (URL-string (as-url url))))))

(def (string-trim-start str)
  (let loop ((i 0))
    (if (and (fx< i (string-length str)) (char-whitespace? (string-ref str i)))
      (loop (fx1+ i))
      (substring str i (string-length str)))))

;; Asks, and asks again with a name and password when the server wants one. Gives the Request; its status is 200.
(def (http (s : Session) method url body)
  (let loop ((tried #f) (asked? #f) (tries 0))
    (let* ((req (http-once s method url body))
           (status (Request-status req))
           (where (address-without-user (URL-string (Request-url req)))))
      (cond
       ((= status 200)
        (when tried
          (credentials-worked! s.settings (site url) tried))
        req)
       ((= status 401)
        (Request-close req)
        (when tried
          (credentials-failed! s.settings (site url) tried)
          (set! s.authorization #f))
        (when (or (and tried (not asked?)) (>= tries 3))
          (raise-git-error open-session "the server refused the name and password for" (site url)))
        (using (a s.address :- Address)
          (let-values (((credentials asked?) (find-credentials s.settings (credential-url s url) a.user a.password)))
            (unless credentials
              (raise-git-error open-session "the server wants a name and password, and there is none for" (site url)))
            (set! s.authorization (basic credentials))
            (loop credentials asked? (+ tries 1)))))
       (else
        (Request-close req)
        (raise-git-error open-session
          (case status
            ((403) "the server doesn't allow this:")
            ((404) "there is no such repository, or you may not see it:")
            (else (string-append "the server answered " (number->string status) " for")))
          where))))))

;; https://host of an address
(def (site url)
  => :string
  (let (i (string-contains url "://"))
    (substring url 0 (or (string-index url #\/ (fx+ i 3)) (string-length url)))))

(def (credential-url s url)
  (if (config-true? (Session-settings s) "credential.usehttppath") url (site url)))

(def (open-http! (s : Session))
  (using (a s.address :- Address)
    (let follow ((base (let (url a.url)
                         (let trim ((n (string-length url)))
                           (if (and (fx> n 0) (char=? (string-ref url (fx- n 1)) #\/)) (trim (fx- n 1)) (substring url 0 n)))))
                 (left 5))
      (let* ((ending (string-append "/info/refs?service=" s.service))
             (req (http-or-redirect s (string-append base ending))))
        (if (string? req)
          ;; the repository is somewhere else; a password is not for another server
          (begin
            (when (or (= left 0) (not (string-suffix? ending req)))
              (raise-git-error open-session "the server sends us to another address:" (address-without-user req)))
            (let (next (substring req 0 (fx- (string-length req) (string-length ending))))
              (unless (string=? (site next) (site base))
                (when (and (string-prefix? "https:" base) (not (string-prefix? "https:" next)))
                  (raise-git-error open-session "the server sends us to an address that isn't safe:" next))
                (set! s.authorization #f)
                (set! a.user #f)
                (set! a.password #f))
              (follow next (- left 1))))
          (let (type (or (header (Request-headers req) "Content-Type") ""))
            (set! s.url base)
            (set! s.reader (Request-reader req))
            (unless (string-prefix? (string-append "application/x-" s.service "-advertisement") type)
              (raise-git-error open-session "there is no git repository at" base))
            (let (first (read-packet s.reader))
              (unless (and (u8vector? first) (string-prefix? "# service=" (packet-text first)))
                (raise-git-error open-session "there is no git repository at" base))
              (read-packet s.reader))    ; the flush after it
            (read-advertisement s)
            (Request-close req)
            (set! s.reader #f)))))))

;; the Request, or where the server says that it is
(def (http-or-redirect (s : Session) url)
  (let* ((req (http-once s "GET" url '#u8()))
         (status (Request-status req)))
    (cond
     ((memv status '(301 302 303 307 308))
      (let (to (header (Request-headers req) "Location"))
        (Request-close req)
        (unless to
          (raise-git-error open-session "the server sends us to another address, but not where"))
        (if (string-contains to "://") to (string-append (site url) to))))
     ((= status 200) req)
     (else
      (Request-close req)
      (http s "GET" url '#u8())))))
