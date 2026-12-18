/* Emit n bytes to a fixed serial port. Immediate OUT is the form
 * __sfr lowers to on every compiler this example builds, and it is
 * legal on 8080, 8085 and z80. It is one state faster than out (c), a
 * on the z80 ticks model, so the speed reference uses it too.
 *
 * uc80 spells the port declaration with parentheses. llvm-z80 has no
 * __sfr __at, so that compiler gets the immediate OUT as inline
 * assembly (the same workaround as z88dk/z88dk#3417). */
#if defined(__UC80__)
__sfr __at(0xD0) SERIAL;
#elif !defined(__clang__)
__sfr __at 0xD0 SERIAL;
#endif

void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
    unsigned int i;

    (void)dst;
    for (i = 0; i < n; i++) {
#if defined(__clang__)
        unsigned char v;

        v = src[i];
        __asm__ volatile ("out (0xd0), a" :: "a"(v));
#else
        SERIAL = src[i];
#endif
    }
}
