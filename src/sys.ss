;;; sys.ss: what needs C: is this a terminal, how wide is it, die quietly when the reader of a pipe goes away.
(export #t)
(extern %tty? %columns %on-sigpipe! %chmod %mkfile %lock %close %umask %getc %put %echo %find-entry)
(begin-foreign
  (namespace ("fjerbil/src/sys#" %tty? %columns %on-sigpipe! %chmod %mkfile %lock %close %umask %getc %put %echo %find-entry))
  (define-macro (define-c-lambda id args ret name) `(define ,id (c-lambda ,args ,ret ,name)))
  (c-declare "#include <unistd.h>\n#include <signal.h>\n#include <fcntl.h>\n#include <sys/ioctl.h>\n#include <sys/stat.h>\n#include <errno.h>\n#include <poll.h>\n#include <termios.h>\n#include <sys/file.h>\nstatic int fj_lock(char*p){int f=open(p,O_CREAT|O_RDWR|O_CLOEXEC,0600); if(f<0) return -1; while(flock(f,LOCK_EX)) if(errno!=EINTR){close(f); return -1;} return f;}\nstatic int fj_getc(void){unsigned char c; int n; for(;;){n=read(0,&c,1); if(n==1) return c; if(n==0) return -1; if(errno==EINTR) continue; if(errno==EAGAIN){struct pollfd p={0,POLLIN,0}; poll(&p,1,-1); continue;} return -1;}}\nstatic int fj_put(int f,unsigned char*p,int n){int k; while(n>0){k=write(f,p,n); if(k>=0){p+=k; n-=k; continue;} if(errno==EINTR) continue; if(errno==EAGAIN){struct pollfd q={f,POLLOUT,0}; poll(&q,1,-1); continue;} return -1;} return 0;}\nstatic int fj_cols(void){struct winsize w; int i; for(i=1;i>=0;i--) if(ioctl(i?1:2,TIOCGWINSZ,&w)==0&&w.ws_col>0) return w.ws_col; if(ioctl(0,TIOCGWINSZ,&w)==0) return w.ws_col; return 0;}\nstatic struct termios fj_was;\nstatic void fj_cancel(int s){tcsetattr(0,TCSANOW,&fj_was); signal(s,SIG_DFL); raise(s);}\nstatic int fj_echo(int on){struct termios t; int r; if(on){r=tcsetattr(0,TCSANOW,&fj_was); signal(SIGINT,SIG_DFL); return r;} if(tcgetattr(0,&fj_was)) return -1; t=fj_was; t.c_lflag&=~ECHO; signal(SIGINT,fj_cancel); return tcsetattr(0,TCSAFLUSH,&t);}\nstatic void fj_pipe(int s){struct pollfd p[2]={{1,POLLOUT,0},{2,POLLOUT,0}}; int e=errno; if(poll(p,2,0)>0&&((p[0].revents|p[1].revents)&(POLLERR|POLLHUP))){signal(SIGPIPE,SIG_DFL); raise(SIGPIPE);} errno=e;}\nstatic void fj_on_pipe(void){struct sigaction a; a.sa_handler=fj_pipe; sigemptyset(&a.sa_mask); a.sa_flags=SA_RESTART; sigaction(SIGPIPE,&a,0); signal(SIGINT,SIG_DFL);}\nstatic int fj_mk(char*p){int f=open(p,O_CREAT|O_EXCL|O_RDWR|O_CLOEXEC,0600); if(f<0) return -1; close(f); return 0;}\n")
  ;; Gambit's heap begins with 2 MB, and tidying it up reads every global of the program: 2 ms, twice before we have begun. 16 MB is enough for most commands
  (c-declare "#include <stdlib.h>\n#include <string.h>\nstatic int fj_ours; __attribute__((constructor)) static void fj_heap(void){fj_ours=!getenv(\"GAMBOPT\")&&!setenv(\"GAMBOPT\",\"m16M\",1);}\nstatic void fj_main(void){if(fj_ours) unsetenv(\"GAMBOPT\"); fj_on_pipe();}")
  ;; the texts are 126,000 characters: where the value of the entry s begins, at the start of a line, before spaces and =; or -1. In Scheme it was half of the time that help takes
  (c-declare "typedef ___CS_SELECT(___U8,___U16,___U32) fj_c;\nstatic int fj_entry(fj_c*t,int n,fj_c*s,int m){int i=0,j; for(;;){if(n-i>m&&t[i]==s[0]&&!memcmp(t+i,s,m*sizeof(fj_c))){for(j=i+m;j<n&&t[j]==' ';j++); if(j<n&&t[j]=='=') return j+1;} while(i<n&&t[i]!='\\n') i++; if(++i>=n) return -1;}}")
  (define-c-lambda %find-entry (scheme-object scheme-object) int "___return(fj_entry(___CAST(fj_c*,___BODY(___arg1)),___INT(___STRINGLENGTH(___arg1)),___CAST(fj_c*,___BODY(___arg2)),___INT(___STRINGLENGTH(___arg2))));")
  (define-c-lambda %tty? (int) bool "isatty")
  (define-c-lambda %columns () int "fj_cols")
  ;; a reader of our output that has gone ends us quietly; a server that hangs up is an error like others
  (define-c-lambda %on-sigpipe! () void "fj_main")   ; and Control-C ends us at once: Gambit would wait for what is read at a prompt
  (define-c-lambda %chmod (UTF-8-string int) int "chmod")
  (define-c-lambda %getc () int "fj_getc")
  (define-c-lambda %put (int scheme-object int) int "___return(fj_put(___arg1,___CAST(unsigned char*,___BODY(___arg2)),___arg3));")
  (define-c-lambda %umask (int) int "umask")
  (define-c-lambda %echo (int) int "fj_echo")
  (define-c-lambda %mkfile (UTF-8-string) int "fj_mk")
  (define-c-lambda %lock (UTF-8-string) int "fj_lock")
  (define-c-lambda %close (int) int "close"))

(def out-tty? (%tty? 1))
(def err-tty? (%tty? 2))
(def in-tty? (%tty? 0))
(def (columns) (let (n (%columns)) (and (> n 0) n)))
;; an empty file only its owner can read; fails when it exists
;; one of us at a time; when it cannot be locked, all the same
(def (locked path thunk) (let (f (%lock path)) (dynamic-wind void thunk (lambda () (unless (< f 0) (%close f))))))
(def (make-private-file! path) (unless (zero? (%mkfile path)) (error "cannot create file" path)))
;; standard input, read here: Gerbil's own port never sees the end of an empty pipe
(def (read-stdin line?)   ; bytes: a line without its end, or all of it
  (let loop ((acc [])) (let (c (%getc)) (if (or (< c 0) (and line? (= c 10))) (list->u8vector (reverse acc)) (loop (cons c acc))))))
(def (stdin-line) (utf8->string (read-stdin #t)))
;; a line that isn't shown while it's typed, after a question. Control-C ends the program, and the terminal is as it was.
;; The question is written once nothing is shown any more, and not through Gambit's port: that sets the terminal when it opens, and shows everything again
(def (secret-line question)
  (let* ((q (string->utf8 question)) (hidden? (and in-tty? (zero? (%echo 0)))))
    (%put 2 q (u8vector-length q))
    (if (not hidden?) (stdin-line)
        (let loop ((acc []))
          (let (c (%getc))
            (cond ((or (< c 0) (= c 10)) (%echo 1) (utf8->string (list->u8vector (reverse acc)))) (else (loop (cons c acc)))))))))
(def (stdin-all) (utf8->string (read-stdin #f)))

;; bytes to standard output, as they are
(def (write-stdout bytes) (force-output) (unless (zero? (%put 1 bytes (u8vector-length bytes))) (error "cannot write to standard output")))

;; the command line: Gambit takes it for Latin-1 unless LANG ends in .UTF-8. It's always UTF-8
(def (arguments argv)
  (let* ((l (or (getenv "LANG" #f) "")) (read? (ormap (lambda (e) (string-suffix? e l)) '(".UTF-8" ".UTF8" ".utf-8" ".utf8"))))
    (if read? argv
        (map (lambda (s) (with-catch (lambda (_) s) (lambda () (utf8->string (list->u8vector (map char->integer (string->list s))))))) argv))))

;; ---- our name. Started as fj, by a link of that name, it speaks of itself as fj, so that the tests can compare every word
(def our-version "0.27.0")
(def machine (map (lambda (x) (if (symbol? x) (symbol->string x) x)) (system-type)))   ; ("x86_64" "pc" "linux-musl")
(def mac? (string-prefix? "darwin" (caddr machine)))
(def (pick-prefix s l) (cond ((null? l) #f) ((string-prefix? (car l) s) (car l)) (else (pick-prefix s (cdr l)))))   ; the system without its version
(def target (string-append (cond ((assoc (car machine) '(("arm64" . "aarch64") ("riscv64" . "riscv64gc"))) => cdr) (else (car machine))) (cond (mac? "-apple-darwin") ((pick-prefix (caddr machine) '("freebsd" "openbsd" "netbsd")) => (lambda (s) (string-append "-unknown-" s))) (else (string-append "-unknown-" (caddr machine))))))   ; in Rust's words
(def program
  (let* ((path (car (command-line))) (n (string-length path)))
    (if (and (>= n 2) (string=? (substring path (- n 2) n) "fj") (or (= n 2) (char=? (string-ref path (- n 3)) #\/))) "fj" "fjerb")))
