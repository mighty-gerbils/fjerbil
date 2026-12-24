;;; -*- Gerbil -*-
;;; © Gerbil contributors
;;; errors of :std/git
(import :std/error)
(export GitError
        GitError?
        git-error?
        raise-git-error
        git-error-reason)

(deferror-class GitError () git-error?)
(defraise/context (raise-git-error where message irritants ...)
  (GitError message irritants: [irritants ...]))

;; What went wrong, for a person, without where it was raised.
(def (git-error-reason e)
  => :string
  (cond
   ((GitError? e)
    (apply string-append
      (error-message e)
      (map (lambda (x) (string-append " " (if (string? x) x (object->string x))))
           (cdr (error-irritants e)))))        ; the first one is where it was raised
   (else
    (call-with-output-string "" (cut display-exception e <>)))))
