;;; -*- Gerbil -*-
;;; © Gerbil contributors
;;; What git needs of the system: files by the bytes of their names, their details as the index keeps them,
;;; and pack files mapped into memory.
;;;
;;; A path here is a byte string: each character is one byte of the name (ISO-8859-1). Names in git are bytes,
;;; not always UTF-8, and sorted as bytes; this way nothing is lost and string<? is git's order.
;;; path->bytes and bytes->path go between these and ordinary strings.
(import :std/error
        :std/ffi
        ./error)
(export path->bytes
        bytes->path
        latin1->u8vector
        u8vector->latin1
        file-details
        details-mode
        details-size
        details-regular?
        details-symlink?
        details-directory?
        details-ours?
        read-file/bytes
        read-file*
        write-file/bytes
        append-file/bytes
        read-link
        make-link
        make-directory
        make-directories
        remove-file
        remove-directory
        rename!
        sync-file
        list-directory
        open-map
        close-map!
        map-size
        map-ref
        map-u32
        map-inflate!
        map-copy!
        map-crc32
        map-index-find
        new-pack-counter
        pack-counter-feed!
        pack-counter-total)

(C-ffi-macrology)
(C-include "<sys/types.h>" "<sys/stat.h>" "<sys/mman.h>" "<fcntl.h>" "<unistd.h>" "<dirent.h>" "<errno.h>"
           "<stdint.h>" "<stdio.h>" "<stdlib.h>" "<string.h>" "<limits.h>" "<zlib.h>")
