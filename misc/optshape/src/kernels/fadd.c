void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
    float *d;
    float *s;
    unsigned int i;

    (void)n;
    d = (float *)dst;
    s = (float *)src;
    for (i = 0; i < 32; i++)
        d[i] = s[i] + s[32 + i];
}
