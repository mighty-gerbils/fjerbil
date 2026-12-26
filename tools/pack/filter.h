/* filter.h: makes machine code and tables of addresses repeat themselves more, for the compressor, and undoes that when the program starts.
   A call says how far away its target is, so each call of one function is another number. Here it says where the target is, from the start of the code.
   Both directions read the same instructions, so nothing about them has to be stored. */
#include <stdint.h>
#include <string.h>
/* Which processor's code: this one's, but pack.sh may run on another one, and says -DFILTER_…, and for some -DFILTER_WORD=4 or -DFILTER_BIG=1: the bytes of an address, and whether the highest comes first */
#ifndef FILTER_WORD
#define FILTER_WORD __SIZEOF_POINTER__
#endif
#define HERE_BIG (__BYTE_ORDER__ == __ORDER_BIG_ENDIAN__)
#ifndef FILTER_BIG
#define FILTER_BIG HERE_BIG
#endif
#if FILTER_WORD == 4
typedef uint32_t word;
#else
typedef uint64_t word;
#endif
#if !defined(FILTER_ARM64) && !defined(FILTER_RISCV) && !defined(FILTER_THUMB) && !defined(FILTER_X86) && !defined(FILTER_PPC) && !defined(FILTER_S390) && !defined(FILTER_LOONG)
#if defined(__x86_64__) || (defined(__i386__) && defined(__SSE2__))
#define FILTER_X86
#elif defined(__aarch64__)
#define FILTER_ARM64
#elif defined(__riscv)
#define FILTER_RISCV
#elif defined(__thumb2__)
#define FILTER_THUMB
#elif defined(__powerpc64__) && defined(__LITTLE_ENDIAN__)
#define FILTER_PPC
#elif defined(__s390x__)
#define FILTER_S390
#elif defined(__loongarch64)
#define FILTER_LOONG
#endif
#endif
#ifdef FILTER_X86
#include <emmintrin.h>

static uint32_t swapped(uint32_t v) { return __builtin_bswap32(v); }
#endif

/* The code is at p, `size` bytes of it; from … to is the part to change. encode: 1 before compressing, 0 after unpacking */
#if defined(FILTER_X86)
/* call, jmp, jcc with 4 bytes of distance. One whose target is in the code gets the target, highest byte first. Other numbers may look like a target already:
   they are sent on, as in a permutation, to a number that nothing uses. */
