/* 16-byte local array. It does not escape, and nothing here takes
 * its address out of the function. The fill is loc[i] = i for i < 16:
 * that is emitted code, not a checksum the compiler may fold.
 * acc is an unsigned int, the width of the frame-array probe. The
 * harness folds acc low, acc high, loc[15] and loc[0], so a byte
 * wrap of a slot and a 16-bit wrap of acc are both part of the
 * defined result. */
void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
    unsigned char loc[16];
    unsigned int i;
    unsigned int acc;
    unsigned char k;

    for (i = 0; i < 16; i++)
        loc[i] = (unsigned char)i;
    acc = 0;
    for (i = 0; i < n; i++) {
        k = src[i] & 15;
        acc = (unsigned int)(acc + loc[k]);
        loc[k] = (unsigned char)(loc[k] + 1);
    }
    dst[0] = (unsigned char)acc;
    dst[1] = (unsigned char)(acc >> 8);
    dst[2] = loc[15];
    dst[3] = loc[0];
}
