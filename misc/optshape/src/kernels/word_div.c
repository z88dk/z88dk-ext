/* Unsigned divide by a runtime divisor in 1..16. The divisor is not
 * a constant, so a divide-by-10 reduction does not apply. The chain
 * folds every byte into one word the checksum reads. */
void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
    unsigned int i;
    unsigned int acc;
    unsigned int divs;

    acc = 1;
    for (i = 0; i < n; i++) {
        divs = (unsigned int)(src[i] & 15) + 1;
        acc = (unsigned int)((acc + src[i]) & 0xFFFF);
        acc = acc / divs;
    }
    dst[0] = (unsigned char)acc;
    dst[1] = (unsigned char)(acc >> 8);
}
