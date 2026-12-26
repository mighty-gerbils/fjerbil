;;; tls.ss: certificates of our own, and authorities, for servers that want them: git's settings http.sslCert, sslKey and sslCAInfo, also for one address.
(import :std/net/ssl (prefix-in :clan/git git/) ./text ./fail ./url ./git ./settings)
(export tls-context git-uses-ours!)
(extern %tls-files %no-tls %trust)
(begin-foreign
  (namespace ("fjerbil/src/tls#" %tls-files %no-tls %trust))
  (c-declare "#include <openssl/ssl.h>\n#include <openssl/err.h>\nstatic int fj_tls(SSL_CTX*c,char*cert,char*key,char*ca){int r=0; if(*cert&&SSL_CTX_use_certificate_chain_file(c,cert)!=1) r=1; else if(*cert&&SSL_CTX_use_PrivateKey_file(c,*key?key:cert,SSL_FILETYPE_PEM)!=1) r=2; else if(*ca&&SSL_CTX_load_verify_locations(c,ca,0)!=1) r=3; ERR_clear_error(); return r;}\n")
  ;; the system's authorities, 150 certificates in one file: OpenSSL makes all of them at once, 7 ms. This makes those that a server's certificate asks for: the names are enough to find them.
  ;; What isn't a plain list of certificates OpenSSL reads itself
  (c-declare #<<END-C
#include <openssl/pem.h>
#include <openssl/x509v3.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static struct fj_ca { const unsigned char *der; long size; X509_NAME *name; } *fj_cas;
static int fj_count;
static char *fj_pem;
static X509_NAME *fj_subject(const unsigned char *p, long n) {
  const unsigned char *end = p + n;
  long len; int tag, class, i;
  for (i = 0; i < 2; i++) if (ASN1_get_object(&p, &len, &tag, &class, end - p) & 0x80) return 0;   /* the certificate, what is signed in it */
  for (i = 0; i < 5;) {   /* serial number, algorithm, issuer, validity; a version may be before them */
    const unsigned char *start = p;
    if (i == 4) return d2i_X509_NAME(0, &start, end - start);
    if (ASN1_get_object(&p, &len, &tag, &class, end - p) & 0x80) return 0;
    if (class == V_ASN1_UNIVERSAL) i++;
    p += len;
  }
  return 0;
}
static void fj_names(void) {
  static const char begin[] = "-----BEGIN CERTIFICATE-----";
  char *p, *end; int room = 0;
  unsigned char *der = malloc(strlen(fj_pem));
  if (!der) return;
  for (p = fj_pem; (p = strstr(p, begin)) && (end = strstr(p, "-----END")); p = end) {
    EVP_ENCODE_CTX *c = EVP_ENCODE_CTX_new();
    int n = 0, last = 0;
    p += sizeof begin - 1;
    EVP_DecodeInit(c);
    if (EVP_DecodeUpdate(c, der, &n, (unsigned char *)p, end - p) >= 0 && EVP_DecodeFinal(c, der + n, &last) >= 0) {
      if (fj_count == room) fj_cas = realloc(fj_cas, (room = room * 2 + 200) * sizeof *fj_cas);
      fj_cas[fj_count].der = der; fj_cas[fj_count].size = n + last;
      if ((fj_cas[fj_count].name = fj_subject(der, n + last))) { fj_count++; der += n + last; }
    }
    EVP_ENCODE_CTX_free(c);
  }
  fj_pem = 0;
}
static int fj_by_subject(X509_LOOKUP *l, X509_LOOKUP_TYPE type, const X509_NAME *name, X509_OBJECT *found) {
  int i, r = 0;
  if (type != X509_LU_X509) return 0;
  if (fj_pem) fj_names();
  for (i = 0; i < fj_count; i++) if (!X509_NAME_cmp(name, fj_cas[i].name)) {
    const unsigned char *p = fj_cas[i].der;
    X509 *x = d2i_X509(0, &p, fj_cas[i].size);
    if (!x) continue;
    X509_STORE_add_cert(X509_LOOKUP_get_store(l), x);
    if (!r) r = X509_OBJECT_set1_X509(found, x);
    X509_free(x);
  }
  ERR_clear_error();
  return r;
}
static void fj_trust(SSL_CTX *c, char *file) {
  X509_STORE *s = SSL_CTX_get_cert_store(c);
  X509_LOOKUP_METHOD *m = X509_LOOKUP_meth_new("fjerb");
  FILE *f = fopen(file, "rb");
  char *p; long n; int plain = 1;
  if (!f) return;
  fseek(f, 0, SEEK_END); n = ftell(f); rewind(f);
  fj_pem = p = n > 0 ? malloc(n + 1) : 0;
  if (p) { p[fread(p, 1, n, f)] = 0; while (plain && (p = strstr(p, "-----BEGIN "))) plain = !strncmp(p += 11, "CERTIFICATE-----", 16); }
  fclose(f);
  if (fj_pem && plain && m) { X509_LOOKUP_meth_set_get_by_subject(m, fj_by_subject); X509_STORE_add_lookup(s, m); }
  else { fj_pem = 0; X509_STORE_load_file(s, file); ERR_clear_error(); }
}
END-C
)
  (define %trust (c-lambda (scheme-object UTF-8-string) void "fj_trust(___CAST(SSL_CTX*,___FOREIGN_PTR_FIELD(___arg1)),___arg2);"))
  (define %no-tls (c-lambda () (pointer void SSL_CTX*) "___return((void*)1);"))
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
(def usual-context (delay (let (f (getenv "SSL_CERT_FILE" #f))   ; as Gerbil's default one, which would read the file at once
  (if (not f) (default-client-ssl-context)
      (let (c (begin (setenv "SSL_CERT_FILE" "/dev/null") (make-client-ssl-context))) (setenv "SSL_CERT_FILE" f) (%trust c f) c)))))
(def no-context (%no-tls))   ; for http: nobody looks at it, and OpenSSL needn't start
(def (tls-context url)
  (if (starts? url "http://") no-context
      (or (own-context url) (force usual-context))))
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
