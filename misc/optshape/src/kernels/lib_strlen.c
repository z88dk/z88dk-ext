/* Library shape: the result of strlen is stored, so a pure-call
 * deletion fails the checksum. The body is the asm _strlen in another
 * translation unit; this file only issues the call. */
unsigned int strlen(char *s);

void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
    unsigned int len;

    (void)n;
    len = strlen((char *)src);
    dst[0] = (unsigned char)len;
    dst[1] = (unsigned char)(len >> 8);
}
