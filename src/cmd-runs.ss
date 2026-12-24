;;; cmd-runs.ss: fjerb actions runs … and artifacts …: what Actions did. The rest of `actions` is in cmd-small.ss.
;;; A run is named by its number in the repository (index_in_repo), as on the web page; the API wants its id.
(import ./sys ./text ./ftl ./style ./fail ./types ./url ./git ./date ./json ./api ./repo-info ./ui ./cmd-small)
(export run-all-actions)

(def (run-all-actions cmd)
  (def (r) (open-repo (opt "repo") (opt "remote")))
  (case cmd
    ((runs-list) (list-runs (r))) ((runs-view) (view (r))) ((runs-logs) (logs (r))) ((runs-rerun) (rerun (r)))
    ((runs-cancel) (let* ((r (r)) (x (the-run r)) (n (number x)))
                     (if (finished? x) (say "runs-already_finished" 'number n) (begin (ask r 'cancel_action_run (id-of x)) (say "runs-cancelled" 'number n)))))
    ((runs-delete) (let* ((r (r)) (x (the-run r))) (ask r 'delete_action_run (id-of x)) (say "runs-deleted" 'number (number x))))
    ((runs-browse) (let (r (r)) (browse (norm (need (@ (the-run r) 'html_url) "run does not have html_url")))))
    ((artifacts-list) (list-artifacts (r))) ((artifacts-download) (download (r)))
    ((artifacts-delete) (let* ((r (r)) (a (the-artifact r))) (ask r 'delete_action_artifact (id-of a)) (say "artifacts-deleted" 'name (@s a 'name))))
    ((dispatch) (if (opt "wait") (dispatch-and-wait (r)) (run-actions cmd)))
    (else (run-actions cmd))))
(def (dispatch-and-wait r)
  (let* ((name (opt "name")) (inputs (opt-many "inputs")) (h (make-hash-table)) (_ (for-each (lambda (p) (hash-put! h (string->symbol (car p)) (cdr p))) inputs))
         (x (or (ask r 'dispatch_workflow name body: (obj 'inputs h 'ref (opt "ref") 'return_run_info #t)) (bail "runs-not_told"))))
    (say-err "actions-dispatch-success" 'name name 'ref (opt "ref") 'n_inputs (hash-length h))
    (show-run r (fresh r x) #t)))
(def (id-of x) (need (@ x 'id) "answer does not have id"))
(def (number x) (number->string (@n x 'index_in_repo)))   ; a text: Fluent would write 1,234
(def (finished? x) (not (member (@s x 'status) '("waiting" "running" "blocked"))))
(def (good? x) (and (member (@s x 'status) '("success" "skipped")) #t))

;; ---- which run
(def (newest r query) (let (l (@l (ask r 'list_action_runs query: query limit: 1) 'workflow_runs)) (and (pair? l) (car l))))
(def (the-run r)
  (let (n (opt "run"))
    (if n (or (newest r `(("run_number" . ,n))) (bail "runs-no_run" 'number (number->string n)))
        (let (b (branch-here)) (or (newest r (if b `(("ref" . ,(str "refs/heads/" b))) [])) (if b (bail "runs-none_on_branch" 'branch b) (bail "runs-none")))))))
(def (branch-here)   ; as the server calls it; #f with --repo, or outside a clone
  (let* ((g (and (not (opt "repo")) (discover))) (b (and g (branch-name (head g)))) (far (and b (config-get (read-config g) (str "branch." b ".merge"))))) (or (and far (branch-name far)) b)))
(def (fresh r x) (ask r 'get_action_run (id-of x)))
(def (jobs-of r x) (or (ask r 'list_action_run_jobs (id-of x)) []))
(def (the-job jobs name)
  (or (pick (lambda (j) (equal? (@s j 'name) name)) jobs) (pick (lambda (j) (equal? (number->string (@n j 'id)) name)) jobs)
      (bail "runs-no_job" 'job name 'jobs (join (map (lambda (j) (@s j 'name)) jobs) ", "))))

;; ---- list, view
(def page-size 20)
(def (list-runs r)
  (let* ((b (opt "branch")) (page (opt "page"))
         (x (ask r 'list_action_runs page: page limit: page-size
                 query: `(("status" . ,(opt "status")) ("ref" . ,(and b (if (starts? b "refs/") b (str "refs/heads/" b)))) ("workflow_id" . ,(opt "workflow")) ("event" . ,(opt "event")) ("head_sha" . ,(opt "commit")))))
         (l (give (@l x 'workflow_runs))))
    (if (null? l) (say-err "runs-none")
        (begin (for-each (lambda (x) (outln (headline x) " (" (@s x 'workflow_id) ", " (@s x 'event) ", " (origin-of x) ")" (time-taken x))) l)
               (say-err "runs-page_number" 'page page 'total (quotient (+ (@n x 'total_count) page-size -1) page-size))))))
(def (headline x) (str "#" (style 'bold) (number x) (style 'reset) " " (status-mark (@s x 'status)) " " (style 'yellow) (one-line (@s x 'title)) (style 'reset)))
(def (one-line s) (let-values (((a _) (cut s #\newline))) a))
(def (origin-of x) (let (sha (@s x 'commit_sha)) (str (@s x 'prettyref) " " (style 'bright-blue) (upto sha (min 10 (string-length sha))) (style 'reset))))
(def (at x k) (let* ((s (@ x k)) (d (and s (parse-date s)))) (and d (> (epoch d) 0) d)))   ; #f: it hasn't happened
(def (time-taken x)
  (let ((a (at x 'started)) (b (at x 'stopped))) (if (and a b (>= (epoch b) (epoch a))) (str " " (style 'bright-green) (let (n (- (epoch b) (epoch a))) (if (= n 0) "0s" (rust-duration n))) (style 'reset)) "")))

(def (view r) (show-run r (the-run r) (opt "wait")))
(def (show-run r x wait?)
  (let* ((x (if wait? (wait-for r x) x)) (failed? (and wait? (not (good? x)))) (all? (or json-port (opt "steps")))
         (jobs (map-in-order (lambda (j) (if (or all? (member (@s j 'status) '("failure" "running"))) (with-steps r j) j)) (jobs-of r x))))
    (when json-port (hash-put! x 'jobs jobs) (give x (if failed? 1 0)))
    (outln (headline x) (time-taken x))
    (outln (@s x 'workflow_id) ", " (@s x 'event) ", " (origin-of x) (let (u (@ x 'trigger_user 'login)) (if u (str ", " (T "runs-by" 'user u)) "")))
    (let (d (at x 'started)) (when d (say "runs-started" 'at d)))
    (when (@ x 'need_approval) (say "runs-needs_approval"))
    (newline)
    (for-each (lambda (j)
                (outln (status-mark (@s j 'status)) " " (style 'bold) (@s j 'name) (style 'reset))
                (for-each (lambda (s) (outln "    " (status-mark (@s s 'status)) " " (one-line (@s s 'name)) (time-taken s))) (@l j 'steps)))
              jobs)
    (when failed? (force-output) (exit 1))))
(def (with-steps r j)   ; before version 17 a Forgejo doesn't tell them
  (rescue (lambda (e) (if (not-found? e) j (raise e))) (lambda () (ask r 'get_action_job (id-of j)))))
(def (wait-for r x)   ; until it's finished
  (let loop ((x x) (pause 2.0) (dots? #f))
    (if (finished? x) (begin (when dots? (err "\n")) x)
        (begin (err ".") (thread-sleep! pause) (loop (fresh r x) (min 10.0 (* 1.3 pause)) #t)))))

;; ---- logs. They go out as bytes, without the time that Forgejo puts before each line
(def (logs r)
  (let* ((x (the-run r)) (all (jobs-of r x)) (name (opt "job")) (jobs (cond (name (list (the-job all name))) ((opt "failed") (keep (lambda (j) (equal? (@s j 'status) "failure")) all)) (else all))) (titles? (and (pair? jobs) (pair? (cdr jobs)))))
    (when (null? jobs) (say-err (if (opt "failed") "runs-none_failed" "runs-none")))
    (for-each (lambda (j)
                (when titles? (outln (style 'bold) "== " (@s j 'name) (style 'reset)))
                (if (opt "follow") (follow r x j)
                    (let-values (((there? body) (log-from r j 0))) (if there? (write-stdout (lines-of body)) (say-err "runs-no_log" 'job (@s j 'name))))))
              jobs)
    (when (opt "follow")
      (let (end (if name (job-now r x (car jobs)) (wait-quietly r x))) (unless (good? end) (force-output) (exit 1))))))
(def (job-now r x j) (or (pick (lambda (k) (equal? (@ k 'id) (@ j 'id))) (jobs-of r x)) j))
(def (wait-quietly r x) (let (x (fresh r x)) (if (finished? x) x (begin (thread-sleep! 1.0) (wait-quietly r x)))))
(def (follow r x j)
  (let loop ((done 0) (failures 0))
    (let*-values (((over?) (finished? (job-now r x j)))   ; asked first: what comes after it is the end of the log
                  ((there? new) (log-from r j done (< failures 10))) ((n) (if over? (u8vector-length new) (last-line-end new))))
      (when (> n 0) (write-stdout (lines-of (subu8vector new 0 n))))
      (unless over? (thread-sleep! (if (> n 0) 0.7 1.5)) (loop (+ done n) (if (eq? there? 'failed) (+ failures 1) 0)))
      (when (and over? (eq? there? 'failed)) (thread-sleep! 1.0) (loop done (+ failures 1))))))
(def (last-line-end b) (let loop ((i (u8vector-length b))) (cond ((= i 0) 0) ((= 10 (u8vector-ref b (- i 1))) i) (else (loop (- i 1))))))
;; two values: is there a log, and its bytes from start on. Just after a job's start Forgejo fails with a 500: patient? makes that 'failed and no bytes
(def (log-from r j start (patient? #f))
  (let*-values (((api) (Repo-api r)) ((url) (str (base-of (Api-url api)) "/api/v1/repos/" (url-encode (Repo-owner r)) "/" (url-encode (Repo-name r)) "/actions/jobs/" (id-of j) "/logs"))
                ((status headers body) (request api "GET" url #f '#u8() headers: (if (> start 0) `(("Range" . ,(str "bytes=" start "-"))) []))))
    (case status
      ((206) (values #t body)) ((416) (values #t '#u8())) ((404) (values #f '#u8()))
      ((200) (values #t (if (< start (u8vector-length body)) (subu8vector body start (u8vector-length body)) '#u8())))
      (else (if (and patient? (>= status 500)) (values 'failed '#u8()) (fail! (str "unexpected status code " status " " (reason status))))))))
(def (lines-of b)   ; what is shown of them
  (if (opt "time") b
      (let ((n (u8vector-length b)) (o (open-output-u8vector)))
        (let loop ((i 0))
          (if (>= i n) (get-output-u8vector o)
              (let* ((end (let find ((k i)) (cond ((>= k n) n) ((= 10 (u8vector-ref b k)) (+ k 1)) (else (find (+ k 1)))))))
                (write-subu8vector b (+ i (time-length b i end)) end o) (loop end)))))))
(def (time-length b i end)   ; of "2026-12-24T05:14:13.0047441Z ", or 0
  (def (is? k c) (and (< (+ i k) end) (= (char->integer c) (u8vector-ref b (+ i k)))))
  (if (not (and (is? 4 #\-) (is? 7 #\-) (is? 10 #\T) (is? 13 #\:))) 0
      (let find ((k 19)) (cond ((> k 40) 0) ((and (is? k #\Z) (is? (+ k 1) #\space)) (+ k 2)) (else (find (+ k 1)))))))

;; ---- again
(def (rerun r)
  (let* ((x (the-run r)) (name (opt "job")) (j (and name (the-job (jobs-of r x) name))))
    (rescue (lambda (e) (if (not-found? e) (bail "runs-rerun_unknown") (raise e)))   ; the run is there, so it's the request that isn't known
      (lambda () (if j (ask r 'rerun_action_job (id-of j)) (ask r 'rerun_action_run (id-of x)))))
    (if j (say "runs-rerun_job" 'job (@s j 'name) 'number (number x)) (say "runs-rerun" 'number (number x)))))

;; ---- artifacts
(def (artifacts r query page)
  (let (x (and (opt "run") (the-run r)))
    (or (if x (ask r 'list_action_run_artifacts (id-of x) query: query page: page limit: 50) (ask r 'list_action_artifacts query: query page: page limit: 50)) [])))
(def (list-artifacts r)
  (let (l (give (artifacts r [] (opt "page"))))
    (if (null? l) (say-err "artifacts-none")
        (for-each (lambda (a) (outln (bullet) " " (style 'bold) (@s a 'name) (style 'reset) " " (size (@n a 'size_in_bytes)) (if (@ a 'expired) (str " (" (T "artifacts-expired") ")") ""))) l))))
(def (size n) (let loop ((n n) (units '("B" "KiB" "MiB" "GiB"))) (if (or (< n 1024) (null? (cdr units))) (str (one-decimal n) " " (car units)) (loop (/ n 1024) (cdr units)))))
(def (one-decimal n) (let* ((t (inexact->exact (round (* 10 n)))) (d (modulo t 10))) (str (quotient t 10) (if (= d 0) "" (str "." d)))))
(def (the-artifact r)
  (let* ((name (opt "name")) (l (keep (lambda (a) (equal? (@s a 'name) name)) (artifacts r `(("name" . ,name)) 1))))
    (if (null? l) (bail "artifacts-no_such" 'name name) (car (list-sort (lambda (a b) (> (@n a 'id) (@n b 'id))) l)))))
(def (download r)
  (let* ((a (the-artifact r)) (name (opt "name")) (f (or (opt "output") (if (or (index-of name "/") (index-of name "\\") (starts? name ".")) (bail "artifacts-name") (str name ".zip")))))
    (when (@ a 'expired) (bail "artifacts-is_expired" 'name name))
    (when (file-exists? f) (fail! (str f " exists already")))
    (let (data (ask r 'download_action_artifact (id-of a)))
      (with-catch (lambda (e) (fail! (str "cannot write " f))) (lambda () (call-with-output-file (list path: f create: #t) (lambda (p) (write-u8vector data p))))))
    (say "artifacts-downloaded" 'name name 'file f)))
