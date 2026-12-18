/* Library copy of n bytes. The checksum reads the destination, so a
 * deleted copy fails. The size reference calls memcpy. The speed
 * reference may inline the copy.
 *
 * zsdcc lowers a function named memcpy to _memcpy_callee and does not
 * declare that symbol, so the assembler rejects the file. The callee
 * name is an ordinary extern: these compilers still pop the arguments
 * themselves, and runtime.asm aliases the symbol to _memcpy. */
extern void *memcpy_callee(void *dst, void *src, unsigned int n);
#define memcpy(a, b, c) memcpy_callee(a, b, c)

void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
    memcpy(dst, src, n);
}
