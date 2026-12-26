/* filter.h: makes machine code and tables of addresses repeat themselves more, for the compressor, and undoes that when the program starts.
   A call says how far away its target is, so each call of one function is another number. Here it says where the target is, from the start of the code.
   Both directions read the same instructions, so nothing about them has to be stored. */
#include <stdint.h>
#include <string.h>
#ifdef __x86_64__
#include <emmintrin.h>
#endif

static uint32_t swapped(uint32_t v) { return __builtin_bswap32(v); }

/* The code is at p, `size` bytes of it; from … to is the part to change. encode: 1 before compressing, 0 after unpacking */
#if defined(__x86_64__)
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
#elif defined(__aarch64__)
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
#else
static void filter(unsigned char *p, uint32_t size, uint32_t from, uint32_t to, int encode) { (void)p; (void)size; (void)from; (void)to; (void)encode; }
#endif

/* The tables that Gambit's C makes are full of addresses, 8 bytes each, and one is mostly a little after or before the last: the distance is written instead,
   as a small number (0, -1, 1, -2, …) above the program's first address. So an address of the program becomes another one, and nothing else is touched. */
static void addresses(unsigned char *p, size_t from, size_t to, uint64_t base, uint64_t span, int encode) {
#if __SIZEOF_POINTER__ == 8 && __BYTE_ORDER__ == __ORDER_LITTLE_ENDIAN__
  uint64_t last = 0;
  for (size_t i = (from + 7) & ~(size_t)7; i + 8 <= to; i += 8) {
    uint64_t v, d;
    memcpy(&v, p + i, 8);
    if ((v -= base) >= span) continue;
    if (encode) {
      d = v >= last ? v - last : v + span - last; last = v;
      v = d <= (span - 1) / 2 ? 2 * d : 2 * (span - d) - 1;
    } else {
      v = (v & 1 ? span - (v + 1) / 2 : v / 2) + last;
      last = v = v >= span ? v - span : v;
    }
    v += base;
    memcpy(p + i, &v, 8);
  }
#else
  (void)p; (void)from; (void)to; (void)base; (void)span; (void)encode;
#endif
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
