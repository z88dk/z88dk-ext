/* Deliberate fault: stores one byte and drops the rest of the sum. */
void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
    (void)n;
    dst[0] = src[0];
}
