;;; tls.ss: certificates of our own, and authorities, for servers that want them: git's settings http.sslCert, sslKey and sslCAInfo, also for one address.
(import :std/net/ssl (prefix-in :clan/git git/) ./text ./fail ./url ./git ./settings)
(export tls-context git-uses-ours!)
(extern %tls-files)
(begin-foreign
  (namespace ("fjerbil/src/tls#" %tls-files))
  (c-declare "#include <openssl/ssl.h>\n#include <openssl/err.h>\nstatic int fj_tls(SSL_CTX*c,char*cert,char*key,char*ca){int r=0; if(*cert&&SSL_CTX_use_certificate_chain_file(c,cert)!=1) r=1; else if(*cert&&SSL_CTX_use_PrivateKey_file(c,*key?key:cert,SSL_FILETYPE_PEM)!=1) r=2; else if(*ca&&SSL_CTX_load_verify_locations(c,ca,0)!=1) r=3; ERR_clear_error(); return r;}\n")
  (define %tls-files (c-lambda (scheme-object UTF-8-string UTF-8-string UTF-8-string) int "___return(fj_tls(___CAST(SSL_CTX*,___FOREIGN_PTR_FIELD(___arg1)),___arg2,___arg3,___arg4));")))

(def settings (let (l #f) (lambda () (or l (begin (set! l (let (g (discover)) (if g (read-config g) (user-settings)))) l)))))
(def (tidy f) (if (starts? f "~/") (in (home) (from f 2)) f))
(def (http-setting name variable url)   ; or "". For the address that fits best
  (let (v (getenv variable #f))
    (if (and v (not (blank? v))) v
        (let loop ((l (settings)) (best "") (size -1))
          (if (null? l) (tidy best)
              (let* ((k (caar l)) (end (str "." name))
                     (n (cond ((equal? k (str "http" end)) 0)
                              ((and (starts? k "http.") (ends? k end) (> (string-length k) (+ 5 (string-length end))))
                               (let* ((a (substring k 5 (- (string-length k) (string-length end)))) (a (strip-suffix a "/"))) (if (or (equal? url a) (starts? url (str a "/"))) (string-length a) -1)))
                              (else -1))))
                (if (and (>= n 0) (>= n size)) (loop (cdr l) (cdar l) n) (loop (cdr l) best size))))))))
(def contexts (make-hash-table))   ; one for each set of files
(def (tls-context url)
  (if (starts? url "http://") (insecure-client-ssl-context)   ; not used then; the default one reads the system's whole list of authorities, 7 ms
      (or (own-context url) (default-client-ssl-context))))
(def (git-uses-ours!) (git/current-ssl-context own-context))   ; for cloning, fetching and pushing
(def (own-context url)   ; or #f
  (if (starts? url "http://") #f
  (let* ((cert (http-setting "sslcert" "GIT_SSL_CERT" url)) (key (http-setting "sslkey" "GIT_SSL_KEY" url)) (ca (http-setting "sslcainfo" "GIT_SSL_CAINFO" url)) (id (list cert key ca)))
    (cond ((and (blank? cert) (blank? ca)) #f)
          ((hash-get contexts id))
          (else
           (let* ((c (make-client-ssl-context)) (r (%tls-files c cert key ca)))
             (unless (= r 0) (fail! (str "cannot use " (case r ((1) (str "the certificate " cert)) ((2) (str "the key " (if (blank? key) cert key))) (else (str "the authorities in " ca))) " that git's settings name")))
             (hash-put! contexts id c) c))))))