static uint32_t change(uint32_t v, uint32_t here, uint32_t size, int encode) {
  if (encode) {
    if (v + here < size) return swapped(v + here);
    while (swapped(v) < size) v = swapped(v) - here;
  } else {
    if (swapped(v) < size) return swapped(v) - here;
    while (v + here < size) v = swapped(v + here);
  }
  return v;
}
/* The instruction at i, if there is one: where to go on */
static uint32_t instruction(unsigned char *p, uint32_t i, uint32_t size, uint32_t to, int encode) {
  uint32_t v, at = i + 1;
  if (p[i] == 0x0f) { if ((p[at] & 0xf0) != 0x80) return i + 1; at++; }
  else if ((p[i] & 0xfe) != 0xe8) return i + 1;
  if (at + 4 > to) return to;
  memcpy(&v, p + at, 4);
  v = change(v, at + 4, size, encode);
  memcpy(p + at, &v, 4);
  return at + 4;
}
static void filter(unsigned char *p, uint32_t size, uint32_t from, uint32_t to, int encode) {
  uint32_t i = from, block = from;
  if (to - from < 32) return;
  for (; block + 16 <= to - 6; block += 16) {   /* 16 bytes at a time: which of them can start one? */
    __m128i b = _mm_loadu_si128((const __m128i *)(p + block));
    uint32_t found = _mm_movemask_epi8(_mm_or_si128(_mm_cmpeq_epi8(_mm_and_si128(b, _mm_set1_epi8((char)0xfe)), _mm_set1_epi8((char)0xe8)), _mm_cmpeq_epi8(b, _mm_set1_epi8(0x0f))));
    for (; found; found &= found - 1) {
      uint32_t k = block + __builtin_ctz(found);
      if (k >= i) i = instruction(p, k, size, to, encode);
    }
  }
  if (i < block) i = block;
  while (i < to - 6) i = instruction(p, i, size, to, encode);
}
#elif defined(FILTER_ARM64)
/* bl, with a distance in instructions, and adrp, in pages of 4 KB */
static void filter(unsigned char *p, uint32_t size, uint32_t from, uint32_t to, int encode) {
  (void)size;
  for (uint32_t i = (from + 3) & ~3u; i + 4 <= to; i += 4) {
    uint32_t v;
    memcpy(&v, p + i, 4);
    if ((v & 0xfc000000) == 0x94000000) {
      uint32_t here = i >> 2;
      v = 0x94000000 | ((encode ? v + here : v - here) & 0x03ffffff);
    } else if ((v & 0x9f000000) == 0x90000000) {
      uint32_t here = i >> 12, d = ((v >> 3) & 0x1ffffc) | ((v >> 29) & 3);
      d = encode ? d + here : d - here;
      v = (v & 0x9f00001f) | ((d & 0x1ffffc) << 3) | ((d & 3) << 29);
    } else continue;
    memcpy(p + i, &v, 4);
  }
}
#elif defined(FILTER_RISCV)
/* jal that keeps its address in ra, and auipc with the instruction after it, which adds the last 12 bits: a far call, or an address. Instructions have 2 or 4 bytes; what says so isn't changed */
static uint32_t get(const unsigned char *p) { uint32_t v; memcpy(&v, p, 4); return v; }
static void put(unsigned char *p, uint32_t v) { memcpy(p, &v, 4); }
static void filter(unsigned char *p, uint32_t size, uint32_t from, uint32_t to, int encode) {
  (void)size;
  for (uint32_t i = (from + 1) & ~1u; i + 8 <= to;) {
    if ((p[i] & 3) != 3) { i += 2; continue; }
    uint32_t v = get(p + i), here = encode ? i : -i;
    if ((v & 0xfff) == 0x0ef) {
      uint32_t d = ((v >> 11) & 0x100000) | ((v >> 20) & 0x7fe) | ((v >> 9) & 0x800) | (v & 0xff000);
      d += here;
      put(p + i, 0x0ef | (d & 0x100000) << 11 | (d & 0x7fe) << 20 | (d & 0x800) << 9 | (d & 0xff000));
    } else if ((v & 0x7f) == 0x17) {
      uint32_t w = get(p + i + 4), op = w & 0x7f;
      if (((w >> 15) & 31) == ((v >> 7) & 31) && (op == 0x67 || op == 0x13 || op == 0x03 || op == 0x07)) {
        uint32_t d = (v & 0xfffff000) + (uint32_t)((int32_t)w >> 20) + here;
        put(p + i, (v & 0xfff) | ((d + 0x800) & 0xfffff000));
        put(p + i + 4, (w & 0xfffff) | d << 20);
        i += 4;
      }
    }
    i += 4;
  }
}
#elif defined(FILTER_THUMB)
/* bl and b.w: 24 bits of distance in two halves of 16 bits */
static void filter(unsigned char *p, uint32_t size, uint32_t from, uint32_t to, int encode) {
  (void)size;
  for (uint32_t i = (from + 1) & ~1u; i + 4 <= to;) {
    uint16_t h[2];
    memcpy(h, p + i, 4);
    if ((h[0] & 0xe000) != 0xe000 || !(h[0] & 0x1800)) { i += 2; continue; }
    if ((h[0] & 0xf800) == 0xf000 && (h[1] & 0x9000) == 0x9000) {
      uint32_t s = (h[0] >> 10) & 1, a = ~((h[1] >> 13) ^ s) & 1, b = ~((h[1] >> 11) ^ s) & 1;
      uint32_t d = s << 23 | a << 22 | b << 21 | (h[0] & 0x3ffu) << 11 | (h[1] & 0x7ff);
      d += encode ? i >> 1 : -(i >> 1);
      s = (d >> 23) & 1; a = ~((d >> 22) ^ s) & 1; b = ~((d >> 21) ^ s) & 1;
      h[0] = 0xf000 | s << 10 | ((d >> 11) & 0x3ff);
      h[1] = (h[1] & 0xd000) | a << 13 | b << 11 | (d & 0x7ff);
      memcpy(p + i, h, 4);
    }
    i += 4;
  }
}
#elif defined(FILTER_PPC)
/* bl */
static void filter(unsigned char *p, uint32_t size, uint32_t from, uint32_t to, int encode) {
  (void)size;
  for (uint32_t i = (from + 3) & ~3u; i + 4 <= to; i += 4) {
    uint32_t v;
    memcpy(&v, p + i, 4);
    if ((v & 0xfc000003) != 0x48000001) continue;
    v = 0x48000001 | ((encode ? v + i : v - i) & 0x03fffffc);
    memcpy(p + i, &v, 4);
  }
}
#elif defined(FILTER_S390)
/* brasl, brcl and larl: 4 bytes of distance in halves of 16 bits, highest byte first. The first two bits of an instruction say how long it is */
static void filter(unsigned char *p, uint32_t size, uint32_t from, uint32_t to, int encode) {
  (void)size;
  for (uint32_t i = (from + 1) & ~1u; i + 6 <= to; i += p[i] < 0x40 ? 2 : p[i] < 0xc0 ? 4 : 6) {
    int op = p[i + 1] & 15;
    if (p[i] != 0xc0 || (op != 0 && op != 4 && op != 5)) continue;
    uint32_t v = (uint32_t)p[i + 2] << 24 | p[i + 3] << 16 | p[i + 4] << 8 | p[i + 5];
    v += encode ? i >> 1 : -(i >> 1);
    p[i + 2] = v >> 24; p[i + 3] = v >> 16; p[i + 4] = v >> 8; p[i + 5] = v;
  }
}
#elif defined(FILTER_LOONG)
/* bl, in instructions, its highest bits last; and pcalau12i, in pages of 4 KB */
static void filter(unsigned char *p, uint32_t size, uint32_t from, uint32_t to, int encode) {
  (void)size;
  for (uint32_t i = (from + 3) & ~3u; i + 4 <= to; i += 4) {
    uint32_t v, d;
    memcpy(&v, p + i, 4);
    if ((v & 0xfc000000) == 0x54000000) {
      d = (v & 0x3ff) << 16 | ((v >> 10) & 0xffff);
      d += encode ? i >> 2 : -(i >> 2);
      v = 0x54000000 | (d & 0xffff) << 10 | ((d >> 16) & 0x3ff);
    } else if ((v & 0xfe000000) == 0x1a000000) {
      d = v >> 5;
      d += encode ? i >> 12 : -(i >> 12);
      v = (v & 0xfe00001f) | (d & 0xfffff) << 5;
    } else continue;
    memcpy(p + i, &v, 4);
  }
}
#else
static void filter(unsigned char *p, uint32_t size, uint32_t from, uint32_t to, int encode) { (void)p; (void)size; (void)from; (void)to; (void)encode; }
#endif

