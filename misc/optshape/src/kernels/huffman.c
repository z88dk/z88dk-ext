/* Iterative Huffman walker from
 * support/benchmarks/stdcbench/c90base-huffman-iterative.c
 * (Philipp Klaus Krause). The body of cvu_get_huffman_iterative is
 * that function. The recursive walker is the same branch structure
 * with a call; it is not a separate measured task. kernel() builds
 * the state from the runtime buffer (a 255-node Coleco tree does not
 * fit the 256-byte page) and calls the walker n times. */

struct cvu_huffman_node
{
	unsigned char left;
	unsigned char right;
};

struct cvu_huffman_state
{
	unsigned char (*input)(void);
	const struct cvu_huffman_node *nodes;
	unsigned char root;
	unsigned char ls, bs, rs;
	unsigned char bit;
	unsigned char buffer;
	unsigned char current;
};

static unsigned char *hf_in;

static unsigned char hf_read(void)
{
	return *hf_in++;
}

unsigned char cvu_get_huffman_iterative(struct cvu_huffman_state *state)
{
	unsigned char current;
	unsigned char ret;

	current = state->root;

	for(;;)
	{
		state->buffer >>= 1;
		if(state->bit == 8)
		{
			state->buffer = (state->input)();
			state->bit = 0;
		}
		state->bit++;

		if(!(state->buffer & 0x01))	/* Left */
		{
			if(current >= state->ls && current < state->rs)
			{
				ret = state->nodes[current].left;
				break;
			}

			current = state->nodes[current].left;
		}
		else	/* Right */
		{
			if(current >= state->bs)
			{
				ret = state->nodes[current].right;
				break;
			}

			current = state->nodes[current].right;
		}
	}

	return(ret);
}

void kernel(unsigned char *dst, unsigned char *src, unsigned int n)
{
	struct cvu_huffman_state state;
	unsigned int i;
	volatile unsigned char *out;

	hf_in = src + 36;
	state.input = hf_read;
	state.nodes = (const struct cvu_huffman_node *)src;
	state.root = src[32];
	state.ls = src[33];
	state.bs = src[34];
	state.rs = src[35];
	state.bit = 8;
	state.buffer = 0;
	state.current = src[32];

	out = dst;
	for(i = 0; i < n; i++)
		out[i] = cvu_get_huffman_iterative(&state);
}