(C-declare #<<END-C
#ifdef __APPLE__
#define GIT_MTIME(s) (s).st_mtimespec
#define GIT_CTIME(s) (s).st_ctimespec
#else
#define GIT_MTIME(s) (s).st_mtim
#define GIT_CTIME(s) (s).st_ctim
#endif

static void git_put32 (unsigned char *p, uint32_t v)
{
  p[0] = v >> 24; p[1] = v >> 16; p[2] = v >> 8; p[3] = v;
}

/* the 40 bytes that an entry of the index starts with (its times, device, inode, mode, owner and size), and the
   size again in 8 bytes: the index has only its low half */
static int git_details (const char *path, ___SCMOBJ out)
{
  struct stat st;
  unsigned char *p = U8_DATA (out);
  if (lstat (path, &st) < 0) return -errno;
  git_put32 (p, GIT_CTIME (st).tv_sec); git_put32 (p + 4, GIT_CTIME (st).tv_nsec);
  git_put32 (p + 8, GIT_MTIME (st).tv_sec); git_put32 (p + 12, GIT_MTIME (st).tv_nsec);
  git_put32 (p + 16, st.st_dev); git_put32 (p + 20, st.st_ino); git_put32 (p + 24, st.st_mode);
  git_put32 (p + 28, st.st_uid); git_put32 (p + 32, st.st_gid); git_put32 (p + 36, st.st_size);
  git_put32 (p + 40, (uint64_t)st.st_size >> 32); git_put32 (p + 44, st.st_size);
  return 0;
}

/* how much was read, at most the size of out */
static ___S64 git_read (const char *path, ___SCMOBJ out)
{
  size_t have = 0, want = U8_LEN (out);
  int fd = open (path, O_RDONLY | O_CLOEXEC);
  if (fd < 0) return -errno;
  while (have < want) {
    ssize_t n = read (fd, U8_DATA (out) + have, want - have);
    if (n < 0 && errno == EINTR) continue;
    if (n < 0) { int e = errno; close (fd); return -e; }
    if (n == 0) break;
    have += n;
  }
  close (fd);
  return have;
}

/* how: 0 a new file, which must not be there; 1 replaces what is there; 2 adds at the end */
static int git_write (const char *path, ___SCMOBJ data, ___S64 start, ___S64 end, int mode, int how)
{
  int fd = open (path, O_WRONLY | O_CREAT | O_CLOEXEC | (how == 0 ? O_EXCL : how == 1 ? O_TRUNC : O_APPEND), mode);
  if (fd < 0) return -errno;
  while (start < end) {
    ssize_t n = write (fd, U8_DATA (data) + start, end - start);
    if (n < 0 && errno == EINTR) continue;
    if (n < 0) { int e = errno; close (fd); return -e; }
    start += n;
  }
  return close (fd) < 0 ? -errno : 0;
}

static ___S64 git_readlink (const char *path, ___SCMOBJ out)
{
  ssize_t n = readlink (path, (char *)U8_DATA (out), U8_LEN (out));
  return n < 0 ? -errno : n;
}

static int git_fsync (const char *path)
{
  int r, fd = open (path, O_RDONLY | O_CLOEXEC);
  if (fd < 0) return -errno;
  r = fsync (fd) < 0 ? -errno : 0;
  close (fd);
  return r;
}

static char *git_readdir (DIR *d)
{
  struct dirent *e;
  while ((e = readdir (d)))
    if (strcmp (e->d_name, ".") && strcmp (e->d_name, "..")) return e->d_name;
  return NULL;
}

typedef struct { unsigned char *p; size_t n; } git_map;

static git_map *git_map_open (const char *path)
{
  struct stat st;
  git_map *m;
  void *p = NULL;
  int fd = open (path, O_RDONLY | O_CLOEXEC);
  if (fd < 0) return NULL;
  if (fstat (fd, &st) < 0 || (st.st_size > 0 && (p = mmap (0, st.st_size, PROT_READ, MAP_PRIVATE, fd, 0)) == MAP_FAILED)) {
    close (fd);
    return NULL;
  }
  close (fd);
  m = malloc (sizeof (git_map));
  if (!m) { if (p) munmap (p, st.st_size); return NULL; }
  m->p = p; m->n = st.st_size;
  return m;
}

static void git_map_close (git_map *m)
{
  if (m->p) munmap (m->p, m->n);
  m->p = NULL; m->n = 0;
}

static ___SCMOBJ git_map_release (void *p)
{
  git_map_close ((git_map *)p);
  free (p);
  return ___FIX (___NO_ERR);
}

/* One zlib stream, that must give exactly `want` bytes. How many bytes it took, or -1. The state of zlib is kept from
   one call to the next: to make it takes longer than most objects do. No other call can come in between. */
static ___S64 git_inflate (const unsigned char *in, size_t n, unsigned char *out, size_t want)
{
  static z_stream z;
  static int ready = 0;
  unsigned char more;
  int r;
  if (want > UINT_MAX) return -1;
  if ((ready ? inflateReset (&z) : inflateInit (&z)) != Z_OK) return -1;
  ready = 1;
  z.next_in = (unsigned char *)in;
  z.avail_in = n > UINT_MAX ? UINT_MAX : n;
  z.next_out = want ? out : &more;
  z.avail_out = want;
  r = want ? inflate (&z, Z_SYNC_FLUSH) : Z_OK;
  if (r == Z_OK || r == Z_BUF_ERROR) {   /* all bytes are there, the end of the stream may not have been read */
    if (z.avail_out) return -1;
    z.next_out = &more; z.avail_out = 1;
    r = inflate (&z, Z_SYNC_FLUSH);
  }
  return r == Z_STREAM_END && z.total_out == want ? (___S64)z.total_in : -1;
}

static ___S64 git_map_inflate (git_map *m, ___S64 at, ___SCMOBJ out)
{
  if (at < 0 || (size_t)at >= m->n) return -1;
  return git_inflate (m->p + at, m->n - at, U8_DATA (out), U8_LEN (out));
}

static int git_map_copy (git_map *m, ___S64 at, ___SCMOBJ out, ___S64 start, ___S64 n)
{
  if (at < 0 || n < 0 || (size_t)at > m->n || (size_t)n > m->n - at) return -1;
  memcpy (U8_DATA (out) + start, m->p + at, n);
  return 0;
}

static ___S64 git_map_crc (git_map *m, ___S64 at, ___S64 n)
{
  uLong c = crc32 (0, NULL, 0);
  if (at < 0 || n < 0 || (size_t)at > m->n || (size_t)n > m->n - at) return -1;
  while (n > 0) { uInt k = n > 0x40000000 ? 0x40000000 : n; c = crc32 (c, m->p + at, k); at += k; n -= k; }
  return c;
}

static uint32_t git_get32 (const unsigned char *p)
{
  return (uint32_t)p[0] << 24 | p[1] << 16 | p[2] << 8 | p[3];
}

static ___S64 git_map_get32 (git_map *m, ___S64 at)
{
  if (at < 0 || (size_t)at + 4 > m->n) return -1;
  return git_get32 (m->p + at);
}

static int git_map_get (git_map *m, ___S64 at)
{
  return at < 0 || (size_t)at >= m->n ? -1 : m->p[at];
}

/* where an object is in the pack of the index m (version 2), -1 when it isn't there, -2 when the index is damaged.
   len: how many bytes of the id count; when two objects have the same beginning, -3 */
static ___S64 git_map_find (git_map *m, ___SCMOBJ id, int digits)
{
  const unsigned char *want = U8_DATA (id), *p = m->p, *ids;
  size_t count, lo, hi, k;
  uint32_t at;
  int len = digits / 2, half = digits & 1;
#define GIT_CMP(q) ({ int c_ = memcmp ((q), want, len); c_ || !half ? c_ : ((q)[len] >> 4) - (want[len] >> 4); })
  if (m->n < 8 + 1024 || memcmp (p, "\377tOc\0\0\0\2", 8)) return -2;
  count = git_get32 (p + 8 + 255 * 4);
  if ((m->n - 8 - 1024) / 28 < count) return -2;
  lo = want[0] ? git_get32 (p + 8 + (want[0] - 1) * 4) : 0;
  hi = git_get32 (p + 8 + want[0] * 4);
  if (lo > hi || hi > count) return -2;
  ids = p + 8 + 1024;
  while (lo < hi) {
    k = lo + (hi - lo) / 2;
    if (GIT_CMP (ids + k * 20) < 0) lo = k + 1; else hi = k;
  }
  if (lo >= count || GIT_CMP (ids + lo * 20)) return -1;
  if (digits < 40) {
    if (lo + 1 < count && !GIT_CMP (ids + (lo + 1) * 20)) return -3;
    memcpy (U8_DATA (id), ids + lo * 20, 20);
  }
#undef GIT_CMP
  at = git_get32 (ids + count * 24 + lo * 4);
  if (at & 0x80000000u) {
    size_t big = 8 + 1024 + count * 28 + (size_t)(at & 0x7fffffff) * 8;
    if (big + 8 > m->n) return -2;
    return (___S64)git_get32 (p + big) << 32 | git_get32 (p + big + 4);
  }
  return at;
}
/* counts the objects of a pack while it comes in, for showing how far it is */
typedef struct {
  z_stream z;
  int state;                            /* 0 the header, 1 kind and size, 2 the rest of the size, 3 distance, 4 id, 5 content, 6 the end */
  int left, kind;
  uint32_t total, done;
} git_counter;

static git_counter *git_counter_new (void)
{
  git_counter *c = calloc (1, sizeof (git_counter));
  if (c && inflateInit (&c->z) != Z_OK) { free (c); c = NULL; }
  return c;
}

static ___SCMOBJ git_counter_release (void *p)
{
  inflateEnd (&((git_counter *)p)->z);
  free (p);
  return ___FIX (___NO_ERR);
}

static int git_counter_feed (git_counter *c, ___SCMOBJ v, int at, int end)
{
  unsigned char out[16384], *p = U8_DATA (v);
  while (at < end) {
    if (c->state == 5) {
      int r;
      c->z.next_in = p + at; c->z.avail_in = end - at;
      do {
        c->z.next_out = out; c->z.avail_out = sizeof out;
        r = inflate (&c->z, Z_NO_FLUSH);
      } while (r == Z_OK && c->z.avail_out == 0);
      at = end - c->z.avail_in;
      if (r == Z_STREAM_END) {
        inflateReset (&c->z);
        c->state = ++c->done == c->total ? 6 : 1;
      } else if (r != Z_OK && r != Z_BUF_ERROR) c->state = 6;
      continue;
    }
    if (c->state == 6) break;
    unsigned char b = p[at++];
    switch (c->state) {
    case 0:
      if (c->left >= 8) c->total = c->total << 8 | b;
      if (++c->left == 12) c->state = c->total ? 1 : 6;
      break;
    case 1:
      c->kind = b >> 4 & 7;
      c->left = 20;
      c->state = b & 128 ? 2 : c->kind == 6 ? 3 : c->kind == 7 ? 4 : 5;
      break;
    case 2:
      if (!(b & 128)) c->state = c->kind == 6 ? 3 : c->kind == 7 ? 4 : 5;
      break;
    case 3:
      if (!(b & 128)) c->state = 5;
      break;
    case 4:
      if (--c->left == 0) c->state = 5;
      break;
    }
  }
  return c->done;
}
END-C
)

