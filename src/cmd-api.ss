;;; cmd-api.ss: fjerb api PATH: any request to Forgejo's API, for what has no command. The answer goes out as it came.
(import ./sys ./text ./fail ./types ./url ./json ./api ./keys ./repo-info ./ui)
(export run-api)

(def +base+ "/api/v1")
(def (run-api _)
  (let* ((fields (opt-many "field")) (json-fields (map (lambda (p) (cons (car p) (read-json (car p) (cdr p)))) (opt-many "json_field"))) (input (opt "input")) (all? (opt "all"))
         (fields? (or (pair? fields) (pair? json-fields)))
         (method (let (m (opt "method")) (cond (m (check-method (string-upcase m))) ((and (not all?) (or fields? input)) "POST") (else "GET"))))
         (asks? (member method '("GET" "HEAD"))))
    (when (and all? (not (equal? method "GET"))) (fail! "--all is only for GET"))
    (let*-values (((api url) (address (opt "path")))
                  ((url) (if (and asks? fields?) (add-query url (append fields (opt-many "json_field"))) url))
                  ((body) (cond (input (if (equal? input "-") (read-stdin #f) (read-bytes input)))
                                ((and fields? (not asks?)) (string->utf8 (to-json (object (append fields json-fields))))) (else '#u8()))))
      (if all? (everything api url)
          (let-values (((status headers body) (request api method url (and (or input (> (u8vector-length body) 0)) "application/json") body)))
            (when (opt "include") (show-headers status headers))
            (show body)
            (check status body))))))
(def (check-method m) (if (and (not (blank? m)) (andmap (lambda (c) (char<=? #\A c #\Z)) (string->list m))) m (fail! (str "not a method: " m))))
(def (read-json key text) (with-catch (lambda (e) (fail! (str "the value of " key " isn't JSON: " text))) (lambda () (parse-json text))))
(def (object pairs) (let (h (make-hash-table)) (for-each (lambda (p) (hash-put! h (string->symbol (car p)) (cdr p))) pairs) h))

;; ---- where to: two values, who asks and the address. PATH can be a whole address; {owner} and {repo} are those of the repository
(def (address path)
  (let (u (and (or (starts? path "http://") (starts? path "https://")) (or (parse-url path) (fail! (str "bad address: " path)))))
    (if u
      (let ((host (opt "host")) (at (with-path u (let (i (index-of (Url-path u) (str +base+ "/"))) (if (and i (> i 0)) (upto (Url-path u) i) "/")))))
        (when (and host (not (equal? (host-name (host->url host)) (host-name at)))) (fail! (str path " is not on " host)))
        (unless (index-of (Url-path u) (str +base+ "/")) (fail! (str "not an address of the API: " path)))
        (values (api-for keys at) (str (origin u) (Url-path u) (clean (Url-rest u)))))
      (let* ((i (get-current (opt "repo") (opt "remote"))) (part (lambda (v) (url-encode (or v (name-needed)))))
             (put (lambda (path mark v) (if (index-of path mark) (replace-all path mark (part v)) path)))
             (path (put (put path "{owner}" (Info-owner i)) "{repo}" (Info-name i)))
             (path (if (starts? path "/") path (str "/" path))) (path (if (starts? path (str +base+ "/")) (from path (string-length +base+)) path)) (j (first-of path '(#\? #\#))))
        (values (api-for keys (Info-url i)) (str (base-of (Info-url i)) +base+ (path-encode (upto path j)) (clean (from path j))))))))
(def (clean rest)   ; ?query, without #fragment
  (percent (upto rest (first-of rest '(#\#))) (lambda (c) (and (char<? #\space c #\delete) (not (memv c '(#\" #\< #\>)))))))
(def (add-query url pairs) (str url (if (index-of url "?") "&" "?") (query-string pairs)))
(def (query-of url) (let (i (index-of url "?")) (if i (map (lambda (p) (let-values (((k _) (cut p #\=))) k)) (split (from url (+ i 1)) #\&)) [])))

;; ---- what came back
(def (show body)   ; easy to read on a terminal, otherwise to the byte
  (let (j (and out-tty? (> (u8vector-length body) 0) (with-catch (lambda (e) #f) (lambda () (box (parse-json (utf8->string body)))))))
    (if j (outln (pretty (unbox j))) (write-stdout body))))
(def (show-headers status headers)
  (outln "HTTP/1.1 " status " " (reason status)) (for-each (lambda (h) (outln (car h) ": " (cdr h))) headers) (newline))
(def (check status body)
  (when (>= status 400)
    (let (m (with-catch (lambda (e) #f) (lambda () (@ (parse-json (utf8->string body)) 'message))))
      (fail! (str status " " (reason status) (if (and (string? m) (not (blank? m))) (str ": " (without-passwords m)) ""))))))

;; ---- --all: page after page, as one answer. A page is a list, or an object with one list in it
(def (everything api url)
  (when (member "page" (query-of url)) (fail! "--all takes every page: leave out page="))
  (let (url (if (member "limit" (query-of url)) url (add-query url '(("limit" . 50)))))
    (let loop ((page 1) (before #f) (seen 0) (acc []) (first #f) (key #f))
      (let*-values (((status headers body) (request api "GET" (add-query url (list (cons "page" page))) #f '#u8())) ((_) (when (>= status 400) (check status body)))
                    ((j) (with-catch (lambda (e) (fail! "--all needs an answer in JSON")) (lambda () (parse-json (utf8->string body))))) ((key) (if first key (list-key j)))
                    ((l) (if key (or (@ j key) []) j)) ((seen) (+ seen (if (list? l) (length l) 0))) ((total) (let (t (header headers "x-total-count")) (and t (string->number (trim t))))) ((first) (or first j)))
        ;; the end: nothing, all there is, or the same page again
        (def (done acc) (let (l (apply append (reverse acc))) (when key (hash-put! first key l)) (outln (pretty (if key first l)))))
        (cond ((not (list? l)) (outln (pretty j)))   ; no list, but a count: there are none
              ((or (null? l) (equal? body before)) (done acc)) ((and total (>= seen total)) (done (cons l acc)))
              (else (loop (+ page 1) body seen (cons l acc) first key)))))))
(def (list-key j)   ; #f: it's a list itself
  (if (or (null? j) (pair? j)) #f
      (let (l (if (hash-table? j) (keep (lambda (p) (or (null? (cdr p)) (pair? (cdr p)))) (hash->list j)) []))
        (if (and (pair? l) (null? (cdr l))) (caar l) (if (and (null? l) (hash-table? j) (hash-get j 'total_count)) #f (fail! "--all is for lists, and this isn't one"))))))
