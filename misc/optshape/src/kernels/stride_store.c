/* Store 0 at dst[k] for k += stride. The stride comes from the
 * buffer and is never zero. Bytes the loop does not touch stay the
 * complement prefill, so a dropped store fails the fold. */
void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
    unsigned int stride;
    unsigned int k;

    stride = (unsigned int)(src[0] & 7) + 1;
    k = 0;
    while (k < n) {
        dst[k] = 0;
        k += stride;
    }
}
