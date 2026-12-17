/* Wrapping sum of n bytes. The bytes and n come from bench_prepare. */
void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
    unsigned int i;
    unsigned char s;

    s = 0;
    for (i = 0; i < n; i++)
        s = (unsigned char)(s + src[i]);
    dst[0] = s;
}
