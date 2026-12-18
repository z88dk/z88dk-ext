/* Call through a table of eight functions. The index is a buffer
 * byte. Each function updates the accumulator. The table is built
 * in this file, so a compiler may lower the call or keep it indirect. */
static unsigned char acc;

static void arm0(unsigned char b)
{
    (void)b;
    acc = (unsigned char)(acc + 1);
}

static void arm1(unsigned char b)
{
    acc = (unsigned char)(acc + b);
}

static void arm2(unsigned char b)
{
    (void)b;
    acc ^= 0x5A;
}

static void arm3(unsigned char b)
{
    (void)b;
    acc = (unsigned char)(acc << 1);
}

static void arm4(unsigned char b)
{
    (void)b;
    acc = (unsigned char)(acc - 7);
}

static void arm5(unsigned char b)
{
    (void)b;
    acc |= 0x01;
}

static void arm6(unsigned char b)
{
    (void)b;
    acc &= 0xF0;
}

static void arm7(unsigned char b)
{
    (void)b;
    acc = (unsigned char)(acc + 3);
}

static void (*const tab[8])(unsigned char) = {
    arm0, arm1, arm2, arm3, arm4, arm5, arm6, arm7
};

void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
    unsigned int i;

    acc = 0;
    for (i = 0; i < n; i++)
        tab[src[i] & 7](src[i]);
    dst[0] = acc;
}