(def-C-type/pointer git_map release: "git_map_release")
(def-C-type/pointer DIR)
(def-C-type/pointer git_counter release: "git_counter_release")

(def-C-lambda %details (ISO-8859-1-string scheme-object) int "git_details")
(def-C-lambda %read (ISO-8859-1-string scheme-object) int64 "git_read")
(def-C-lambda %write (ISO-8859-1-string scheme-object int64 int64 int int) int "git_write")
(def-C-lambda %readlink (ISO-8859-1-string scheme-object) int64 "git_readlink")
(def-C-lambda %fsync (ISO-8859-1-string) int "git_fsync")
(def-C-lambda %symlink (ISO-8859-1-string ISO-8859-1-string) int
  "___return (symlink (___arg1, ___arg2) < 0 ? -errno : 0);")
(def-C-lambda %mkdir (ISO-8859-1-string int) int
  "___return (mkdir (___arg1, ___arg2) < 0 ? -errno : 0);")
(def-C-lambda %unlink (ISO-8859-1-string) int
  "___return (unlink (___arg1) < 0 ? -errno : 0);")
(def-C-lambda %rmdir (ISO-8859-1-string) int
  "___return (rmdir (___arg1) < 0 ? -errno : 0);")
(def-C-lambda %rename (ISO-8859-1-string ISO-8859-1-string) int
  "___return (rename (___arg1, ___arg2) < 0 ? -errno : 0);")
