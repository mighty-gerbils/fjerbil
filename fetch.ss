(import :std/net/http/client :std/encoding/json)
(export main)
;; prints the name in a JSON answer over https; without an address it only starts
(def options (JSONReadOptions key-as-symbol: #t object-as-hash: #t))
(def (main . args)
  (unless (null? args)
    (let* ((r (http-get (car args))) (answer (string->json (utf8->string (Request-content r)) options)))
      (Request-close r)
      (displayln (hash-get answer 'full_name)))))
