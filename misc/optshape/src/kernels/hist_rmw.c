/* Histogram read-modify-write. Each byte increments one of 16 bins.
 * The address is used for the load, the increment and the store.
 * Bins start as the complement prefill, so a skipped increment fails. */
void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
    unsigned int i;

    for (i = 0; i < n; i++)
        dst[src[i] & 15]++;
}