(def-C-lambda %strerror (int) char-string "strerror")
(def-C-lambda %opendir (ISO-8859-1-string) DIR* "opendir")
(def-C-lambda %readdir (DIR*) ISO-8859-1-string "git_readdir")
(def-C-lambda %closedir (DIR*) int "closedir")
(def-C-lambda %map-open (ISO-8859-1-string) git_map* "git_map_open")
(def-C-lambda %map-close (git_map*) void "git_map_close")
(def-C-lambda %map-size (git_map*) int64 "___return (___arg1->n);")
(def-C-lambda %map-inflate (git_map* int64 scheme-object) int64 "git_map_inflate")
(def-C-lambda %map-copy (git_map* int64 scheme-object int64 int64) int "git_map_copy")
(def-C-lambda %map-crc (git_map* int64 int64) int64 "git_map_crc")
(def-C-lambda %map-get32 (git_map* int64) int64 "git_map_get32")
(def-C-lambda %map-get (git_map* int64) int "git_map_get")
(def-C-lambda %map-find (git_map* scheme-object int) int64 "git_map_find")
(def-C-lambda %euid () unsigned-int "geteuid")
(def-C-lambda %counter-new () git_counter* "git_counter_new")
(def-C-lambda %counter-feed (git_counter* scheme-object int int) int "git_counter_feed")
(def-C-lambda %counter-total (git_counter*) unsigned-int "___return (___arg1->total);")
(def-C-const* ENOENT ENOTDIR EEXIST ENOTEMPTY)

;; ---- names

(def (latin1->u8vector (str : :string))
  => :u8vector
  (let* ((n (string-length str))
         (v (make-u8vector n)))
    (let loop ((i 0 :- :fixnum))
      (when (fx< i n)
        (u8vector-set! v i (char->integer (string-ref str i)))
        (loop (fx1+ i))))
    v))

(def (u8vector->latin1 (v     : :u8vector)
                       (start : :fixnum := 0)
                       (end   : :fixnum := (u8vector-length v)))
  => :string
  (let (str (make-string (fx- end start)))
    (let loop ((i start :- :fixnum))
      (when (fx< i end)
        (string-set! str (fx- i start) (integer->char (u8vector-ref v i)))
        (loop (fx1+ i))))
    str))

(def (path->bytes (path : :string))
  => :string
  (u8vector->latin1 (string->utf8 path)))

;; A name that isn't UTF-8 stays as it is, a character for each byte.
(def (bytes->path (bytes : :string))
  => :string
  (: (with-catch (lambda (_) bytes)
                 (lambda () (utf8->string (latin1->u8vector bytes))))
     :string))