/* The tables that Gambit's C makes are full of addresses, and one is mostly a little after or before the last: the distance is written instead,
   as a small number (0, -1, 1, -2, …) above the program's first address. So an address of the program becomes another one, and nothing else is touched. */
static word turned(word v) { return FILTER_BIG == HERE_BIG ? v : FILTER_WORD == 4 ? __builtin_bswap32(v) : __builtin_bswap64(v); }
static void addresses(unsigned char *p, size_t from, size_t to, word base, word span, int encode) {
  word last = 0;
  for (size_t i = (from + sizeof(word) - 1) & ~(sizeof(word) - 1); i + sizeof(word) <= to; i += sizeof(word)) {
    word v, d;
    memcpy(&v, p + i, sizeof v); v = turned(v);
    if ((v -= base) >= span) continue;
    if (encode) {
      d = v >= last ? v - last : v + span - last; last = v;
      v = d <= (span - 1) / 2 ? 2 * d : 2 * (span - d) - 1;
    } else {
      v = (v & 1 ? span - (v + 1) / 2 : v / 2) + last;
      last = v = v >= span ? v - span : v;
    }
    v = turned(v + base);
    memcpy(p + i, &v, sizeof v);
  }
}

/* Where they are in the file, and the addresses that the program has in memory. pack.sh finds out */
struct places { size_t code, code_size, data, data_size, base, span; };

/* The part from … to of the program at p */
static void filter_part(unsigned char *p, size_t from, size_t to, const struct places *w, int encode) {
  size_t a = from < w->code ? w->code : from, b = to > w->code + w->code_size ? w->code + w->code_size : to;
  if (a < b) filter(p + w->code, w->code_size, a - w->code, b - w->code, encode);
  a = from < w->data ? w->data : from; b = to > w->data + w->data_size ? w->data + w->data_size : to;
  if (a < b) addresses(p, a, b, w->base, w->span, encode);
}
