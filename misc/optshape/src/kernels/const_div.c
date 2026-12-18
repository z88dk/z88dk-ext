/* Unsigned 16-bit values divided by the constant 10. The dividend
 * is loaded a byte at a time so an unaligned sweep buffer is defined. */
void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
    unsigned int i;
    unsigned int count;
    unsigned int value;

    count = n >> 1;
    for (i = 0; i < count; i++) {
        value = src[0] | ((unsigned int)src[1] << 8);
        value = value / 10;
        dst[0] = (unsigned char)value;
        dst[1] = (unsigned char)(value >> 8);
        src += 2;
        dst += 2;
    }
}