;; ---- files

(def (fail where path status)
  (raise-git-error where (string-append (bytes->path path) ": " (%strerror (- status)))))

(defrule (check where path expr)
  (let (status expr)
    (when (< status 0)
      (fail 'where path status))
    status))

;; 48 bytes, see git_details, or #f when there is nothing by this name. Links are not followed.
(def (file-details (path : :string))
  (let* ((v (make-u8vector 48))
         (status (%details path v)))
    (cond
     ((= status 0) v)
     ((or (= status (- ENOENT)) (= status (- ENOTDIR))) #f)
     (else (fail 'file-details path status)))))

(def (details-mode (d : :u8vector))
  => :fixnum
  (fxior (fxarithmetic-shift-left (u8vector-ref d 26) 8) (u8vector-ref d 27)))

(def (details-kind (d : :u8vector))
  => :fixnum
  (fxand (details-mode d) #o170000))

(def (details-regular? (d : :u8vector))
  => :boolean
  (fx= (details-kind d) #o100000))

(def (details-symlink? (d : :u8vector))
  => :boolean
  (fx= (details-kind d) #o120000))

(def (details-directory? (d : :u8vector))
  => :boolean
  (fx= (details-kind d) #o040000))

;; whether it belongs to who runs this program; for root, also to who called sudo
(def (details-ours? (d : :u8vector))
  => :boolean
  (let loop ((i 28) (owner 0))
    (if (fx< i 32)
      (loop (fx1+ i) (+ (* owner 256) (u8vector-ref d i)))
      (let (me (%euid))
        (or (= owner me)
            (and (= me 0) (equal? (getenv "SUDO_UID" #f) (number->string owner))))))))

(def (details-size (d : :u8vector))
  (let loop ((i 40) (n 0))
    (if (fx< i 48)
      (loop (fx1+ i) (+ (* n 256) (u8vector-ref d i)))
      n)))

(def (read-file/bytes (path : :string)
                      (size : :t := #f))
  => :u8vector
  (let* ((size (or size
                   (let (d (file-details path))
                     (unless d (fail 'read-file path (- ENOENT)))
                     (if (details-symlink? d) 65536 (details-size d)))))
         (v (make-u8vector size))
         (n (check read-file path (%read path v))))
    (if (= n size) v (subu8vector v 0 n))))

;; #f when there is no such file. The file can also be a link.
(def (read-file* (path : :string))
  (and (alet (d (file-details path)) (not (details-directory? d)))
       (let loop ((size (let (d (file-details path)) (if (details-symlink? d) 65536 (+ 1 (details-size d))))))
         (let* ((v (make-u8vector size))
                (n (%read path v)))
           (cond
            ((< n 0) #f)
            ((= n size) (loop (* 2 size)))   ; it has grown
            (else (subu8vector v 0 n)))))))

(def (write-file/bytes (path : :string)
                       (data : :u8vector)
                       (mode : :fixnum := #o666)
                       new:   (new?  : :boolean := #f)
                       start: (start : :fixnum := 0)
                       end:   (end   : :fixnum := (u8vector-length data)))
  => :void
  (check write-file path (%write path data start end mode (if new? 0 1)))
  (void))

(def (append-file/bytes (path : :string)
                        (data : :u8vector)
                        start: (start : :fixnum := 0)
                        end:   (end   : :fixnum := (u8vector-length data)))
  => :void
  (check append-file path (%write path data start end #o666 2))
  (void))

(def (read-link (path : :string))
  => :u8vector
  (let* ((v (make-u8vector 65536))
         (n (check read-link path (%readlink path v))))
    (subu8vector v 0 n)))

(def (make-link (target : :string)
                (path   : :string))
  => :void
  (check make-link path (%symlink target path))
  (void))

;; #f when it's already there
(def (make-directory (path : :string))
  => :boolean
  (let (status (%mkdir path #o777))
    (cond
     ((= status 0) #t)
     ((= status (- EEXIST)) #f)
     (else (fail 'make-directory path status)))))

(def (make-directories (path : :string))
  => :void
  (let (status (%mkdir path #o777))
    (cond
     ((or (= status 0) (= status (- EEXIST))) (void))
     ((and (= status (- ENOENT)) (parent-directory path))
      => (lambda (parent)
           (make-directories parent)
           (make-directory path)
           (void)))
     (else (fail 'make-directories path status)))))

(def (parent-directory path)
  (let loop ((i (fx- (string-length path) 1)))
    (cond
     ((fx<= i 0) #f)
     ((char=? (string-ref path i) #\/) (substring path 0 i))
     (else (loop (fx- i 1))))))

;; #f when it wasn't there
(def (remove-file (path : :string))
  => :boolean
  (let (status (%unlink path))
    (cond
     ((= status 0) #t)
     ((or (= status (- ENOENT)) (= status (- ENOTDIR))) #f)
     (else (fail 'remove-file path status)))))

;; #f when it isn't empty, or not there
(def (remove-directory (path : :string))
  => :boolean
  (= (%rmdir path) 0))

(def (rename! (from : :string)
              (to   : :string))
  => :void
  (check rename! to (%rename from to))
  (void))

(def (sync-file (path : :string))
  => :void
  (check sync-file path (%fsync path))
  (void))

;; the names, sorted; none when it can't be read
(def (list-directory (path : :string))
  => :list
  (let (dir (%opendir path))
    (if dir
      (let loop ((names []))
        (let (name (%readdir dir))
          (if name
            (loop (cons name names))
            (begin
              (%closedir dir)
              (list-sort string<? names)))))
      [])))

;; ---- mapped files

(def (open-map (path : :string))
  => :foreign
  (: (or (%map-open path)
         (raise-git-error open-map "cannot read" (bytes->path path)))
     :foreign))

(def (close-map! (m : :foreign))
  => :void
  (%map-close m)
  (void))

(def (map-size (m : :foreign))
  => :integer
  (: (%map-size m) :integer))

(def (map-ref (m  : :foreign)
              (at : :fixnum))
  => :fixnum
  (let (b (%map-get m at))
    (when (< b 0)
      (raise-git-error map-ref "a pack ends too early"))
    (: b :fixnum)))

(def (map-u32 (m  : :foreign)
              (at : :fixnum))
  => :fixnum
  (let (n (%map-get32 m at))
    (when (< n 0)
      (raise-git-error map-u32 "a pack ends too early"))
    (: n :fixnum)))

;; Fills `out` with what the zlib stream at `at` holds: exactly that much. Gives the size of the stream itself.
(def (map-inflate! (m   : :foreign)
                   (at  : :fixnum)
                   (out : :u8vector))
  => :fixnum
  (let (n (%map-inflate m at out))
    (when (< n 0)
      (raise-git-error map-inflate! "damaged object in a pack, at" at))
    (: n :fixnum)))

(def (map-copy! (m     : :foreign)
                (at    : :fixnum)
                (out   : :u8vector)
                (start : :fixnum := 0)
                (count : :fixnum := (fx- (u8vector-length out) start)))
  => :void
  (unless (and (fx<= 0 start) (fx<= 0 count (fx- (u8vector-length out) start)) (= 0 (%map-copy m at out start count)))
    (raise-git-error map-copy! "a pack ends too early"))
  (void))

(def (map-crc32 (m     : :foreign)
                (at    : :fixnum)
                (count : :fixnum))
  => :integer
  (: (%map-crc m at count) :integer))

;; Where the object `id` is in the pack whose index is mapped as `m`; #f when it isn't. With fewer than 40 `digits`
;; only these count, and `id` gets the whole id; 'ambiguous when more than one begins like that.
(def (map-index-find (m      : :foreign)
                     (id     : :u8vector)
                     (digits : :fixnum := 40))
  (let (at (%map-find m id digits))
    (cond
     ((>= at 0) at)
     ((= at -1) #f)
     ((= at -3) 'ambiguous)
     (else (raise-git-error map-index-find "damaged or old index of a pack")))))

;; ---- how many objects of a pack have come in

(def (new-pack-counter)
  => :foreign
  (: (%counter-new) :foreign))

;; Gives how many objects are there with these bytes too.
(def (pack-counter-feed! (c     : :foreign)
                         (v     : :u8vector)
                         (start : :fixnum := 0)
                         (end   : :fixnum := (u8vector-length v)))
  => :fixnum
  (: (%counter-feed c v start end) :fixnum))

(def (pack-counter-total (c : :foreign))
  => :fixnum
  (: (%counter-total c) :fixnum))
