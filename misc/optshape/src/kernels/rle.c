/* RLE step from support/benchmarks/stdcbench/c90base-compression.c
 * (Philipp Klaus Krause). cvu_get_rle is that function, including the
 * escape/output goto. kernel() calls it n times. The escape byte is a
 * field loaded from the runtime buffer. */

struct cvu_rle_state
{
	unsigned char (*input)(void);
	unsigned char escape;
	unsigned char left;
	unsigned char buffer;
};

static unsigned char *rle_in;

static unsigned char rle_read(void)
{
	return *rle_in++;
}

static unsigned char cvu_get_rle(struct cvu_rle_state *state)
{
	unsigned char next;

	if(state->left)
		goto output;

	next = (state->input)();

	if(next != state->escape)
		return(next);

	state->left = (state->input)();
	state->buffer = (state->input)();

output:
	state->left--;
	return(state->buffer);
}

void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
	struct cvu_rle_state state;
	unsigned int i;
	volatile unsigned char *out;

	rle_in = src + 1;
	state.input = rle_read;
	state.escape = src[0];
	state.left = 0;
	state.buffer = 0;

	out = dst;
	for(i = 0; i < n; i++)
		out[i] = cvu_get_rle(&state);
}
