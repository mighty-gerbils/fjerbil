;;; date.ss: the dates Forgejo sends, and how ICU writes them in the three languages.
(import ./text)
(export #t)

;; offset: minutes east of UTC; nanos as sent
(defstruct DT (year month day hour minute second nanos offset))

(def (parse-date s)   ; RFC 3339
  (def (num a b) (string->number (substring s a b)))
  (let* ((n (string-length s)) (end (let loop ((i 19)) (if (and (< i n) (or (char-numeric? (string-ref s i)) (char=? (string-ref s i) #\.))) (loop (+ i 1)) i)))
         (frac (if (> end 20) (substring s 20 end) ""))
         (nanos (if (blank? frac) 0 (string->number (upto (string-append frac "000000000") 9))))
         (z (from s end))
         (offset (if (member z '("Z" "z")) 0 (* (if (char=? (string-ref z 0) #\-) -1 1) (+ (* 60 (string->number (substring z 1 3))) (string->number (substring z 4 6)))))))
    (make-DT (num 0 4) (num 5 7) (num 8 10) (num 11 13) (num 14 16) (num 17 19) nanos offset)))
(def (p2 n) (if (< n 10) (str "0" n) (number->string n)))
(def (p4 n) (string-append (make-string (max 0 (- 4 (string-length (number->string n)))) #\0) (number->string n)))

;; days since 1970-01-01, and back
(def (days y m d)
  (let* ((y (if (<= m 2) (- y 1) y)) (era (quotient (if (>= y 0) y (- y 399)) 400)) (yoe (- y (* era 400)))
         (doy (+ (quotient (+ (* 153 (+ m (if (> m 2) -3 9))) 2) 5) (- d 1))) (doe (+ (* yoe 365) (quotient yoe 4) (- (quotient yoe 100)) doy)))
    (+ (* era 146097) doe -719468)))
(def (epoch d) (- (+ (* 86400 (days (DT-year d) (DT-month d) (DT-day d))) (* 3600 (DT-hour d)) (* 60 (DT-minute d)) (DT-second d)) (* 60 (DT-offset d))))
(def (weekday d) (modulo (+ 4 (days (DT-year d) (DT-month d) (DT-day d))) 7))   ; 0 is Sunday

(def +en+ '#("January" "February" "March" "April" "May" "June" "July" "August" "September" "October" "November" "December"))
(def +de+ '#("Januar" "Februar" "März" "April" "Mai" "Juni" "Juli" "August" "September" "Oktober" "November" "Dezember"))
(def (month-en d) (vector-ref +en+ (- (DT-month d) 1)))
(def (weekday-en d) (vector-ref '#("Sunday" "Monday" "Tuesday" "Wednesday" "Thursday" "Friday" "Saturday") (weekday d)))
(def (show-day d lang how)
  (let ((y (DT-year d)) (m (DT-month d)) (n (DT-day d)))
    (case lang
      ((de) (cond ((equal? how "long") (str n ". " (vector-ref +de+ (- m 1)) " " (number->string y))) ((equal? how "medium") (str (p2 n) "." (p2 m) "." y)) (else (str (p2 n) "." (p2 m) "." (p2 (modulo y 100))))))
      ((zh) (if (equal? how "short") (str y "/" m "/" n) (str y "年" m "月" n "日")))
      (else (cond ((equal? how "long") (str (month-en d) " " n ", " y)) ((equal? how "medium") (str (upto (month-en d) 3) " " n ", " y)) (else (str m "/" n "/" (p2 (modulo y 100)))))))))
(def (zone o) (let (a (abs o)) (str "GMT" (if (< o 0) "-" "+") (quotient a 60) (if (= 0 (modulo a 60)) "" (str ":" (p2 (modulo a 60)))))))
(def (show-time d lang how)
  (let ((h (DT-hour d)) (rest (str ":" (p2 (DT-minute d)) (if (equal? how "short") "" (str ":" (p2 (DT-second d)))))))
    (str (if (and (eq? lang 'zh) (equal? how "long")) (str (zone (DT-offset d)) " ") "")
         (if (eq? lang 'en) (str (let (x (modulo h 12)) (if (= x 0) 12 x)) rest "\x202f;" (if (< h 12) "AM" "PM")) (str (p2 h) rest))
         (if (and (equal? how "long") (not (eq? lang 'zh))) (str " " (zone (DT-offset d))) ""))))
(def (show-date d lang date-style time-style)
  (cond ((not time-style) (show-day d lang date-style))
        ((not date-style) (show-time d lang time-style))
        (else (str (show-day d lang date-style)
                   (cond ((eq? lang 'zh) " ") ((equal? date-style "long") (if (eq? lang 'de) " um " " at ")) (else ", "))
                   (show-time d lang time-style)))))
