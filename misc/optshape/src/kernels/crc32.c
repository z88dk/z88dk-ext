/* Reflected bit-serial CRC-32, polynomial 0xEDB88320, no table.
 * The state starts at 0xFFFFFFFF, the same kind of constant init as
 * word-div's acc = 1. It is not a folded checksum: every source byte
 * is the runtime LCG from the patched bench_seed. The harness folds
 * the four little-endian state bytes. */
void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
    unsigned long crc;
    unsigned int i;
    unsigned char k;

    crc = 0xFFFFFFFFUL;
    for (i = 0; i < n; i++) {
        crc ^= src[i];
        for (k = 0; k < 8; k++) {
            if (crc & 1UL)
                crc = (crc >> 1) ^ 0xEDB88320UL;
            else
                crc = crc >> 1;
        }
    }
    dst[0] = (unsigned char)crc;
    dst[1] = (unsigned char)(crc >> 8);
    dst[2] = (unsigned char)(crc >> 16);
    dst[3] = (unsigned char)(crc >> 24);
}
