/* Copy n bytes through a volatile pointer. The pointer is the
 * destination bench_prepare passed in; the compiler must keep the stores. */
void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
    volatile unsigned char *p;
    unsigned int i;

    p = dst;
    for (i = 0; i < n; i++)
        p[i] = src[i];
}
