;;; style.ss: colours and special characters; none unless stdout is a terminal.
(import ./sys)
(export #t)

(def fancy? out-tty?)
(def (set-fancy! on?) (set! fancy? (and on? out-tty?)))

(def +ansi+
  '((red . "31") (bright-red . "91") (green . "32") (bright-green . "92") (blue . "34") (bright-blue . "94")
    (cyan . "36") (bright-cyan . "96") (yellow . "33") (bright-yellow . "93") (magenta . "35") (bright-magenta . "95")
    (black . "30") (dark-grey . "90") (dark-gray . "90") (light-grey . "37") (light-gray . "37") (white . "97")
    (no_fg . "39") (reset . "0") (dark-grey-bg . "100") (dark-gray-bg . "100")
    (italic . "3") (bold . "1") (strike . "9") (no-italic-bold . "23") (no-strike . "29")))

;; the escape for a style, "" when plain, #f when there is no such style
(def (style name)
  (cond ((eq? name 'no_bg) (if fancy? "\x1b;[49" ""))   ; without its m, as in fj
        ((assq name +ansi+) => (lambda (p) (cond (fancy? (string-append "\x1b;[" (cdr p) "m"))
                                            ((memq name '(strike no-strike)) "~~") (else ""))))
        (else #f)))
(def (styled . xs) (apply string-append (map (lambda (x) (if (symbol? x) (style x) x)) xs)))
(def (dash) (if fancy? "—" "-"))
(def (bullet) (if fancy? "•" "-"))
(def (body-prefix) (if fancy? "▌" ">"))
(def (rule-char) (if fancy? "─" "-"))
(def (max-line-length) (min 80 (- (or (columns) 80) 2)))
