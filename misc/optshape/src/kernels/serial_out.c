/* Emit n bytes to a fixed serial port. Immediate OUT is the form
 * __sfr lowers to on every compiler this example builds, and it is
 * legal on 8080, 8085 and z80. It is one state faster than out (c), a
 * on the z80 ticks model, so the speed reference uses it too. */
__sfr __at 0xD0 SERIAL;

void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
    unsigned int i;

    (void)dst;
    for (i = 0; i < n; i++)
        SERIAL = src[i];
}
