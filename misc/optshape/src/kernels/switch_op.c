/* Dense switch on a runtime opcode. Case 1 consumes the original
 * byte, so the lowering cannot keep only the masked index. */
void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
    unsigned int i;
    unsigned char acc;
    unsigned char op;

    acc = 0;
    for (i = 0; i < n; i++) {
        op = src[i];
        switch (op & 7) {
        case 0:
            acc = (unsigned char)(acc + 1);
            break;
        case 1:
            acc = (unsigned char)(acc + op);
            break;
        case 2:
            acc ^= 0x5A;
            break;
        case 3:
            acc = (unsigned char)(acc << 1);
            break;
        case 4:
            acc = (unsigned char)(acc - 7);
            break;
        case 5:
            acc |= 0x01;
            break;
        case 6:
            acc &= 0xF0;
            break;
        default:
            acc = (unsigned char)(acc + 3);
            break;
        }
    }
    dst[0] = acc;
}
