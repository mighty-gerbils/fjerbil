/* filter.h: makes machine code repeat itself more, for the compressor, and undoes that when the program starts.
   A call says how far away its target is, so each call of one function is another number. Here it says where the target is, from the start of the code.
   Both directions read the same instructions, so nothing about them has to be stored. */
#include <stdint.h>
#include <string.h>
#if defined(__aarch64__) || defined(FOR_ARM64)   /* FOR_ARM64: filter.c on another machine */
#define ARM64
#elif defined(__x86_64__)
#include <emmintrin.h>
#endif

static uint32_t swapped(uint32_t v) { return __builtin_bswap32(v); }

/* The code is at p, `size` bytes of it; from … to is the part to change. encode: 1 before compressing, 0 after unpacking */
#if defined(__x86_64__) && !defined(ARM64)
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
#elif defined(ARM64)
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

/* The code in the part from … to of the program at p */
static void filter_part(unsigned char *p, size_t from, size_t to, size_t code, size_t size, int encode) {
  if (from < code) from = code;
  if (to > code + size) to = code + size;
  if (from < to) filter(p + code, size, from - code, to - code, encode);
}
