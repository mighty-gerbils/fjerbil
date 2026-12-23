;;; fail.ss: errors meant for the user, written like eyre does.
(import ./text ./ftl)
(export #t)
(defstruct Fail (message causes kind))   ; kind: what the API said (not-found …), or #f
(def (fail! message . causes) (raise (make-Fail message causes #f)))
(def (bail id . args) (raise (make-Fail (ftl* (string-append "msg-" id) args) [] #f)))
(def (wrap message e) (raise (if (Fail? e) (make-Fail message (cons (Fail-message e) (Fail-causes e)) #f) e)))
(def (need v message) (or v (fail! message)))
;; runs the thunk; an error the user should see goes to handle
(def (rescue handle thunk) (with-catch (lambda (e) (if (Fail? e) (handle e) (raise e))) thunk))
(def (not-found? e) (and (Fail? e) (eq? (Fail-kind e) 'not-found)))
(def (indent-lines s n) (replace-all s "\n" (string-append "\n" (spaces n))))
(def (fail->string e)
  (let (c (Fail-causes e))
    (str "Error: " (Fail-message e)
         (cond ((null? c) "") ((null? (cdr c)) (str "\n\nCaused by:\n    " (indent-lines (car c) 4)))
               (else (str "\n\nCaused by:" (let loop ((l c) (i 0)) (if (null? l) "" (str "\n" (if (< i 10) "   " "  ") i ": " (indent-lines (car l) 7) (loop (cdr l) (+ i 1)))))))) "\n")))
